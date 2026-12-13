# 操作系统实验报告

## 实验基本信息

| 项目 | 内容 |
|------|------|
| **实验名称** | Lab 6:进程调度  |
| **小组成员** | 2413993-徐锐、2413410-韩芳逸、2413340-戴璐 |
| **完成日期** | 2026-12-14 |

### 小组分工

练习如何分工？

| 成员 | 负责的练习/模块 |
|------|----------------|
| 2413993-徐锐 |  |
| 2413340-戴璐 | 功能模块1 实验报告 |
| 2413410-韩芳逸 | 功能模块二：Round Robin 调度算法（代码、提示词与报告） |


---

## 一、实验目的

本实验的主要目的是：

- 理解操作系统的调度管理机制
- 熟悉 ucore 的系统调度器框架，实现缺省的Round-Robin 调度算法
- 基于调度器框架实现一个(Stride Scheduling)调度算法来替换缺省的调度算法

---

## 二、实验环境

你们使用的 AI 工具

| 成员 | AI 编程工具 | 底层模型 | 备注 |
|------|------------|---------|------|
| 2413993-徐锐 | codex VScode插件，ChatGPT桌面版 | GPT6 |  |
| 2413340-戴璐 | codex VScode插件| GPT6| |
| 2413410-韩芳逸 |claude vscode插件 | deepseek-v4-flash| |

**说明：**
- **AI 编程工具**：指具体使用的终端工具、编辑器插件、桌面应用或浏览器界面
- **底层模型**：指该工具使用的大语言模型及版本

---

## 三、实验整体逻辑分析

### 3.1 本章节的逻辑主线

本实验建立在前面实验已经完成的物理内存、虚拟内存和进程管理基础上，重点理解这些基础如何与调度器框架衔接。学习过程可以沿着“理解调度框架、实现 Round Robin、切换并实现 Stride”的顺序展开：先认识调度类和运行队列如何组织一次调度，再通过时间片轮转观察进程交替运行，最后结合 Stride 调度理解优先级与 CPU 时间分配之间的关系。

### 3.2 功能的逐步实现

1. **准备调度框架**：补回前序实验代码，初始化进程控制块中的调度字段，并让时钟中断把节拍交给当前调度类；随后梳理调度类、运行队列和进程切换流程。
2. **实现 Round Robin**：按运行队列顺序轮流选择进程，时钟节拍消耗时间片；时间片用完后标记重新调度。
3. **实现 Stride Scheduling**：在同一调度框架下按进程的 stride 选择下一进程，再切换调度类，观察不同优先级下的 CPU 时间分配。

---

## 四、实验内容与实现

<!-- 
说明：本部分按照 exercises 文档中的练习顺序组织
每个功能模块或者练习中可能包含多项任务，请根据实际情况调整
-->

### 功能模块一：调度器框架准备、代码更新与理解（设计提示词借助 ai 完成）

**负责人：** 2413340-戴璐

#### 任务一：更新进程控制块初始化（设计提示词借助 ai 完成）

##### 模块功能描述

**需要实现/修改的函数：**

```c
static struct proc_struct *alloc_proc(void); // kern/process/proc.c
```

**功能说明：**

- **该任务在整个系统中的作用**：为新进程建立确定的调度状态，避免调度器读取未初始化的队列节点、时间片和优先级。
- **需要处理的主要场景**：创建进程时初始化原有 PCB 字段，并补齐 Lab 6 新增的六个调度字段；此时进程还未入队。
- **与其他模块的交互关系**：`proc_init()`、`do_fork()` 等路径通过 `alloc_proc()` 创建进程；后续 RR、Stride 调度器使用这些字段完成入队、出队和选取进程。

##### 最终提示词

````markdown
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
````

##### 实现迭代过程

**迭代次数：** 1 次代码生成，已通过 RISC-V 目标文件编译。

**遇到的问题：** 无。

**问题解决策略：** 无需调整模块一代码；已补回 Lab 5 的前序进程函数，并在 Ubuntu/WSL 中重新交叉编译。

**最终结果：** `alloc_proc()` 已写入，`obj/kern/process/proc.o` 编译通过。

---

