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
