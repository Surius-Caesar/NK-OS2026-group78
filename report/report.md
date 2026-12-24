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
| 2413993-徐锐 | 功能模块3，challenge1 |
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
| 2413993-徐锐 | codex VScode插件，ChatGPT桌面版 | GPT-6.3 astra |  |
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

合并两个调度模块后，`make grade` 中的 RR 和 Stride 检查均通过，总分为 60/60，完整输出见第五章。

当前工程默认启用 Stride。复现下图的 RR 调度结果时，两条命令均指定 `SCHED=rr`，确保构建和启动阶段使用同一调度类。

```bash
make SCHED=rr build-priority
make SCHED=rr qemu
```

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

**负责人：** 2413993 徐锐

#### 模块功能描述

RR 让就绪进程轮流使用时间片。若三个持续计算的进程权重分别为 1、2、3，希望它们在相同时间内大致得到 1、2、3 份 CPU 时间。Stride 的做法是为每个进程记录累计值 `lab6_stride`，每次选累计值最小的进程，选中后按权重的倒数增加累计值。权重越大，增量越小，进程也就越早再次成为最小者。

在 [default_sched_stride.c](../code/lab6_new/kern/schedule/default_sched_stride.c) 中，`stride_sched_class` 将五个回调接入通用调度框架。`sched_init()` 使用编译时选定的调度类，默认策略为 Stride。

| 函数 | 实现及约束 |
|---|---|
| `proc_stride_comp_f` | 用 `le2proc` 从斜堆节点取得 PCB，比较累计值，严格返回 −1、0 或 1。斜堆合并代码用 `comp(a,b) == -1` 判断先后，直接返回任意负差值会导致误判。 |
| `stride_init` | 初始化链表，清空堆根和进程计数，保留框架设置的最大时间片。 |
| `stride_enqueue` | 断言进程尚未入队，插入 PCB 内嵌节点并保存返回的堆根。仅在时间片非正或超出上限时重置，随后设置队列归属并递增计数。 |
| `stride_dequeue` | 检查归属和计数，移除指定节点，保存新根，重新初始化节点，清空归属并递减计数。 |
| `stride_pick_next` | 空堆返回 `NULL`，由框架选择空闲进程。非空时取根节点，给选中进程累计一次步长。 |
| `stride_proc_tick` | 正时间片减一，耗尽时置 `need_resched`，实际切换交给调度框架。 |

这里有一个容易忽略的调用顺序。`stride_pick_next()` 更新根节点后，它的累计值可能已经大于子节点。此时 `schedule()` 紧接着调用 `dequeue` 移除这个根，斜堆通过合并左右子树恢复顺序。如果在选择函数中也执行删除，就会重复出队。进程下一次入队时仍保留累计值，否则每次从零开始都会破坏按权分配。

#### 最终提示词

`[RELY]` 给出斜堆比较器约定、PCB 字段和调用顺序，`[GUARANTEE]` 固定六个函数签名及调度类，`[SPECIFICATION]` 逐项规定队列状态变化，并用跨越回绕点的一对具体数值检验比较规则。完整提示词同时收录在 [prompt.md](prompt.md)。

<details>
<summary>展开完整提示词</summary>

````markdown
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
````

</details>

#### 步长与回绕边界

设 $B=2^{31}-1$。代码先将零权重按 1 处理，再对整除结果设下限 1，防止除零或极大权重使累计值停滞。比较时先做 32 位无符号减法，再将差值解释为有符号数。例如从 `0xfffffffe` 到 `0x00000001` 只前进了 3，前者减后者得到 `0xfffffffd`，解释为 −3，前者仍应先运行。

这一判断要求同时比较的逻辑累计值跨度小于 $2^{31}$。限制最大步长可以控制一次推进的幅度，但不能保证长期休眠后归队的进程始终满足这个条件。

#### 按权分配的实测结果

下表取自第五章 QEMU 输出中的 `child` 行。五个进程执行相同的计算循环，总计完成 4,280,000 次。用各自的 `acc` 除以总量估计计算份额，理论份额按权重除以 15 计算。

| PID | 权重 | acc | 子进程结束读数（ms） | 计算份额 | 理论份额 |
|---:|---:|---:|---:|---:|---:|
| 3 | 1 | 348,000 | 2010 | 8.13% | 6.67% |
| 4 | 2 | 668,000 | 2030 | 15.61% | 13.33% |
| 5 | 3 | 880,000 | 2020 | 20.56% | 20.00% |
| 6 | 4 | 1,116,000 | 2020 | 26.07% | 26.67% |
| 7 | 5 | 1,268,000 | 2010 | 29.63% | 33.33% |