#### 任务二：更新时钟中断处理（设计提示词借助 ai 完成）

##### 模块功能描述

**需要实现/修改的函数：**

```c
void interrupt_handler(struct trapframe *tf); // kern/trap/trap.c
```

**功能说明：**

- **该任务在整个系统中的作用**：把周期性时钟中断交给调度框架，使当前调度类能够消耗时间片并决定是否重新调度。
- **需要处理的主要场景**：监管者时钟中断到来时重设时钟事件、更新 `ticks`，并在 `current` 有效时调用 `sched_class_proc_tick(current)`；其他中断仍按原逻辑处理。
- **与其他模块的交互关系**：`trap_dispatch()` 将中断交给本函数，`clock_set_next_event()` 维持周期中断，`sched_class_proc_tick()` 再转交 RR 或 Stride 的 `proc_tick` 接口。

##### 最终提示词

````markdown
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
````

##### 实现迭代过程

**迭代次数：** 1 次代码生成，已通过 RISC-V 目标文件编译。

**遇到的问题：** 无。

**问题解决策略：** 无需调整模块一代码；已在 Ubuntu/WSL 中重新交叉编译 `trap.c`，并检查时钟与其他中断分支。

**最终结果：** `interrupt_handler()` 已写入，`obj/kern/trap/trap.o` 编译通过。

---

#### 任务三：理解调度器框架的实现（理解题）

##### 1. 调度类结构体分析

**作答：** `struct sched_class` 用五个函数指针描述调度策略。`init` 在 `sched_init()` 中初始化运行队列；`enqueue` 在进程变为可运行或当前进程重新排队时调用；`dequeue` 在选中进程离开队列时调用；`pick_next` 在 `schedule()` 中选择下一进程；`proc_tick` 在时钟中断后处理当前进程的时间片。函数指针让框架只调用统一接口，RR 和 Stride 可以各自实现入队与选取规则，不必改动进程切换主流程。

##### 2. 运行队列结构体分析

**作答：** Lab 5 的 `schedule()` 直接扫描 `proc_list` 寻找可运行进程，没有单独的 `struct run_queue`。Lab 6 增加 `run_list`、`proc_num`、`max_time_slice` 和 `lab6_run_pool`：链表便于 RR 按队列顺序轮转，斜堆便于 Stride 快速找到 stride 最小的进程。两种结构服务于不同策略，使用时还要同步维护队列中的进程数。

##### 3. 调度器框架函数分析

**作答：** `sched_init()` 先选定 `default_sched_class`，再设置运行队列的最大时间片并调用该类的 `init`。`wakeup_proc()` 把睡眠进程改为可运行，必要时通过 `sched_class_enqueue()` 入队。`schedule()` 清除当前进程的 `need_resched`，按状态决定是否重新入队，再通过 `pick_next`、`dequeue` 取得下一进程，最后调用 `proc_run()` 切换。与 Lab 5 直接扫描进程链表相比，进程如何排队和选取由调度类实现。

##### 4. 调度类初始化流程

**作答：** `kern_init()` 先完成物理内存、中断和虚拟内存等初始化，然后调用 `sched_init()`，接着才建立初始进程、启动时钟并开启中断。`sched_init()` 将全局 `sched_class` 指向 `default_sched_class`，设置运行队列及最大时间片，再通过 `sched_class->init(rq)` 初始化队列。这样调度框架在进程开始运行前就已知道该使用哪一种策略。

##### 5. 进程调度流程

**流程图：**

![Lab 6 进程调度流程图](./images/lab6_schedule_flow.png)



**流程说明：** 时钟中断进入 `interrupt_handler()` 后，更新时钟并调用 `sched_class_proc_tick(current)`；调度类的 `proc_tick` 消耗时间片，耗尽时设置 `need_resched`。从用户态 Trap 返回前，`trap()` 检查该标志并调用 `schedule()`。`schedule()` 将仍可运行的当前进程入队，再按调度类的 `pick_next` 和 `dequeue` 取得下一进程，最后由 `proc_run()` 完成切换。`need_resched` 是“应当重新选择进程”的标记，时钟中断本身不直接决定下一进程。

##### 6. 调度算法切换机制

