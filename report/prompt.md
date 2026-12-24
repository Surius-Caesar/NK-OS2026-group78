# Lab 6 功能模块一提示词

## 任务一：更新进程控制块初始化

### [PROMPT]
**任务**：在补回前序实验代码后，完成 `kern/process/proc.c` 中 `//lab6 function1-1 YOUR CODE update alloc_proc` 对应的 `alloc_proc()` 更新。保留已有 PCB 初始化，新增 `rq`、`run_link`、`time_slice`、`lab6_run_pool`、`lab6_stride` 和 `lab6_priority` 的初始化。
**操作要求**：直接修改项目中的实际文件，只处理 `alloc_proc()` 及该标记所需的代码。不能删除或改写前序实验对其他进程控制块字段的初始化；调度字段必须与 `struct proc_struct` 的实际定义一致，链表节点和斜堆节点不能保留未定义内容；初始化逻辑不能提前把进程加入运行队列。
**输出要求**：给出实际修改和简短说明，说明各字段的初值及原因；在可用的 RISC-V 构建环境中编译检查，报告真实结果，不把未运行的测试写成通过。

### [RELY]
- `kern/process/proc.c` 已有进程链表、`current`、`idleproc` 等框架代码；前序实验的 `alloc_proc()` 已初始化进程状态、PID、内核栈、页表、Trap frame、父子关系等原有字段。Lab 6 需要在此基础上更新，而不是重写这些逻辑。
- `kern/process/proc.h` 的 `struct proc_struct` 已定义 `rq`、`run_link`、`time_slice`、`lab6_run_pool`、`lab6_stride`、`lab6_priority`；前两者分别是运行队列指针和链表节点，`lab6_run_pool` 是斜堆节点。
- 工程已有 `list_init()` 和 `skew_heap_init()`；`kern/schedule/sched.h` 定义调度类及运行队列，RR 与 Stride 后续会使用上述字段。

### [GUARANTEE]
必须实现的接口：
```c
static struct proc_struct *alloc_proc(void);
```
- 成功分配时返回初始化完整的 `struct proc_struct *`，分配失败时返回 `NULL`，保持原有函数签名及前序实验字段的初始化。
- `rq` 为空，链表节点与斜堆节点可安全使用；时间片、stride 和优先级有明确初值。此函数不负责将进程加入运行队列。

### [SPECIFICATION]
#### alloc_proc
**Pre-Condition**：内存分配器可调用，尚未获得新进程对象。
**Post-Condition**：成功时返回已初始化的 PCB，保留前序实验字段的初值，且六个 Lab 6 调度字段均处于确定状态；失败时返回 `NULL`。
**Case 1（分配成功）**：初始化前序实验已有字段，同时将 `rq` 置空，用 `list_init()` 初始化 `run_link`，用 `skew_heap_init()` 初始化 `lab6_run_pool`，并为 `time_slice`、`lab6_stride`、`lab6_priority` 设置合适的初值。新进程仍未入队。
**Case 2（分配失败）**：不解引用空指针，直接返回 `NULL`。
**Requirements**：不能遗漏或改写前序实验已有字段的初始化；链表和斜堆节点都不能保留未定义内容；不得在这里入队或增加 `proc_num`。时间片的实际额度由调度器入队时按队列配置处理。

## 任务二：更新时钟中断处理

### [PROMPT]
**任务**：在保留实验三中断处理代码的基础上，更新 `kern/trap/trap.c` 中 `//lab6 function1-2 YOUR CODE update interrupt_handler` 对应的 `interrupt_handler()`。在 `IRQ_S_TIMER` 分支重设下一次时钟事件、更新 `ticks`，并通过 `sched_class_proc_tick(current)` 把时钟节拍交给当前调度类。
**操作要求**：直接修改项目中的实际文件，保持 `interrupt_handler()` 的函数签名及其他中断分支。不能删除其他中断原因的处理逻辑，不能在中断处理函数中直接写死某一种调度算法；应保持时钟事件能够持续触发，并在 `current` 有效时调用调度框架提供的节拍接口。
**输出要求**：给出实际修改和简短说明，指出定时器分支的调用顺序及空 `current` 的处理；在可用的 RISC-V 构建环境中编译检查，报告真实结果。

