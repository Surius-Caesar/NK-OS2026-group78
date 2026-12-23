# Lab 6 调度实现与实测记录（2413993）

以下路径均相对 lab6_new，命令在该目录运行。原小组报告、RR 实现和其他成员的标记均保留。

## Module 3

在 kern/schedule/default_sched_stride.c 的 `YOUR CODE:2413993` 下实现 Stride，在 kern/schedule/sched.c 接入。Challenge 1 完成后由 Makefile 选择，未指定 SCHED 时仍为 stride。

```bash
make clean
make build-priority
timeout 8 make qemu
timeout 10 make qemu 'QEMU=qemu-system-riscv64 -serial file:results/priority-repeat.log -monitor none'
```

系统在 init 检查后仍会运行，timeout 用于停止 QEMU。以日志出现退出和内存检查为准。首次并行 make -j8 build-priority 链接时报 syscall.o 格式错误，改用串行 make build-priority 成功。首次终端日志 results/module3.log 有交错和丢字，父进程读回 304000、632000、800000、1020000、1244000，结果 1 2 3 3 4。以下使用独立串口复测 results/priority-serial.log 第 48–74 行（建议截图），完整保留两次输出。

`sched class: stride_scheduler`，父进程优先级 6。以下 time 是子进程检测到截止条件时的毫秒读数，末列为父进程回收时读数。

|PID|权重|acc|time (ms)|实占 %|理论 %|回收 (ms)|
|---:|---:|---:|---:|---:|---:|---:|
|3|1|324000|2010|7.45|6.67|2020|
|4|2|672000|2100|15.46|13.33|2140|
|5|3|888000|2070|20.42|20.00|2180|
|6|4|1108000|2040|25.48|26.67|2200|
|7|5|1356000|2020|31.19|33.33|2230|

合计 4348000。相对首项约 1、2.07、2.74、3.42、4.19，程序取整输出 `sched result: 1 2 3 3 4`，随后出现 `all user-mode processes have quit.` 与 `init check memory pass.`。只有每轮计算成本相近、都持续计算且测量区间基本重合时，acc 占比才近似 CPU 份额。原程序分次 fork，使用开机以来的绝对截止时间，每 4000 轮才检查一次。启动和结束不同步，父进程、打印和约 2 秒的短窗口均影响结果。以首项归一化还会放大首项偏差。

- alloc_proc 初始化空堆节点、stride 0、优先级 1。lab6_set_priority 将零映射为 1。队列初始化清空链表、堆根和计数，保留时间片上限。入队断言归属为空，保存 insert 的新根，维护 rq、计数，仅修复无效时间片。出队检查归属和计数，保存 remove 的返回根，复位指定节点，包括非根。全程复用 PCB 内嵌节点。
- le2proc 还原 PCB。先作 uint32_t 模减，再转 int32_t 并归一化为 −1、0、1，满足斜堆对 −1 的精确判断。0xfffffffe 减 1 得 0xfffffffd，解释为 −3。所有参与比较的逻辑值须处在跨度小于 2³¹ 的区间。最大步长 0x7fffffffU 小于半周期。长期休眠或新加入的进程若与活跃集合相距过大，单步上界本身不能保证全局顺序。
- pick_next 空堆返回 NULL，否则只给根累加一次步长。框架把仍可运行的非 idle 进程重新入队，选择后立即出队，空队列回退 idle。tick 只递减正时间片，到零置 need_resched。五个回调由 stride_sched_class 绑定，RR 和 proc_run 未改。
- 设步长 dᵢ=max(1,⌊2147483647/max(1,pᵢ)⌋)，逻辑累计值为初值加 nᵢdᵢ。在持续可运行的固定集合中，每次只推进最小值，跨度不超过初始跨度与最大步长的较大值。因此 nᵢdᵢ−nⱼdⱼ 有界，长期 nᵢ/nⱼ 趋近 dⱼ/dᵢ，通常近似 pᵢ/pⱼ。等长且用满时间片时可换算为 CPU 份额。整数截断会使相近的大权重落入同一步长，极大权重最终饱和在 1。

独立宿主测试直接包含实际回调，覆盖相等、普通和回绕双向比较、空堆、非根移除、单任务反复入出、时间片保留与恢复、耗尽、零及最大优先级。宿主 GCC 需显式指定工程头文件使用的位宽。结果见 results/stride-check.log。半周期范围之外的行为仅作静态分析。

```bash
gcc -O2 -D__riscv_xlen=64 -nostdinc -fno-builtin -Ilibs -Ikern/{debug,driver,trap,mm,libs,sync,process,schedule} tools/stride_check.c -o /tmp/lab6-stride-2413993
/tmp/lab6-stride-2413993
```

## Challenge 1 复现

```bash
python3 tools/bench.py --policy srtf --scene 2 --repeat 1 --out results/single
python3 tools/bench.py
python3 tools/bench.py --scene 6 --long-burst 12 --out results/contrast
python3 tools/bench_stats.py results/batch
```

