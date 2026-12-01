# Lab5 扩展实验：Copy on Write

2413993-徐锐

## 1. 设计

普通 fork 复制页表，共享数据页。原可写页清除父子 PTE 的 `PTE_W`，设置 `PTE_COW`，VMA 保留 `VM_WRITE`。原只读页保持只读，`CLONE_VM` 继续共享整个地址空间。

写缺页时依据 `tf->tval` 检查 VMA 和 PTE，在单核关中断临界区更新映射、引用计数和 TLB。处理成功后保持 `epc`，重试原指令。

```mermaid
flowchart LR
    subgraph shared["fork 后"]
        P1["父 PTE · 只读 COW"] --> A1["原物理页 · 引用数 2"]
        C1["子 PTE · 只读 COW"] --> A1
    end
    subgraph split["子进程首次写入后"]
        P2["父 PTE · 只读 COW"] --> A2["原物理页 · 引用数 1"]
        C2["子 PTE · 可写"] --> B2["新物理页 · 引用数 1"]
    end
    C1 -. 写缺页并复制 .-> C2
```

下图跟踪单个进程的页映射，引用数指该物理页的映射数量。

```mermaid
stateDiagram-v2
    state "私有可写" as Writable
    state "共享 COW（引用数大于 1）" as Shared
    state "独占 COW（引用数等于 1）" as Sole
    state "原始只读" as ReadOnly
    state "已解除映射" as Unmapped

    Writable --> Shared: fork，父子清除写权限并标记 COW
    Shared --> Shared: 读，或写时分配失败
    Shared --> Writable: 本映射写入，复制到新页
    Shared --> Sole: 其他映射减少至只剩本映射
    Sole --> Shared: 再次 fork
    Sole --> Writable: 本映射写入，原页恢复写权限
    ReadOnly --> ReadOnly: fork，保持只读
    ReadOnly --> Unmapped: 非法写入，进程退出
    Writable --> Unmapped: 退出或解除映射
    Shared --> Unmapped: 退出或解除映射
    Sole --> Unmapped: 退出或解除映射
    ReadOnly --> Unmapped: 正常退出或解除映射
```

| 当前状态 | 事件 | 动作及下一状态 |
|---|---|---|
| 私有可写：W=1、COW=0 | fork | 父子共享物理页，均转为 W=0、COW=1 |
| COW，共享引用数大于 1 | 读 | 继续共享，不分配数据页 |
| COW，共享引用数大于 1 | 写 | 分配并复制新页；写入方转为私有可写，旧页引用数减 1 |
| COW，引用数等于 1 | 写 | 原页恢复 W，清除 COW，不复制 |
| 原只读：W=0、COW=0 | 写 | 拒绝访问，终止用户进程 |
| COW | 分配失败 | 返回 `-E_NO_MEM`，保留原映射与引用计数 |
| 任意已映射页 | 退出/解除映射 | 引用数减 1，归零时释放 |

## 2. 编译与验收

在单核 RISC-V QEMU 上验证。COW 工程保存在工作区的 `lab5/lab5_cow`。以下命令可从任意目录执行。

```bash
make -C /home/surius/OS/2026fall/lab5/lab5_cow -j2 build-cowtest && make -C /home/surius/OS/2026fall/lab5/lab5_cow qemu
```

预期输出如下。看到进程退出提示后，按 **Ctrl+A，再按 X** 退出 QEMU。

```text
COW share/readonly PASS
COW split PASS
COW remap/write isolation PASS
COW sole-owner PASS
cowtest isolation/nested-fork PASS
cowtest kernel-write PASS
cowtest readonly PASS
cowtest PASS
all user-mode processes have quit.
```

实际效果:

![](images\COW.png)

退出 QEMU 后运行主线回归。预期 13 项均为 `OK`，总分为 `Total Score: 130/130`。

```bash
make -C /home/surius/OS/2026fall/lab5/lab5_cow grade GRADE_TMP=/tmp/lab5-cow-grade
```