### [RELY]
- `kern/trap/trap.c` 已有 `trap()`、`trap_dispatch()`、`print_ticks()` 和实验五补回的 `exception_handler()`；实验三的 `interrupt_handler()` 已处理时钟、软件、外部和未知中断，Lab 6 只在其基础上增加调度节拍传递。
- `kern/driver/clock.h` 已声明 `ticks` 和 `clock_set_next_event()`；`kern/process/proc.h` 已声明 `current`；`kern/schedule/sched.h` 已声明 `sched_class_proc_tick(struct proc_struct *)`。
- `trap_dispatch()` 用 `tf->cause` 的最高位区分中断和异常；时钟中断原因是 `IRQ_S_TIMER`。调度类的 `proc_tick` 负责时间片和 `need_resched`，中断处理函数不直接决定 RR 或 Stride 的策略。

### [GUARANTEE]
必须实现的接口：
```c
void interrupt_handler(struct trapframe *tf);
```
- 收到 `IRQ_S_TIMER` 后，设置下一次时钟事件、更新时钟计数，并在 `current != NULL` 时调用一次 `sched_class_proc_tick(current)`。
- 保留实验三对其他中断原因的分类、提示和未知中断的兜底处理；不修改 `exception_handler()`、`trap_dispatch()`、`trap()` 的接口与职责。

### [SPECIFICATION]
#### 中断分类
**Pre-Condition**：`tf` 指向有效 Trap frame，`tf->cause` 表示中断原因。
**Post-Condition**：对应中断按类型处理，函数返回后仍可走原有 Trap 返回路径。
**Case 1（`IRQ_S_TIMER`）**：先调用 `clock_set_next_event()`，再递增 `ticks`；保留原有定期输出逻辑。`current != NULL` 时调用 `sched_class_proc_tick(current)` 一次，`current == NULL` 时跳过该调用。
**Case 2（其他已知中断）**：沿用实验三的用户、监管者、机器软件中断，以及非监管者时钟中断和外部中断的处理分支。
**Case 3（未知中断）**：保留原有提示和 Trap frame 输出，便于定位原因。
**Requirements**：判断中断原因时屏蔽 `tf->cause` 的最高位；不得让时钟事件停止，也不得重复计算同一次时钟节拍。不在本函数中直接操作 RR 链表、Stride 斜堆或手写某一种算法的时间片规则。


# Lab 6 功能模块二提示词

## Round Robin 调度算法

### [PROMPT]
**任务**：在 `kern/schedule/default_sched.c` 中实现完整的 Round-Robin（时间片轮转）调度模块，并定义 `default_sched_class`，把初始化、入队、出队、选择下一进程和处理时钟节拍五个操作接入 `kern/schedule/sched.c` 的通用调度框架。只需修改 `kern/schedule/default_sched.c`，不要改动调度框架、进程切换代码和 Stride 模块。
**操作要求**：你必须在项目中修改实际文件，而不是只输出代码片段；在 `//lab6 function2 YOUR CODE` 标记处生成实现并保留该标记；不得修改 `sched.c`、`sched.h`、`proc.c` 中已完成的框架逻辑；不得实现 Stride 相关代码；不使用动态内存，不引入新的全局可变状态。
**输出要求**：直接进行文件操作，充分使用下面 [RELY]、[GUARANTEE]、[SPECIFICATION] 提供的信息；完成后在 RISC-V 工具链下编译并报告真实结果，不得把未运行的测试写成通过。