默认每种策略独立启动 3 次 QEMU，每次依次运行六个场景。--scene 0 表示全场景。指定新的 --out 可避免覆盖旧数据。手动选择 rr、stride、fifo、sjf、srtf、hrrn 任一策略时可用以下循环，每次看到内存检查后按 Ctrl-A 再按 X 离开 QEMU，进入下一策略。

```bash
for policy in rr stride fifo sjf srtf hrrn; do
    make SCHED="$policy" SCENE=2 build-schedbench || break
    qemu-system-riscv64 -machine virt -nographic -bios default -device loader,file=bin/ucore.img,addr=0x80200000 -icount shift=5,sleep=off
done
make clean
make build-priority
timeout 10 make qemu 'QEMU=qemu-system-riscv64 -serial file:results/regression-repeat.log -monitor none'
```

共享目录观察到时间戳偏差，故 Makefile 强制重编译消费策略、场景及负载参数的对象，指定 TEST 时也重编译 proc.o。普通构建不定义 BENCH_SCENE，测试系统调用、轨迹记录与定时释放关闭。原工程预留 SYS_sleep 但未注册，测试用独立的 NAP 操作，无需改变普通程序的睡眠接口。

### 文件与调度规则

- Makefile、kern/schedule/default_sched.h、sched.c、basic_sched.c（后三个均在 kern/schedule 下）负责策略选择和四种新策略。kern/process/proc.h、proc.c 增加本次入队时间、服务和剩余估计，普通任务默认 10 tick。只在运行时扣减，低估时保留 1 tick 正下限，阻塞唤醒重置下一段，抢占保留余量。
- 四种新策略尾插，归属、链表和计数同步，出队复位节点。FIFO 取队首，SJF 取预计段最短者，SRTF 取剩余最短者，HRRN 用 128 位整数比较 W₁S₂ 与 W₂S₁。W 从本次入队起算。同值保留先入队者。除 FIFO 取首为常数时间外，另三种扫描队列。原 Stride 仍按斜堆自身的同值规则选取。四种策略均无周期轮转，SRTF 在更短任务入队时置当前进程的 need_resched，相等不抢占。用户态中断返回时调度，内核态需等安全点。
- kern/schedule/bench.c、bench.h，kern/syscall/syscall.c，kern/trap/trap.c，libs/bench_ops.h、unistd.h，user/libs/syscall.c、syscall.h，user/schedbench.c 实现测量和负载。父进程停放，所有子进程登记权重、预计段长和延迟并阻塞，下一 tick 开始统一计量。按表中顺序释放同刻任务。单核下按 tick 先记当前运行量，再唤醒到期进程，结束后输出缓冲轨迹。调度器不按 PID 或名称猜测服务量。
- tools/bench.py 与 tools/bench_stats.py 负责启动、校验和统计。results/batch、contrast、single 分别存主实验、对照和单场景复测。每个目录含策略-次数.log、构建日志、status.csv、jobs.csv、runs.csv、summary.csv、failed.csv。失败记录独立保留，不填零。summary 按组给出 valid 及各指标 mean、min、max。空白表示不适用。

### 口径与结果

QEMU 4.1.1，单核 virt，-icount shift=5,sleep=off。一个名义 tick 为 10 ms 虚拟时间。每单位工作执行固定 156250 次双指令汇编循环，volatile 防止删除。提示来自指令预算，实际 CPU 由中断计数，内核和切换也消耗虚拟指令，可能出现 4 单位测到 5 tick。结果不能直接推断真实硬件耗时。

E 行依次为相对 tick、事件和任务号。A 首次就绪，R 实际切入（−1 为空闲），P 被换下仍就绪，B 睡眠，W 唤醒，F 完成。J 行为任务号、CPU tick、前 30 tick 内的 CPU tick。响应为首次切入减 A，周转为 F 减 A，等待累计 A、P、W 到下一次 R 的区间。吞吐为完成数乘 100 除以组耗时。只计 prev 与 next 不同的切换，含起止的 idle 边界。脚本还核验每个任务的 CPU 时间与轨迹一致、周转等于运行加等待加睡眠。

主实验 108 组有效，432 条进程记录。对照 18 组有效，198 条进程记录。每格为 3 次均值，同一条件三次的最小与最大相同，符合固定指令计时的特性。下表响应、周转、等待用 tick，吞吐用任务/虚拟秒，切换为次。完整精度及范围见各目录 summary.csv。