程序以第一个子进程为基准，五个计数之比约为 1∶1.92∶2.53∶3.21∶3.64，取整后得到 `1 2 3 3 4`。计算量随权重增加，但权重 5 的份额比理论值低约 3.71 个百分点。[priority.c](../code/lab6_new/user/priority.c) 依次创建子进程，按开机后的统一截止时刻结束，每完成 4000 次计算才检查一次时间。输出中的 `time` 是读钟时刻，不能当成独占 CPU 的时长。启动先后、初始调度和截止检查粒度都会影响短窗口结果。Challenge 1 的场景 4 改用共同活跃窗口内的实际运行 tick 进一步验证比例。

#### 为什么长期时间片数与权重近似成正比

设固定的一组进程始终就绪，权重 $p_i$ 为正且保持不变。将回绕前后的累计值按逻辑顺序展开，进程 $i$ 被选中 $n_i$ 次后有

$$
s_i=s_i(0)+n_i d_i,\qquad d_i=\max(1,\lfloor B/p_i\rfloor).
$$

每轮只推进当前最小值。若本轮最小值为 $m$，更新后的值至多为 $m+\max_i d_i$，其他值不变，新的最小值也不会降低。因此整个集合的跨度始终不超过初始跨度和最大步长中的较大者。在满足回绕比较条件时，任意两个进程的 $n_i d_i-n_j d_j$ 都有界。随着调度次数增加，将该差值除以 $n_j$，就得到

$$
\frac{n_i}{n_j}\longrightarrow\frac{d_j}{d_i}\approx\frac{p_i}{p_j}.
$$

等长时间片都被用满时，调度次数之比才对应 CPU 时间之比。整除会带来舍入误差，极大权重还会使多个步长同时降到 1。频繁阻塞或提前让出 CPU 的进程也不满足上述等长运行假设。

---

### 扩展练习 Challenge 1：实现其他基本调度算法

**负责人：** 2413993 徐锐

#### 模块功能描述

在 RR 和 Stride 的基础上增加 FIFO、SJF、SRTF 和 HRRN。实验关注三个问题：短作业能否尽早完成，持续计算的进程如何分享 CPU，以及短作业不断到来时长作业要等多久。

[basic_sched.c](../code/lab6_new/kern/schedule/basic_sched.c) 中的四种策略共用 `queue_init()`、`enqueue()` 和 `dequeue()`。进程就绪后从队尾加入，`choose()` 只负责选择，出队仍由框架完成。遍历中只有严格更优的候选才能替换当前选择，因此同值时保留先入队者。

| 策略 | 选择依据 | 抢占与代价 |
|---|---|---|
| FIFO | 直接取队首 | 非抢占，选择为 O(1)，长作业可能阻塞后续任务 |
| SJF | 预计下一段 CPU 服务时间最短 | 非抢占，扫描队列为 O(n)，需要服务时间估计 |
| SRTF | 预计剩余时间最短 | 更短任务就绪时请求抢占，选择为 O(n) |
| HRRN | 响应比 $(W+S)/S$ 最大 | 非抢占，选择为 O(n)，等待越久越有机会被选中 |

四种策略的 `proc_tick` 都不做周期性轮转。SRTF 的抢占发生在 [sched.c](../code/lab6_new/kern/schedule/sched.c) 的入队路径。时钟节拍先扣减运行进程的剩余估计量，最低保留 1。新进程入队时，若剩余估计严格小于当前可运行进程，就设置当前进程的 `need_resched`，到安全调度点再切换。相等时继续运行，避免额外切换。

HRRN 中 $W$ 从本次就绪入队算起，不含睡眠时间，$S$ 是预计服务量。比较两个响应比时可以约去公共项 1，使用 128 位整数比较 $W_1S_2$ 和 $W_2S_1$，避免浮点运算和整除截断。普通进程初始估计为 10 tick。测试进程在释放前登记由计算量推得的预计段长，与运行后统计的 CPU tick 分开保存。

#### 最终提示词

在接口规格之外，提示词还规定了测试任务何时释放、哪些时间计入等待、如何保留每次运行的轨迹。这样可以由事件序列独立核对汇总指标。测试将公平性负载细分为等权和异权两个场景，因此五类负载共对应六个场景。

<details>
<summary>展开完整提示词</summary>

````markdown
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
````

</details>

#### 实验设计与统计方法

[schedbench.c](../code/lab6_new/user/schedbench.c) 先让各任务登记参数并阻塞，再由 [bench.c](../code/lab6_new/kern/schedule/bench.c) 在统一起点后按 tick 释放任务。交互负载使用测试专用的 `NAP` 操作模拟睡眠。轨迹先缓存在内核中，测试结束后集中打印，减少串口输出对调度的干扰。

