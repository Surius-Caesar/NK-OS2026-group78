#include <defs.h>
#include <list.h>
#include <proc.h>
#include <assert.h>
#include <default_sched.h>

//lab6 function2 MY CODE:2413410

/*
 * Round-Robin（时间片轮转）调度器。
 *
 * 所有可运行进程通过 proc->run_link 挂入 rq->run_list 这条双向链表：
 *   - 入队时插入到链表尾部（list_add_before(head) 即尾插），保证先来先服务；
 *   - 选择下一进程时取链表首元素，取到后立即出队由 schedule() 调用 dequeue 完成；
 *   - 时钟中断每到来一次调用 proc_tick 消耗一个时间片，耗尽时置 need_resched。
 * 运行队列中的 proc_num、进程的 rq 指针与 run_link 三者始终保持一致。
 */

static void
RR_init(struct run_queue *rq)
{
    list_init(&(rq->run_list));
    rq->proc_num = 0;
    // 初始化时给出默认时间片上限，使调度类脱离 sched_init() 也能独立工作。
    rq->max_time_slice = MAX_TIME_SLICE;
}

static void
RR_enqueue(struct run_queue *rq, struct proc_struct *proc)
{
    // 同一进程不能重复入队：入队前 run_link 必须为空，且不属于其他队列。
    assert(list_empty(&(proc->run_link)));
    assert(proc->rq == NULL);

    // 尾插：list_add_before(head) 把新节点放在头结点之前，即链表末尾。
    list_add_before(&(rq->run_list), &(proc->run_link));

    // 时间片无效（新进程或已耗尽）或超过队列上限时，重置为最大时间片。
    if (proc->time_slice == 0 || proc->time_slice > rq->max_time_slice)
    {
        proc->time_slice = rq->max_time_slice;
    }

    proc->rq = rq;
    rq->proc_num++;
}

static void
RR_dequeue(struct run_queue *rq, struct proc_struct *proc)
{
    // 只有确实挂在当前队列上的进程才能出队。
    assert(!list_empty(&(proc->run_link)));
    assert(proc->rq == rq);

    list_del_init(&(proc->run_link));
    proc->rq = NULL;
    rq->proc_num--;
}

static struct proc_struct *
RR_pick_next(struct run_queue *rq)
{
    // 队首即下一个应运行的进程；空队列返回 NULL，由 schedule() 回退到 idleproc。
    list_entry_t *le = list_next(&(rq->run_list));
    if (le != &(rq->run_list))
    {
        return le2proc(le, run_link);
    }
    return NULL;
}

static void
RR_proc_tick(struct run_queue *rq, struct proc_struct *proc)
{
    // 每来一个时钟节拍消耗一个时间片，耗尽后请求重新调度。
    if (proc->time_slice > 0)
    {
        proc->time_slice--;
    }
    if (proc->time_slice == 0)
    {
        proc->need_resched = 1;
    }
}

// 把 RR 的五个操作接入统一调度框架，sched_init() 通过该结构体选择调度策略。
struct sched_class default_sched_class = {
    .name = "RR_scheduler",
    .init = RR_init,
    .enqueue = RR_enqueue,
    .dequeue = RR_dequeue,
    .pick_next = RR_pick_next,
    .proc_tick = RR_proc_tick,
};