### [RELY]
- `kern/schedule/sched.h`：`struct sched_class` 含 `name`、`init`、`enqueue`、`dequeue`、`pick_next`、`proc_tick` 六个成员；`struct run_queue { list_entry_t run_list; unsigned int proc_num; int max_time_slice; skew_heap_entry_t *lab6_run_pool; }`；`MAX_TIME_SLICE` 的值为 5。
- `kern/process/proc.h`：`struct proc_struct` 中与本模块有关的字段为 `struct run_queue *rq`、`list_entry_t run_link`、`int time_slice`、`volatile bool need_resched`；可用 `le2proc(le, run_link)` 从链表节点取回进程。
- `libs/list.h`：`list_init()`、`list_add_before(listelm, elm)`（把 `elm` 插到 `listelm` 之前）、`list_del_init()`、`list_next()`、`list_empty()`；`list_empty(list)` 通过 `list->next == list` 判断。
- `libs/defs.h`、`kern/debug/assert.h`：可用 `NULL` 和 `assert()`。
- `kern/schedule/sched.c` 的调用约定：`sched_init()` 先把 `rq->max_time_slice` 设为 `MAX_TIME_SLICE`，再调用 `init`；`schedule()` 在当前进程仍为 `PROC_RUNNABLE` 时先 `enqueue`，随后调用 `pick_next`，返回值非空则调用 `dequeue`，为空则回退到 `idleproc`；`sched_class_proc_tick()` 不会把 `idleproc` 交给 `proc_tick`。
- 进程首次入队前，`alloc_proc()` 已保证 `run_link` 经 `list_init()` 初始化、`rq == NULL`、`time_slice == 0`。

### [GUARANTEE]
必须实现或修改的接口：
```c
static void RR_init(struct run_queue *rq);
static void RR_enqueue(struct run_queue *rq, struct proc_struct *proc);
static void RR_dequeue(struct run_queue *rq, struct proc_struct *proc);
static struct proc_struct *RR_pick_next(struct run_queue *rq);
static void RR_proc_tick(struct run_queue *rq, struct proc_struct *proc);
```
还必须定义本模块的调度类：
```c
struct sched_class default_sched_class;
```
其 `name` 必须为 `"RR_scheduler"`，五个函数指针分别指向上述函数，供框架统一调用。
允许新增 `static` 辅助函数，但不得改变上述接口签名，不得引入新的全局可变状态。

### [SPECIFICATION]
## RR_init
**Pre-Condition**：`rq` 指向一个待初始化的运行队列；调用可能来自 `sched_init()`，也可能由测试在任意初值下直接调用。
**Post-Condition**：`rq->run_list` 为空链表，`rq->proc_num == 0`，`rq->max_time_slice == MAX_TIME_SLICE`。
**Case 1（任意初值）**：无论 `rq` 原有内容如何，都建立空队列、把进程数清零，并把最大时间片设置为 `MAX_TIME_SLICE`，使调度类即使脱离 `sched_init()` 也能独立工作。
**Requirements**：只初始化本调度类使用的字段；不要为 `lab6_run_pool` 等 Stride 字段分配或初始化额外资源。

## RR_enqueue
**Pre-Condition**：`proc` 是尚未加入任何运行队列的可运行进程（`run_link` 为空、`rq == NULL`）。
**Post-Condition**：`proc` 挂在 `rq->run_list` 的队尾，`proc->rq == rq`，`proc->time_slice` 落在 `(0, rq->max_time_slice]` 内，`rq->proc_num` 比调用前大一。
**Case 1（时间片有效）**：`proc->time_slice` 在 `(0, max_time_slice]` 内时保持不变，只完成入队。
**Case 2（时间片无效）**：`time_slice == 0` 或大于 `max_time_slice` 时，重置为 `max_time_slice`。
**Case 3（重复入队）**：`run_link` 非空或 `proc->rq` 非空属于违反前置条件，应通过断言暴露问题，而不是静默破坏链表。
**Requirements**：必须尾插，以体现“先来先服务”；入队过程中 `run_link`、`rq`、`proc_num` 三者必须保持一致。