**作答：** 添加 Stride 时，需要实现同一组 `sched_class` 接口及所需的队列操作，并在 `sched_init()` 中把 `sched_class` 指向 `stride_sched_class`。进程唤醒、时钟节拍和 `schedule()` 继续通过统一接口工作，所以主要改动集中在算法模块和调度类选择处。切换前还要保证运行队列与进程控制块中的 Stride 字段已正确初始化。

---

### 功能模块二：Round Robin 调度算法（设计提示词借助 ai 完成）

**负责人：** 2413410-韩芳逸

#### 模块功能描述

**需要实现/修改的函数：**

```c
static void RR_init(struct run_queue *rq);
static void RR_enqueue(struct run_queue *rq, struct proc_struct *proc);
static void RR_dequeue(struct run_queue *rq, struct proc_struct *proc);
static struct proc_struct *RR_pick_next(struct run_queue *rq);
static void RR_proc_tick(struct run_queue *rq, struct proc_struct *proc);
struct sched_class default_sched_class;   // 绑定 name 与上述五个函数指针
```

**功能说明：**

- **该模块在整个系统中的作用**：在 `kern/schedule/sched.c` 提供的通用调度框架之下实现时间片轮转策略。框架只负责“何时切换、切换谁”的流程，本模块负责“可运行进程如何排队、按什么顺序被选中、时间片如何消耗”。
- **需要处理的主要场景**：运行队列初始化；进程变为可运行时尾插入队；进程被选中后出队；从队首选择下一进程；时钟中断到来时递减当前进程时间片并在耗尽时标记重新调度。还需要处理空队列、重复入队、时间片无效或已耗尽等边界情况。
- **与其他模块的交互关系**：`alloc_proc()` 为新进程准备 `rq/run_link/time_slice` 初值；`wakeup_proc()` 和 `schedule()` 通过 `sched_class` 调用本模块的 `enqueue/dequeue/pick_next`；`interrupt_handler()` 通过 `sched_class_proc_tick()` 调用 `proc_tick`；`proc_run()` 完成真正的上下文切换，本模块不直接切换进程。

#### 最终提示词

以下是经过迭代优化后，最终成功实现该功能的提示词：

````markdown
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
````

#### 实现迭代过程

本模块的实现经历了 2 次代码调整，并额外修复了一处前序实验遗留问题，过程如下：

##### 第一次迭代

**遇到的问题：** 初版 RR 模块按标准实现编写，`RR_init()` 只初始化了 `run_list` 和 `proc_num`。编译通过，但评测用例 `tools/test_lab6.c` 在 `memset` 清空 `run_queue` 后直接调用 `init`，随后断言 `test_rq.max_time_slice == MAX_TIME_SLICE` 失败（`kern/test/test_lab6.c:32`）。

**问题解决策略：** 在 `RR_init()` 中显式设置 `rq->max_time_slice = MAX_TIME_SLICE`。该赋值与 `sched_init()` 中原有的赋值一致，不会改变框架行为，但让调度类在独立初始化时也满足接口约定。

**最终结果：** `[Test RR Scheduler] PASS`，RR 的五项接口和 `default_sched_class` 均通过断言检查。

**关键改进点总结（如有）：** 调度类的 `init` 应当把本类依赖的运行队列字段一次性置为确定状态，而不应假设调用方已经设置好 `max_time_slice`。

##### 运行验证阶段：修复前序实验遗留的现场恢复代码

**遇到的问题：** 编译和 RR 单元测试都通过后，在 QEMU 中运行却立即出现 `kernel panic at kern/process/proc.c: panic("initproc exit.")`，用户程序完全没有输出。

**问题解决策略：** 追踪 `do_exit` 的返回地址，确认是 `trap()` 在从 Trap 返回时误判为用户态并调用了 `do_exit(-E_KILLED)`。进一步检查发现 `kern/trap/trapentry.S` 中的 `RESTORE_ALL` 宏是空的——这是 Lab 3/4/5 应补回的前序代码，不是 RR 算法本身的问题。参照 Lab 5 的 `trapentry.S` 恢复 `RESTORE_ALL`：先恢复 `sstatus`、`sepc`，返回用户态时把内核栈顶写入 `sscratch`，再按槽位恢复全部通用寄存器，最后恢复 `sp`。