单核 QEMU 4.1.1 使用 `-icount shift=5,sleep=off`，每 tick 对应约 10 ms 虚拟时间。主实验按 6 种策略、6 个场景、每组 3 次统计，共 108 条有效场景记录、432 条进程记录。场景 6 的对照实验另有 18 条有效场景记录、198 条进程记录。两组均无失败。同一配置三次测量的主要指标相同，以下列均值。固定指令计时下的重复性不能直接外推到真实硬件。

[逐进程数据](../code/lab6_new/results/batch/jobs.csv) 中，响应时间为首次运行减首次就绪，周转时间为完成减首次就绪，等待时间只累计就绪但未运行的区间。每个任务都应满足“周转时间＝运行时间＋等待时间＋睡眠时间”。吞吐量按完成数除以整组虚拟秒数计算。切换次数仅统计前后进程不同的事件，包括实验起止的空闲进程切换。

#### 实验结果与分析

##### 场景 1、2：短作业在什么时候到达

场景 1 中，任务 0、1、2 同时就绪，服务量依次为 24、4、10。下表时间单位为 tick，数据取自[主实验汇总](../code/lab6_new/results/batch/summary.csv)。

| 策略 | 平均响应 | 平均周转 | 平均等待 | 切换次数 |
|---|---:|---:|---:|---:|
| FIFO | 17.33 | 30 | 17.33 | 4 |
| SJF | 6 | 18.67 | 6 | 4 |
| SRTF | 6 | 18.67 | 6 | 4 |
| HRRN | 17.33 | 30 | 17.33 | 4 |
| RR | 4.67 | 25.33 | 12.67 | 9 |
| Stride | 4.67 | 23.67 | 11 | 6 |

FIFO 按 0、1、2 执行，三个任务分别等待 0、24、28 tick。SJF 按 1、2、0 执行，等待时间变为 0、4、14 tick，平均值从 17.33 降至 6。两者都在第 38 tick 完成全部任务。RR 的平均首次响应更短，但任务首次运行后仍需排队，平均周转时间高于 SJF。

场景 2 中，任务 0 从时刻 0 开始运行，需要 32 tick。任务 1 在第 7 tick 到达，只需要 4 tick。[SJF 轨迹](../code/lab6_new/results/batch/sjf-1.log) 和 [SRTF 轨迹](../code/lab6_new/results/batch/srtf-1.log) 的 `CASE 2` 可还原为以下时间线。

```text
SJF    [0,32) 任务0 ── [32,36) 任务1
SRTF   [0,7)  任务0 ── [7,11) 任务1 ── [11,36) 任务0
```

SJF 让短任务等了 25 tick。SRTF 在第 7 tick 依次记录到达、换下任务 0、切入任务 1，短任务在第 11 tick 已完成，代价是长任务推迟 4 tick 完成。这里的零响应只表示没有跨过完整的 tick。

##### 场景 3、4：相同工作量下的 CPU 分配

三个任务各计算 42 单位。若只比较完成后的累计 CPU 时间，三者都需要做完相同的工作，难以看出分配顺序。取三个任务共同活跃的前 30 tick，按任务 0、1、2 的顺序统计实际运行量。

| 策略 | 等权窗口（tick） | 权重 1∶2∶3 窗口（tick） | 等权全程切换次数 |
|---|---:|---:|---:|
| FIFO | 30 / 0 / 0 | 30 / 0 / 0 | 4 |
| SJF | 30 / 0 / 0 | 30 / 0 / 0 | 4 |
| SRTF | 30 / 0 / 0 | 30 / 0 / 0 | 4 |
| HRRN | 30 / 0 / 0 | 30 / 0 / 0 | 4 |
| RR | 10 / 10 / 10 | 10 / 10 / 10 | 28 |
| Stride | 10 / 10 / 10 | 5 / 10 / 15 | 20 |

RR 两次都均分 CPU。Stride 在异权窗口内分得 5、10、15 tick，恰好对应 1∶2∶3。这与模块三使用不同启动时刻和累计计算量得到的短时偏差可以同时成立。其余策略在相同估计下先选任务 0，后续没有更短的新任务触发抢占。等权实验均耗时 126 tick，现有计时精度无法从切换次数差异推算一次切换的耗时。

##### 场景 5：睡眠任务唤醒后还要等多久

交互任务执行 5 段计算，每段 2 单位，段间睡眠 4 tick，另一个任务连续计算 45 单位。四次唤醒分别计时，避免首次响应掩盖后续等待。