## RR_dequeue
**Pre-Condition**：`proc` 确实挂在 `rq` 上（`run_link` 非空且 `proc->rq == rq`）。
**Post-Condition**：`proc->run_link` 从链表移除并重新初始化为空，`proc->rq == NULL`，`rq->proc_num` 比调用前小一。
**Case 1（正常出队）**：按上述后置条件完成移除。
**Case 2（不在队列中）**：违反前置条件时用断言暴露；不得把 `proc_num` 减成负数。
**Requirements**：使用 `list_del_init()` 保证被移除节点可以再次安全入队；不得影响队列中的其他进程。

## RR_pick_next
**Pre-Condition**：`rq` 已初始化。
**Post-Condition**：不修改运行队列；返回队首进程或 `NULL`。
**Case 1（非空队列）**：返回 `run_list` 第一个元素对应的进程（通过 `le2proc` 转换）。
**Case 2（空队列）**：返回 `NULL`，由框架回退到 `idleproc`。
**Requirements**：本函数只选择、不删除；出队由 `schedule()` 调用 `dequeue` 完成，避免同一进程被重复维护或重复出队。

## RR_proc_tick
**Pre-Condition**：`proc` 是当前正在运行的进程，且框架已保证它不是 `idleproc`。
**Post-Condition**：若原 `time_slice > 0`，则减一；当 `time_slice` 变为 0 时把 `need_resched` 置 1。
**Case 1（时间片未耗尽）**：只递减时间片，不设置 `need_resched`。
**Case 2（时间片耗尽）**：时间片减到 0 时设置 `need_resched = 1`，使 Trap 返回路径调用 `schedule()`。
**Case 3（时间片已经为 0）**：不得递减为负数，保持 0 并确保 `need_resched` 被置位。
**Requirements**：不得在时钟接口中直接切换进程或操作链表；只更新时间片和重新调度标记。

## 功能模块三：Stride Scheduling 调度算法

### [PROMPT]
**任务**：在 `kern/schedule/default_sched_stride.c` 实现基于斜堆的 Stride 调度器，并在 `kern/schedule/sched.c` 的 `sched_init()` 中选用 `stride_sched_class`。
**操作要求**：以 `lab6_new` 为工程根目录，以下路径均相对于该目录。直接修改项目实际文件。在 `//lab6 function3 YOUR CODE` 处补全实现，保留实验标记，已知本人学号时再替换 `YOUR CODE`。除切换调度类外保持通用调度框架不变，不改动 RR、进程切换代码和测试程序。
**输出要求**：列出修改文件、构建命令和 QEMU 关键输出。对照以下规格解释斜堆维护、溢出处理和接口接入，结合实测数据说明长期 CPU 分配比例。记录生成过程中实际遇到的问题和修复方法。只报告实际执行的测试结果，未运行或失败的项目说明原因。

### [RELY]
- `kern/schedule/sched.h` 定义 `struct sched_class` 和 `struct run_queue`。队列字段包括 `run_list`、`proc_num`、`max_time_slice` 及斜堆根指针 `lab6_run_pool`。
- `kern/process/proc.h` 中进程的 `lab6_run_pool` 是内嵌斜堆节点，`lab6_stride` 和 `lab6_priority` 均为 `uint32_t`。用 `le2proc(node, lab6_run_pool)` 取回进程。核对 `alloc_proc()` 的初始化和 `lab6_set_priority()` 的取值规则。
- `libs/skew_heap.h` 提供 `skew_heap_init()`、`skew_heap_insert()`、`skew_heap_remove()`。合并时使用 `comp(a, b) == -1` 判断先后，插入和移除均返回新堆根。
- `kern/schedule/sched.c` 中框架先设置最大时间片，再初始化队列。调度时先将仍可运行的非空闲进程入队，随后选取进程并立即出队，空队列回退到 `idleproc`。时钟回调不接收空闲进程。
- `kern/schedule/default_sched.h` 已声明两种调度类。`user/priority.c` 用五个子进程的累计计算量比较不同优先级获得的 CPU 份额。