**最终结果：** `exit` 与 `priority` 用户程序均能正常执行；RR 调度器下 `priority` 的五个子进程获得基本相等的 CPU 时间。

**关键改进点总结（如有）：** 调度算法生效的前提是 Trap 返回路径完整。遇到“算法测试通过但系统起不来”时，应优先排查前序实验的现场保存/恢复代码，而不是怀疑调度逻辑。

#### 与 Lab 5 的实现对比：`schedule()`

**Lab 5 的 `schedule()`**：直接在 `proc_list` 进程总链表上扫描，从当前进程的下一个节点开始找第一个 `PROC_RUNNABLE` 的进程；找不到就运行 `idleproc`。它不维护单独的运行队列，不重新把当前进程入队，也没有时间片概念，因此本质上是“可运行进程的 FIFO 轮转”。

**Lab 6 的 `schedule()`**：清除当前进程的 `need_resched`；若当前进程仍为 `PROC_RUNNABLE`，先调用 `sched_class_enqueue(prev)` 将其交还给调度类；然后 `sched_class_pick_next()` 选择下一进程，`sched_class_dequeue(next)` 将其取出；为空则回退到 `idleproc`，最后 `proc_run(next)`。具体如何排队、如何选择完全由当前 `sched_class` 决定。

**为什么需要这一改动**：Lab 6 要在同一套进程切换流程上支持 RR 和 Stride 两种策略。如果把“扫描进程链表选下一个”写死在 `schedule()` 中，就无法表达 RR 的时间片轮转，也无法表达 Stride 按 `stride` 最小选择进程。把入队、出队、选择、时钟节拍抽象为 `struct sched_class` 的函数指针，框架就只负责切换流程，策略由算法模块实现，新增调度算法时不必改动 `schedule()`。

**不修改可能产生的问题**：`schedule()` 会继续直接扫描 `proc_list`，`run_queue`、`time_slice`、`need_resched` 和 `sched_class` 全部形同虚设；RR 无法按时间片抢占，Stride 无法按优先级分配 CPU；`sched_init()` 选择一个调度类也没有意义，Lab 6 的评测会失败。

#### RR 调度模块的实现与边界处理

- **`RR_init`**：用 `list_init(&rq->run_list)` 建立空的双向循环链表，`proc_num = 0`，并把 `max_time_slice` 设为 `MAX_TIME_SLICE`。
- **`RR_enqueue`**：先用断言确认进程未在队列中（`list_empty(&proc->run_link)` 且 `proc->rq == NULL`），再用 `list_add_before(&rq->run_list, &proc->run_link)` 把进程插到头结点之前，也就是链表尾部，实现“新到进程排在队尾、先到进程先被服务”。若 `time_slice == 0` 或大于 `max_time_slice`，重置为 `max_time_slice`；最后设置 `proc->rq = rq` 并让 `proc_num++`。
- **`RR_dequeue`**：断言进程确实挂在当前队列上，调用 `list_del_init()` 移除节点并将其重新初始化为空，设置 `proc->rq = NULL`，`proc_num--`。使用 `list_del_init` 而不是 `list_del`，保证同一进程再次入队时 `run_link` 是干净的。
- **`RR_pick_next`**：取 `list_next(&rq->run_list)`。若它不等于头结点，说明队列非空，用 `le2proc(le, run_link)` 得到队首进程；否则返回 `NULL`。本函数只选择不删除，出队交给 `schedule()`，避免队列状态被两处同时修改。
- **`RR_proc_tick`**：时间片大于 0 时递减；时间片为 0 时设置 `need_resched = 1`。如果时间片已经是 0，则不会减成负数，同时仍会标记重新调度。