## 3. 实现代码

在 `kern/mm/mmu.h` 定义软件位。

```c
#define PTE_COW 0x100 // YOUR CODE:2413993
```

在 `kern/mm/vmm.h` 声明处理函数。

```c
int cow_resolve(struct mm_struct *mm, uintptr_t addr);
```

替换 `kern/mm/pmm.c` 中的 `copy_range()`。

```c
int copy_range(pde_t *to, pde_t *from, uintptr_t start, uintptr_t end, bool share)
{
    assert(start % PGSIZE == 0 && end % PGSIZE == 0);
    assert(USER_ACCESS(start, end));

    do
    {
        pte_t *ptep = get_pte(from, start, 0);
        if (ptep == NULL)
        {
            // 当前 2MB 区间没有末级页表，跳到下一个区间。
            start = ROUNDDOWN(start + PTSIZE, PTSIZE);
            continue;
        }
        if (*ptep & PTE_V)
        {
            // YOUR CODE:2413993: private fork shares read-only pages.
            bool intr_flag;
            local_intr_save(intr_flag);
            uint32_t perm = *ptep & (PTE_USER | PTE_A | PTE_D | PTE_COW);
            struct Page *page = pte2page(*ptep);
            if (!share && (perm & PTE_W))
                perm = (perm & ~PTE_W) | PTE_COW;
            int ret = page_insert(to, page, start, perm);
            if (ret == 0 && !share && (perm & PTE_COW))
            {
                *ptep = (*ptep & ~PTE_W) | PTE_COW;
                tlb_invalidate(from, start);
            }
            local_intr_restore(intr_flag);
            if (ret != 0)
                return ret;
        }
        start += PGSIZE;
    } while (start != 0 && start < end);
    return 0;
}
```

在 `kern/mm/vmm.c` 增加缺页处理函数。

```c
// YOUR CODE:2413993: single-hart COW check/copy/remap is atomic.
int cow_resolve(struct mm_struct *mm, uintptr_t addr)
{
    if (mm == NULL)
        return -E_INVAL;
    addr = ROUNDDOWN(addr, PGSIZE);
    bool intr_flag;
    local_intr_save(intr_flag);
    int ret = -E_INVAL;
    struct vma_struct *vma = find_vma(mm, addr);
    pte_t *pte = get_pte(mm->pgdir, addr, 0);
    if (vma == NULL || addr < vma->vm_start || !(vma->vm_flags & VM_WRITE) ||
        pte == NULL || (*pte & (PTE_V | PTE_U | PTE_COW)) !=
                       (PTE_V | PTE_U | PTE_COW) || (*pte & PTE_W))
        goto out;
    struct Page *old = pte2page(*pte), *page = old;
    uint32_t perm = ((*pte & (PTE_USER | PTE_A | PTE_D)) | PTE_W) & ~PTE_COW;
    if (page_ref(old) > 1)
    {
        page = alloc_page();
        if (page == NULL)
        {
            ret = -E_NO_MEM;
            goto out;
        }
        memcpy(page2kva(page), page2kva(old), PGSIZE);
    }
    ret = page_insert(mm->pgdir, page, addr, perm);
    if (ret != 0 && page != old)
        free_page(page);
out:
    local_intr_restore(intr_flag);
    return ret;
}
```

替换 `kern/trap/trap.c` 中 `exception_handler()` 的三个缺页分支。

```c
case CAUSE_STORE_PAGE_FAULT:
    // YOUR CODE:2413993
    if (current != NULL && cow_resolve(current->mm, tf->tval) == 0)
        break;
    goto bad_page_fault;
case CAUSE_FETCH_PAGE_FAULT:
case CAUSE_LOAD_PAGE_FAULT:
bad_page_fault:
    if (current != NULL && !trap_in_kernel(tf))
        current->flags |= PF_EXITING;
    else
        print_trapframe(tf);
    break;
```