### [GUARANTEE]
必须实现以下接口并定义调度类：
```c
static int proc_stride_comp_f(void *a, void *b);
static void stride_init(struct run_queue *rq);
static void stride_enqueue(struct run_queue *rq, struct proc_struct *proc);
static void stride_dequeue(struct run_queue *rq, struct proc_struct *proc);
static struct proc_struct *stride_pick_next(struct run_queue *rq);
static void stride_proc_tick(struct run_queue *rq, struct proc_struct *proc);
struct sched_class stride_sched_class;
```
调度类名称为 `"stride_scheduler"`，五个回调依次绑定上述初始化、入队、出队、选择和时钟函数。使用 PCB 内嵌节点，不额外分配堆节点。

### [SPECIFICATION]
## proc_stride_comp_f
**Pre-Condition**：`a`、`b` 是有效斜堆节点，所比较的逻辑 stride 差距小于 2³¹。
**Post-Condition**：按逻辑先后严格返回 `-1`、`0` 或 `1`。
**Case 1（相等）**：返回 `0`。
**Case 2（普通比较）**：较小者在前，不能直接返回差值。
**Case 3（跨越回绕点）**：`0xfffffffe` 应排在 `0x00000001` 前，反向比较返回 `1`。
**Requirements**：先做 32 位无符号减法，再按同宽有符号差值判序。说明半周期假设及其适用范围。

## stride_init
**Pre-Condition**：框架已设置 `rq->max_time_slice`。
**Post-Condition**：链表为空，堆根为 `NULL`，`proc_num == 0`。
**Case 1（初始建队）**：初始化链表、根指针和计数。
**Requirements**：保留框架设置的最大时间片。

## stride_enqueue
**Pre-Condition**：`proc` 可运行，节点未入堆且 `proc->rq == NULL`。
**Post-Condition**：节点入堆，保存新堆根，`proc->rq == rq`，计数加一。
**Case 1（有效时间片）**：保留剩余时间片。
**Case 2（时间片耗尽或越界）**：恢复为 `rq->max_time_slice`。
**Case 3（重复入队）**：用断言暴露队列归属错误。
**Requirements**：调用 `skew_heap_insert()`，保留累计 stride 和优先级。

## stride_dequeue
**Pre-Condition**：`proc->rq == rq`，节点在堆中且计数为正。
**Post-Condition**：移除指定节点，归属清空，计数减一，节点可重新入队。
**Case 1（最后一个节点）**：堆根置空，计数归零。
**Case 2（多个节点）**：保存 `skew_heap_remove()` 返回的新堆根，其他进程仍在队列中。
**Requirements**：允许移除非根节点，不重复扣减计数。

## stride_pick_next
**Pre-Condition**：运行队列已初始化。
**Post-Condition**：返回最小 stride 对应的进程或 `NULL`，队列计数不变。
**Case 1（空堆）**：直接返回 `NULL`。
**Case 2（正优先级）**：选中堆根，累计一次 `BIG_STRIDE / lab6_priority`，确保步长至少为 1。
**Case 3（零优先级）**：按优先级 1 处理，避免除零。
**Requirements**：取 `BIG_STRIDE = 0x7fffffffU`，按无符号规则累加。更新后由框架立即移除根节点，本函数不出队。

## stride_proc_tick
**Pre-Condition**：`proc` 是当前运行的非空闲进程。
**Post-Condition**：时间片递减至多一次，耗尽时置 `need_resched = 1`。
**Case 1（剩余大于 1）**：减一并保留已有调度请求。
**Case 2（剩余为 1 或 0）**：最终保持为零并请求调度。
**Requirements**：不直接切换进程，不操作斜堆。

## sched_init 与运行验证
**Pre-Condition**：六个函数及调度类已实现。
**Post-Condition**：启动日志显示 Stride，运行 `priority` 并保留原始结果。
**Case 1（正常运行）**：核对 Makefile 后执行 `make clean`、`make build-priority`、`make qemu`，记录调度类、各进程优先级、`acc`、`time`、`sched result` 和退出检查。
**Case 2（比例偏差）**：比较各进程 `acc / Σacc` 与 `priority / Σpriority`，检查启动时差、取整及运行时长，区分实测值与理论值。
**Requirements**：说明为何在持续可运行、优先级固定、时间片等长且累计 stride 差值有界时，长期调度次数与步长近似成反比，进而与优先级近似成正比。区分实际测试与静态推演。