**边界情况处理**：
- **空队列**：`pick_next` 返回 `NULL`，`schedule()` 回退到 `idleproc`，不会解引用空节点。
- **重复入队**：入队前的断言要求 `run_link` 为空且 `rq == NULL`，可及时发现同一进程被重复挂链。
- **重复出队/不在队列**：`dequeue` 断言 `run_link` 非空且 `rq == rq`，避免 `proc_num` 被减成负数或误删其他节点。
- **时间片无效**：新进程 `time_slice` 为 0 或超过上限时，在入队时统一重置为 `max_time_slice`。
- **时间片耗尽**：`proc_tick` 置位 `need_resched`，由 Trap 返回路径触发 `schedule()`，本函数不直接切换。
- **空闲进程**：框架层的 `sched_class_enqueue()` 和 `sched_class_proc_tick()` 会跳过 `idleproc`，因此 RR 模块无需单独处理空闲进程，也不会把 idle 放进运行队列。
- **队列状态一致性**：`run_link`、`proc->rq`、`rq->proc_num` 在入队和出队时成对更新，任何一处遗漏都会破坏后续调度。

#### 测试结果与调度现象

正式评测使用 `make grade`。该目标会把功能模块二的 RR 测试与功能模块三的 Stride 测试一起注入；模块三尚未合入时，完整 `make grade` 会在链接阶段报 `undefined reference to 'stride_sched_class'`，因此完整的 `make grade` 输出待小组模块三合并后补充。

目前先通过 `make build-priority` + `make qemu` 观察 RR 的实际调度行为。`priority` 程序在 RR 调度器下的运行结果如下：

![RR 调度器下 priority 程序的运行结果](./images/lab6_rr_priority_qemu.png)

**QEMU 中观察到的调度现象**：
- 启动时打印 `sched class: RR_scheduler`，说明 `sched_init()` 正确选择了 RR 调度类。
- 父进程设置了优先级 6，五个子进程分别设置优先级 1～5，但 RR 不读取优先级，五个子进程的累计执行次数都在 68.0 万～70.8 万之间，差异主要来自启动和退出时序，而不是优先级。
- 最后的 `sched result: 1 1 1 1 1` 表明各子进程获得的 CPU 时间基本相等，符合“时间片轮转、等优先级等份额”的预期；这也从反面说明 RR 不会按优先级分配 CPU。
- 进程能够反复交替运行，说明时钟中断 → `sched_class_proc_tick` → `need_resched` → `schedule()` → `pick_next/dequeue` 的完整链路工作正常。

#### Round Robin 的优缺点与时间片影响

**优点**：
- 实现简单，只需维护一个 FIFO 运行队列，调度开销低。
- 对同等优先级的进程提供公平的 CPU 时间分配，任何可运行进程都不会被无限期忽略，具有无饥饿性。
- 响应时间有上界：最坏等待时间约为“队列中进程数 × 时间片”，适合分时交互系统。
- 与具体进程行为无关，不需要预知运行时间，通用性好。

**缺点**：
- 完全不区分优先级，无法让高优先级或实时进程获得更多 CPU，本实验的 `priority` 结果正是如此。
- 对 I/O 密集型和 CPU 密集型进程一视同仁，I/O 密集型进程常因等待 I/O 让出 CPU，却仍要和 CPU 密集型进程平分时间片，交互响应不理想。
- 时间片过小会导致频繁上下文切换，增加调度、TLB 与 Cache 失效的开销；时间片过大则退化为 FIFO，交互响应变差。
- 不区分进程剩余工作量，平均周转时间不一定最优。

**时间片大小的影响**：
- **时间片越小**：进程切换越频繁，公平性和响应性更好，但上下文切换与 Cache/TLB 抖动带来的额外开销上升，有效吞吐量下降；极端情况下 CPU 大部分时间花在切换上。
- **时间片越大**：切换开销占比下降，吞吐量上升；但等待时间变长，交互进程响应变慢，调度行为趋近于先来先服务（FIFO）。
- 因此时间片需要在“响应性”和“切换开销”之间折中。ucore 用 `MAX_TIME_SLICE = 5` 个时钟节拍作为默认值，每个进程最多连续运行 5 个 tick，之后重新排队。

#### 拓展思考

**1. 如果要让 AI 生成支持优先级的 RR 调度器，提示词应如何修改？**

