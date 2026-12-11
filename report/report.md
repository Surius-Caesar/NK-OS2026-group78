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
| 2413410-韩芳逸 | |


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