替换 `kern/mm/vmm.c` 中的 `copy_to_user()`，在写入前解除 COW。

```c
bool copy_to_user(struct mm_struct *mm, void *dst, const void *src, size_t len)
{
    // YOUR CODE:2413993: kernel aliases must also resolve COW before writing.
    bool intr_flag;
    local_intr_save(intr_flag);
    bool ok = user_mem_check(mm, (uintptr_t)dst, len, 1);
    if (!ok)
        goto out;
    if (mm == NULL)
    {
        memcpy(dst, src, len);
        goto out;
    }
    uintptr_t addr = (uintptr_t)dst;
    const char *input = src;
    while (len != 0)
    {
        pte_t *pte = get_pte(mm->pgdir, addr, 0);
        if (pte == NULL || (*pte & (PTE_V | PTE_U)) != (PTE_V | PTE_U))
        {
            ok = 0;
            break;
        }
        if ((*pte & PTE_COW) && cow_resolve(mm, addr) != 0)
        {
            ok = 0;
            break;
        }
        if (!(*pte & PTE_W))
        {
            ok = 0;
            break;
        }
        size_t offset = addr & (PGSIZE - 1);
        size_t count = PGSIZE - offset;
        if (count > len)
            count = len;
        memcpy((char *)page2kva(pte2page(*pte)) + offset, input, count);
        addr += count;
        input += count;
        len -= count;
    }
out:
    local_intr_restore(intr_flag);
    return ok;
}
```

在 `kern/process/proc.c` 中替换 `do_wait()` 内对 `*code_store` 的直接赋值。

```c
// YOUR CODE:2413993
if (!copy_to_user(mm, code_store, &proc->exit_code, sizeof(int)))
    return -E_INVAL;
```

## 4. 测试代码

