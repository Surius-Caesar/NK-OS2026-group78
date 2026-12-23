#include <list.h>
#include <sync.h>
#include <proc.h>
#include <sched.h>
#include <stdio.h>
#include <assert.h>
#include <default_sched.h>
#include <clock.h>
#include "bench.h"

// the list of timer
static list_entry_t timer_list;

static struct sched_class *sched_class;

static struct run_queue *rq;

static inline void
sched_class_enqueue(struct proc_struct *proc)
{
    if (proc != idleproc)
    {
        proc->ready_since = ticks;
        sched_class->enqueue(rq, proc);
        if (sched_class == &srtf_sched_class && proc != current &&
            current != NULL && current != idleproc && current->state == PROC_RUNNABLE &&
            proc->remaining < current->remaining)
            current->need_resched = 1;
    }
}

static inline void
sched_class_dequeue(struct proc_struct *proc)
{
    sched_class->dequeue(rq, proc);
}

static inline struct proc_struct *
sched_class_pick_next(void)
{
    return sched_class->pick_next(rq);
}

void sched_class_proc_tick(struct proc_struct *proc)
{
    if (proc != idleproc)
    {
        if (proc->remaining > 1)
            proc->remaining--;
        sched_class->proc_tick(rq, proc);
    }
    else
    {
        proc->need_resched = 1;
    }
#ifdef BENCH_SCENE
    bench_tick(proc);
#endif
}

static struct run_queue __rq;

void sched_init(void)
{
    list_init(&timer_list);

    sched_class = &ACTIVE_CLASS;

    rq = &__rq;
    rq->max_time_slice = MAX_TIME_SLICE;
    sched_class->init(rq);

    cprintf("sched class: %s\n", sched_class->name);
}

void wakeup_proc(struct proc_struct *proc)
{
    assert(proc->state != PROC_ZOMBIE);
    bool intr_flag;
    local_intr_save(intr_flag);
    {
        if (proc->state != PROC_RUNNABLE)
        {
            if (proc->state == PROC_SLEEPING)
                proc->remaining = proc->service;
            proc->state = PROC_RUNNABLE;
            proc->wait_state = 0;
            if (proc != current)
            {
                sched_class_enqueue(proc);
            }
        }
        else
        {
            warn("wakeup runnable process.\n");
        }
    }
    local_intr_restore(intr_flag);
}

// 根据当前调度类选择下一进程，保留 Lab 4 的中断保护与切换流程。
void schedule(void)
{
    bool intr_flag;
    local_intr_save(intr_flag);
    {
        struct proc_struct *prev = current;
        struct proc_struct *next;
        prev->need_resched = 0;
        if (prev->state == PROC_RUNNABLE) {
            sched_class_enqueue(prev);
        }
        next = sched_class_pick_next();
        if (next != NULL) {
            sched_class_dequeue(next);
        } else {
            next = idleproc;
        }
#ifdef BENCH_SCENE
        bench_dispatch(prev, next);
#endif
        next->runs++;
        if (next != prev) {
            proc_run(next);
        }
    }
    local_intr_restore(intr_flag);
}