需要在 `[RELY]` 中补充 `proc->lab6_priority` 的语义（例如 0 视为 1，数值越大优先级越高），并在 `[SPECIFICATION]` 中明确：
- `enqueue` 不再简单尾插，而是按优先级把进程插入合适位置，或为每个优先级维护一个子队列（多级队列）；
- `pick_next` 优先选择最高优先级队列的队首，同优先级内部仍然按 RR 轮转；
- `proc_tick` 仍只负责时间片递减与 `need_resched`；
- 增加“低优先级进程长期得不到 CPU 时如何老化/提升优先级”的防饥饿要求；
- 增加优先级边界（0、超大值）以及同优先级 FIFO 顺序的验收条件。

这样提示词描述的是“按优先级分配 CPU、同优先级公平轮转”的行为规格，而不是直接规定某种数据结构。

**2. 当前实现是否支持多核调度？**

不支持。当前实现隐含单核假设：
- 全局只有一个 `static struct run_queue __rq` 和一个 `current`，所有 CPU 会竞争同一运行队列；
- `enqueue/dequeue` 没有加锁，`run_link`、`rq`、`proc_num` 的更新在并发下会产生竞态；
- 没有 per-CPU 的运行队列、per-CPU 的 idle 进程和 CPU 亲和性，也没有负载均衡；
- 进程状态 `PROC_RUNNABLE` 的修改与入队/出队之间没有跨核同步与内存屏障。

若要支持多核，提示词需要增加：每 CPU 独立的 `run_queue` 与 `current`、运行队列自旋锁（如 `rq_lock`）、进程状态迁移的原子性要求、per-CPU idle 进程、CPU 间负载均衡接口（`load_balance`/`get_proc`），以及避免同一进程同时出现在两个 CPU 运行队列上的约束。`sched.h` 中预留的 SMP 注释也说明了这一扩展方向。

---

### 功能模块三：Stride Scheduling 调度算法（设计提示词借助 ai 完成）

**负责人：**

#### 模块功能描述

**需要实现/修改的函数：**

```c
// 列出本模块涉及的所有函数签名
```

**功能说明：**

- **该模块在整个系统中的作用**：

- **需要处理的主要场景**：

- **与其他模块的交互关系**：

#### 最终提示词

以下是经过迭代优化后，最终成功实现该功能的提示词：

````markdown
### [PROMPT]

### [RELY]

### [GUARANTEE]

### [SPECIFICATION]

````

#### 实现迭代过程

本模块的实现经历了 [] 次迭代，过程如下：

##### 第一次迭代

**遇到的问题：**

**问题解决策略：**

**最终结果：**

**关键改进点总结（如有）：**

---

### 扩展练习 Challenge 1：实现其他基本调度算法

**负责人：**

#### 模块功能描述

**功能说明：**

#### 最终提示词

````markdown
### [PROMPT]

````

#### 实现迭代过程

**遇到的问题：**

**问题解决策略：**

**最终结果：**

---

### 扩展练习 Challenge 2：Linux 的 CFS 调度算法（感兴趣的同学可以学习并实现，不计入成绩）

**负责人：**

#### 模块功能描述

**功能说明：**

#### 最终提示词

````markdown
### [PROMPT]

````

#### 实现迭代过程

**遇到的问题：**

**问题解决策略：**

**最终结果：**



## 五、测试与验证

<!-- 根据该实验的具体情况，提供完整的测试运行截图，应包含：-->

- 编译及运行成功的输出（make qemu），可能有多个

- 测试通过的结果（make grade）

---

## 六、实验总结与收获

### 对操作系统的理解

1. 本实验最重要的是把**调度机制**与**调度策略**分开。`schedule()` 等框架代码负责进程切换，调度类接口决定进程怎样入队、出队和被选中。RR 按队列顺序分配时间片，让进程轮流运行；Stride 根据优先级调整选择频率，让各进程获得的 CPU 时间与优先级大致成正比。两种算法共用同一框架，区别主要在选择下一进程的规则。

2. OS 原理还涉及多核调度、负载均衡和实时调度。本实验主要讨论单个调度框架中的 RR 与 Stride，没有覆盖这些问题。

### AI 协作开发的经验

有时提示词有一些小的逻辑上或表述上的错误时，我发现AI仍可能根据我喂给它的上下文生成出正确的代码。

---