## 扩展练习 Challenge 1：实现其他基本调度算法

### [PROMPT]
**任务**：在 uCore 中新增 FIFO（FCFS）、非抢占式 SJF、抢占式 SRTF 和非抢占式 HRRN，与已有 RR、Stride 在相同负载下进行定量比较，分析各算法的适用范围。
**操作要求**：以 `lab6_new` 为工程根目录，以下路径均相对于该目录。直接修改项目实际文件。复用 `struct sched_class`，保持 RR、Stride 和通用调度流程。仅修改调度策略接入、必要的进程字段及初始化、计时和测试相关代码。测试程序放在 `user/` 下，脚本从工程根目录运行。
**输出要求**：列出修改文件、算法切换及单场景和批量测试命令。提供 QEMU 原始日志、逐进程数据和汇总 CSV、代表性调度轨迹。结合实测结果分析性能差异，记录实际遇到的问题和修复方法。只报告实际执行的测试结果，未运行或失败的项目说明原因。

### [RELY]
- `kern/schedule/sched.h` 定义调度类和运行队列，`kern/schedule/sched.c` 负责唤醒、调度和时钟分派。先核对 `schedule()`、`wakeup_proc()` 和中断返回路径中 `need_resched` 的处理。
- `kern/process/proc.h` 和 `proc.c` 提供进程状态、队列归属、链表节点、创建与退出逻辑。新增字段须在创建时初始化，不能直接把进程存活时间当成 CPU 服务时间。
- `libs/list.h` 提供链表操作。可参考 `kern/schedule/default_sched.c` 和 `default_sched_stride.c` 中的调度类接入方式。
- `user/priority.c` 可参考其创建子进程、设置优先级和回收结果的方法。核对现有时钟、睡眠和用户态接口，统一时间单位。
- 内核无法预知真实 CPU 服务时间。测试可以提供预计服务量，普通任务需有明确的默认估计。

### [GUARANTEE]
新增四个调度类，均须满足现有五个回调签名：
```c
void init(struct run_queue *rq);
void enqueue(struct run_queue *rq, struct proc_struct *proc);
void dequeue(struct run_queue *rq, struct proc_struct *proc);
struct proc_struct *pick_next(struct run_queue *rq);
void proc_tick(struct run_queue *rq, struct proc_struct *proc);
```
以上为接口约定，具体实现可使用算法名前缀或共享静态函数。提供编译期策略选择，默认使用 Stride。测试入口须支持指定算法、场景和重复次数，以及批量运行六种算法。

### [SPECIFICATION]
## init / enqueue / dequeue
**Pre-Condition**：框架已设置最大时间片，待入队进程可运行且不属于其他队列。
**Post-Condition**：链表、`proc->rq` 和 `rq->proc_num` 一致，出队节点可再次使用。
**Case 1（初始化）**：建立空队列，进程计数归零。
**Case 2（入队）**：按就绪顺序尾插，记录本次就绪时刻，维护归属和计数。
**Case 3（出队）**：移除指定节点，清空归属，更新等待统计。
**Requirements**：排除 `idleproc`，避免重复入队。所有策略空队列返回 `NULL`，选择与出队分离，同等条件按入队顺序处理。

## 服务时间估计与 proc_tick
**Pre-Condition**：进程已初始化，测试任务在正式竞争前设置估计值。
**Post-Condition**：预计服务量、剩余估计量和实际 CPU 时间分别维护。
**Case 1（有提示）**：在准备阶段设置正值，以统一释放时刻或计划到达时刻开始测量。
**Case 2（无提示或估计耗尽）**：说明默认估计和低估时的更新规则，防止下溢和除零。
**Case 3（阻塞或抢占）**：阻塞期间不扣减服务量，抢占后保留当前 CPU 段的剩余估计。
**Requirements**：只按实际运行 tick 计费。禁止根据 PID、程序名或事后测量结果决定调度顺序。