|场景|策略|响应|周转|等待|吞吐|切换|
|---|---|---:|---:|---:|---:|---:|
|1|fifo|17.33|30.00|17.33|7.89|4.00|
|1|hrrn|17.33|30.00|17.33|7.89|4.00|
|1|rr|4.67|25.33|12.67|7.89|9.00|
|1|sjf|6.00|18.67|6.00|7.89|4.00|
|1|srtf|6.00|18.67|6.00|7.89|4.00|
|1|stride|4.67|23.67|11.00|7.89|6.00|
|2|fifo|12.50|30.50|12.50|5.56|3.00|
|2|hrrn|12.50|30.50|12.50|5.56|3.00|
|2|rr|1.50|21.50|3.50|5.56|4.00|
|2|sjf|12.50|30.50|12.50|5.56|3.00|
|2|srtf|0.00|20.00|2.00|5.56|4.00|
|2|stride|4.00|24.00|6.00|5.56|4.00|
|3|fifo|42.00|84.00|42.00|2.38|4.00|
|3|hrrn|42.00|84.00|42.00|2.38|4.00|
|3|rr|5.00|124.00|82.00|2.38|28.00|
|3|sjf|42.00|84.00|42.00|2.38|4.00|
|3|srtf|42.00|84.00|42.00|2.38|4.00|
|3|stride|5.00|124.00|82.00|2.38|20.00|
|4|fifo|42.00|84.00|42.00|2.38|4.00|
|4|hrrn|42.00|84.00|42.00|2.38|4.00|
|4|rr|5.00|124.00|82.00|2.38|28.00|
|4|sjf|42.00|84.00|42.00|2.38|4.00|
|4|srtf|42.00|84.00|42.00|2.38|4.00|
|4|stride|5.00|105.67|63.67|2.38|21.00|
|5|fifo|1.00|57.00|21.50|2.99|10.00|
|5|hrrn|1.00|57.00|21.50|2.99|10.00|
|5|rr|1.00|47.50|12.00|3.64|15.00|
|5|sjf|1.00|57.00|21.50|2.99|10.00|
|5|srtf|1.00|40.50|5.00|3.64|11.00|
|5|stride|2.50|47.50|12.00|3.64|12.00|
|6|fifo|18.73|23.91|18.73|19.30|12.00|
|6|hrrn|8.91|14.09|8.91|19.30|12.00|
|6|rr|12.09|20.55|15.36|19.30|14.00|
|6|sjf|8.91|14.09|8.91|19.30|12.00|
|6|srtf|8.91|14.09|8.91|19.30|12.00|
|6|stride|9.73|19.73|14.55|19.30|14.00|

### 轨迹核对、截图与适用范围

1. 同时入队的任务 0、1、2 服务量为 24、4、10。FIFO 手算依次完成于 24、28、38，短任务 1 等待 24。SJF 顺序 1、2、0，完成于 4、14、38，平均等待 (0+4+14)/3=6。与 batch/fifo-1.log 和 batch/sjf-1.log 的 CASE 1 一致。FIFO 适合顺序批处理，SJF 适合可预测的短作业，后者改善平均周转。
2. 动态到达时任务 0 需要 32，任务 1 在 7 到达、需要 4。SJF 在 32 才调度任务 1，响应 25。SRTF 轨迹为 0 R 0 → 7 A 1 → 7 P 0 → 7 R 1 → 11 F 1 → 11 R 0 → 36 F 0。到达至切换为 0 个完整 tick，不能据此断言没有指令开销。建议截 batch/srtf-1.log 第 67–79 行，对照 batch/sjf-1.log 的 CASE 2。SRTF 对时延敏感且有可靠估计的任务有利。
3. 同权三个任务各计算 42 单位，窗口为共同活跃的前 30 tick。RR 和 Stride 均分到 10/10/10，四种新策略均为 30/0/0。RR 适合无估计的分时负载，28 次切换多于 Stride 的 20 次和其余策略的 4 次。整组同为 126 tick，当前精度无法估计每次切换耗时。
4. 工作量不变，权重改为 1/2/3，Stride 分到 5/10/15，即 16.67%/33.33%/50%，适合按权分配。RR 仍然均分，其余策略仍为 100%/0%/0%。截 batch/stride-1.log 的 CASE 4 末尾三行 J。该固定窗口与原 priority 的短时计数采用不同口径。
5. 交互任务计算 5 段各 2 单位，段间睡眠 4 tick，另一个任务计算 45 单位。四次唤醒延迟的平均/最大值分别为 SRTF 0/0、RR 1/1、Stride 2.25/6、FIFO、SJF 和 HRRN 各 10.25/41。后三者首次唤醒要等待计算任务结束，空闲期增加，吞吐从 3.64 降到 2.99。截 batch/srtf-1.log 第 110–140 行和 batch/fifo-1.log 的 CASE 5。
6. 首个 4 单位任务和长任务同时释放，后续 9 个短任务从 tick 2 起每 3 tick 到达。长任务为 16 时 SJF、SRTF、HRRN 均等待 41。改为 12 后，tick 12 时长任务和 tick 8 到达的短任务响应比同为 2，HRRN 按入队顺序选择长任务，等待从 41 降至 12。SJF、SRTF 仍等 41。代价是 HRRN 平均周转 18.82，高于同组 SJF 的 13.73。HRRN 适合需要兼顾排队时长的非抢占批处理，有限到达只显示饥饿风险。建议截 contrast/hrrn-1.log 第 52–70 行与 contrast/summary.csv。

### 结束状态

单场景复测 results/single 为 SRTF 场景 2，1 次有效。最后执行 make clean、make build-priority 和带独立串口的 timeout 10 make qemu，默认 Stride。results/regression.log 的五个 acc 依次为 304000、644000、832000、1084000、1328000，输出 1 2 3 4 4，退出与内存检查通过。此处不把短时比例记为精确匹配。构建保留原 user/testbss.c 的数组越界警告。本轮未运行独立课程评分脚本。