Dirty COW 是 Linux 私有映射失效与内核取页之间的竞态。Linux 修复保留写入意图，并依据当前 PTE 验证 COW 状态。ucore 回归测试检查重新映射后的写入隔离，确保内核写入按当前映射解除 COW，父进程仍读到原值。[漏洞说明](https://dirtycow.ninja/) · [Linux 修复提交](https://github.com/torvalds/linux/commit/19be0eaffa3ac7d8eb6784ad9bdbc7d67ed8e619)

新增 `kern/mm/cow_check.c`，在 `kern/mm/vmm.h` 声明 `void cow_check(void);`，并在 `vmm_init()` 中紧接 `check_vmm();` 调用 `cow_check();`。

```c
#include <vmm.h>
#include <pmm.h>
#include <string.h>
#include <assert.h>
#include <stdio.h>
#include <error.h>

// YOUR CODE:2413993
static struct mm_struct *test_mm(void)
{
    struct mm_struct *mm = mm_create();
    struct Page *root = alloc_page();
    assert(mm != NULL && root != NULL);
    mm->pgdir = page2kva(root);
    memcpy(mm->pgdir, boot_pgdir_va, PGSIZE);
    assert(mm_map(mm, UTEXT, PGSIZE, VM_READ | VM_WRITE, NULL) == 0);
    assert(mm_map(mm, UTEXT + PGSIZE, PGSIZE, VM_READ, NULL) == 0);
    return mm;
}
static void drop_mm(struct mm_struct *mm)
{
    exit_mmap(mm);
    free_page(kva2page(mm->pgdir));
    mm_destroy(mm);
}
void cow_check(void)
{
    struct mm_struct *a = test_mm(), *b = test_mm();
    struct Page *original = alloc_page(), *ro = alloc_page();
    assert(original != NULL && ro != NULL);
    memset(page2kva(original), 'A', PGSIZE);
    assert(page_insert(a->pgdir, original, UTEXT, PTE_U | PTE_R | PTE_W) == 0);
    assert(page_insert(a->pgdir, ro, UTEXT + PGSIZE, PTE_U | PTE_R) == 0);
    assert(copy_range(b->pgdir, a->pgdir, UTEXT, UTEXT + 2 * PGSIZE, 0) == 0);
    pte_t *pa = get_pte(a->pgdir, UTEXT, 0), *pb = get_pte(b->pgdir, UTEXT, 0);
    assert(pte2page(*pa) == pte2page(*pb) && page_ref(original) == 2);
    assert((*pa & PTE_COW) && !(*pa & PTE_W));
    assert((*pb & PTE_COW) && !(*pb & PTE_W));
    assert(cow_resolve(b, UTEXT + PGSIZE) == -E_INVAL);
    assert(!(*get_pte(b->pgdir, UTEXT + PGSIZE, 0) & PTE_COW));
    cprintf("COW share/readonly PASS\n");

    size_t before = nr_free_pages();
    assert(cow_resolve(b, UTEXT) == 0);
    assert(nr_free_pages() + 1 == before);
    assert(pte2page(*pa) != pte2page(*pb) && page_ref(original) == 1);
    assert((*pb & PTE_W) && !(*pb & PTE_COW));
    cprintf("COW split PASS\n");

    // Model: completed COW -> discard private page -> refault original page.
    assert(page_insert(b->pgdir, original, UTEXT, PTE_U | PTE_R | PTE_COW) == 0);
    assert(pte2page(*pa) == pte2page(*pb));
    assert((*pb & PTE_COW) && !(*pb & PTE_W));
    char value = 'B';
    assert(copy_to_user(b, (void *)UTEXT, &value, 1));
    assert(*(char *)page2kva(pte2page(*pa)) == 'A');
    assert(*(char *)page2kva(pte2page(*pb)) == 'B');
    assert(!copy_to_user(b, (void *)(UTEXT + PGSIZE), &value, 1));
    cprintf("COW remap/write isolation PASS\n");

    before = nr_free_pages();
    assert(cow_resolve(a, UTEXT) == 0);
    assert(nr_free_pages() == before && pte2page(*pa) == original);
    cprintf("COW sole-owner PASS\n");
    drop_mm(b);
    drop_mm(a);
}
```

新增 `user/cowtest.c`。

```c
#include <ulib.h>
#include <stdio.h>
#include <error.h>

// YOUR CODE:2413993: each object occupies its own page.
static volatile int data[1024] __attribute__((aligned(4096))) = {7};
static int result[1024] __attribute__((aligned(4096)));
static const char readonly[] = "readonly";
int main(void)
{
    int pid = fork(), status;
    assert(pid >= 0);
    if (pid == 0)
    {
        assert(data[0] == 7);
        data[0] = 11;
        int child = fork();
        assert(child >= 0);
        if (child == 0)
        {
            data[0] = 22;
            exit(data[0]);
        }
        assert(waitpid(child, &status) == 0 && status == 22);
        assert(data[0] == 11);
        exit(33);
    }
    assert(waitpid(pid, &status) == 0 && status == 33);
    assert(data[0] == 7);
    data[0] = 44;
    cprintf("cowtest isolation/nested-fork PASS\n");

    result[0] = 99;
    pid = fork();
    assert(pid >= 0);
    if (pid == 0)
    {
        // The parent is blocked while the child checks its shared buffer.
        for (int i = 0; i < 5; i++) yield();
        assert(result[0] == 99);
        exit(55);
    }
    assert(waitpid(pid, result) == 0 && result[0] == 55);
    cprintf("cowtest kernel-write PASS\n");

    pid = fork();
    assert(pid >= 0);
    if (pid == 0)
    {
        *(volatile char *)readonly = 'X';
        exit(123);
    }
    assert(waitpid(pid, &status) == 0 && status == -E_KILLED);
    assert(readonly[0] == 'r');
    cprintf("cowtest readonly PASS\n");
    cprintf("cowtest PASS\n");
    return 0;
}
```