## FIFO_pick_next / FIFO_proc_tick
**Pre-Condition**：就绪队列按入队顺序组织。
**Post-Condition**：选择最早入队的进程。
**Case 1（持续运行）**：普通时钟节拍不触发时间片轮转。
**Case 2（退出、阻塞或主动让出）**：由框架重新选择队首。
**Requirements**：检查长作业先到时短作业的等待时间。

## SJF_pick_next / SJF_proc_tick
**Pre-Condition**：就绪进程有预计 CPU 服务时间。
**Post-Condition**：调度时选择预计下一段服务时间最短者。
**Case 1（多个候选）**：扫描就绪队列选择最短者。
**Case 2（短任务中途到达）**：当前任务继续运行，直到主动让出、阻塞或退出。
**Requirements**：保持非抢占语义，不沿用 RR 的时间片耗尽逻辑。

## SRTF_pick_next / SRTF_proc_tick
**Pre-Condition**：当前进程和候选进程的剩余服务量可比较。
**Post-Condition**：优先运行预计剩余时间最短者。
**Case 1（更短任务就绪）**：在安全调度点请求抢占，记录就绪和实际切换时刻。
**Case 2（相等或更长）**：不因该任务触发抢占。
**Requirements**：说明检查时机与抢占延迟，不能仅在当前任务结束后比较。

## HRRN_pick_next / HRRN_proc_tick
**Pre-Condition**：本次就绪等待时间 `W` 非负，预计服务时间 `S` 为正。
**Post-Condition**：选择响应比 `(W + S) / S` 最大者，非抢占运行。
**Case 1（同时就绪）**：响应比相等时按入队顺序选择。
**Case 2（长时间等待）**：调度时重新计算响应比，排除阻塞时间。
**Requirements**：使用足够宽的整数交叉相乘，避免内核浮点运算和整数除法截断。

## 测试负载与运行轨迹
**Pre-Condition**：六种算法使用相同的工作量、到达计划、优先级和计时单位。
**Post-Condition**：每组记录实际到达、首次运行、抢占、唤醒及完成事件。
**Case 1（长短混合）**：同时释放长短作业，长作业先入队，比较 FIFO 与 SJF。
**Case 2（动态到达）**：长作业先运行，短作业定时唤醒，比较 SJF 与 SRTF。避免依赖父进程抢到 CPU 后临时创建任务。
**Case 3（公平性）**：分别测试同权和异权 CPU 密集型任务，在共同活跃的固定窗口比较 CPU 份额。
**Case 4（交互性）**：周期性睡眠任务与计算任务并行，记录每次唤醒至再次运行的延迟。
**Case 5（长作业等待）**：分批释放有限数量的短作业，比较 SJF、SRTF 与 HRRN 的长作业等待时间。
**Requirements**：采用固定计算量并防止编译器消除计算。给出一组可手算的调度顺序，与实际轨迹核对。有限测试只用于讨论饥饿风险。

## 自动化测试与统计
**Pre-Condition**：测试脚本能从工程根目录构建并启动 QEMU。
**Post-Condition**：每个算法在每种负载下默认运行三次，保存原始日志、逐次 CSV 和分组汇总表。
**Case 1（正常完成）**：响应时间为首次运行减首次就绪，周转时间为完成减首次就绪，等待时间累计就绪未运行区间。吞吐量为完成数除以整组耗时，仅统计实际进程切换。
**Case 2（统计比较）**：按算法和场景列出均值、波动范围、单位和有效次数。另列 CPU 份额、平均与最大唤醒延迟，分析适用范围。
**Case 3（失败或超时）**：保留日志并标记失败，不以零值代替缺失数据。
**Requirements**：切换策略时确保相关对象重新编译，核对启动日志。尽量延后打印，说明计时精度。结束后恢复默认 Stride 并回归验证。禁止用模拟结果代替 QEMU 实测。
