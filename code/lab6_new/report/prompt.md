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