| 策略 | 平均唤醒延迟（tick） | 最大唤醒延迟（tick） | 平均周转（tick） | 吞吐量（任务/虚拟秒） |
|---|---:|---:|---:|---:|
| FIFO | 10.25 | 41 | 57 | 2.99 |
| SJF | 10.25 | 41 | 57 | 2.99 |
| SRTF | 0 | 0 | 40.50 | 3.64 |
| HRRN | 10.25 | 41 | 57 | 2.99 |
| RR | 1 | 1 | 47.50 | 3.64 |
| Stride | 2.25 | 6 | 47.50 | 3.64 |

FIFO、SJF 和 HRRN 首次唤醒时，计算任务已经占用 CPU，交互任务要等 41 tick。之后它再次睡眠时，计算任务已经完成，CPU 只能空等。SRTF 允许短任务在唤醒后抢占，使后续睡眠和后台计算重叠，整组耗时由 67 降至 55 tick。对于缺少可靠服务时间估计的交互负载，RR 在本组也能将最大唤醒延迟限制在 1 tick。

##### 场景 6：HRRN 能否缩短长作业等待

一个 4 单位短任务和长任务同时就绪，另有 9 个短任务从第 2 tick 起每隔 3 tick 到达。保持到达顺序不变，仅将长任务的服务量从 16 改为 12，得到[对照实验](../code/lab6_new/results/contrast/summary.csv)。

| 策略 | 长任务等待（16） | 长任务等待（12） | 平均周转（16） | 平均周转（12） |
|---|---:|---:|---:|---:|
| FIFO | 4 | 4 | 23.91 | 20.27 |
| SJF | 41 | 41 | 14.09 | 13.73 |
| SRTF | 41 | 41 | 14.09 | 13.73 |
| HRRN | 41 | 12 | 14.09 | 18.82 |
| RR | 40 | 40 | 20.55 | 20.18 |
| Stride | 41 | 41 | 19.73 | 19.36 |

主实验中，HRRN 与 SJF 都让长任务等待了 41 tick。对照组在第 12 tick 出现了关键的平局。长任务的响应比为 $(12+12)/12=2$，第 8 tick 到达的短任务响应比为 $(4+4)/4=2$。HRRN 优先选择先入队的长任务，因此它只等待 12 tick。若长任务服务量仍为 16，此时响应比只有 1.75，短任务仍占优。[对照轨迹](../code/lab6_new/results/contrast/hrrn-1.log) 记录了这一选择。

提前服务长任务也让后续短任务等得更久。对照组 HRRN 的平均周转为 18.82 tick，高于 SJF 的 13.73 tick。有限批次只能展示长作业被反复推迟的风险，不能据此证明无限期饥饿。

#### 各算法的适用范围

按到达顺序处理且任务长度相近时，FIFO 选择成本最低。服务时间可估计的批处理可以用 SJF 降低平均周转，若还需照顾已经等待很久的任务，可选 HRRN。短任务动态到达且允许抢占时，SRTF 能更快响应，但依赖剩余时间估计。对事先不知道运行长度的分时任务，RR 提供轮转机会。若持续竞争 CPU 的任务有明确的份额要求，Stride 更适合按权分配。

---

### 扩展练习 Challenge 2：Linux 的 CFS 调度算法（感兴趣的同学可以学习并实现，不计入成绩）

**负责人：** 没做

## 五、测试与验证

<!-- 根据该实验的具体情况，提供完整的测试运行截图，应包含：-->

- 编译及运行成功的输出（make qemu），可能有多个

  ```bash
  make clean
  make build-priority
  make qemu
  ```
  ![Stride 调度下 priority 的运行结果](images/lab6_stride_priority.png)

- 测试通过的结果（make grade）

  ```bash
  make grade
  ```
  ![make grade 评分结果 60/60](images/lab6_stride_grade.png)


---

## 六、实验总结与收获

### 对操作系统的理解

1. 本实验最重要的是把**调度机制**与**调度策略**分开。`schedule()` 等框架代码负责进程切换，调度类接口决定进程怎样入队、出队和被选中。RR 按队列顺序分配时间片，让进程轮流运行；Stride 根据优先级调整选择频率，让各进程获得的 CPU 时间与优先级大致成正比。两种算法共用同一框架，区别主要在选择下一进程的规则。

2. OS 原理还涉及多核调度、负载均衡和实时调度。本实验主要讨论单个调度框架中的 RR 与 Stride，没有覆盖这些问题。

### AI 协作开发的经验

有时提示词有一些小的逻辑上或表述上的错误时，我发现AI仍可能根据我喂给它的上下文生成出正确的代码。

---
