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
