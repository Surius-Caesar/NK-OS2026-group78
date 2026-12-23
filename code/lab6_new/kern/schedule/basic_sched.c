#include <proc.h>
#include <default_sched.h>
#include <assert.h>
#include <clock.h>

static void queue_init(struct run_queue *rq)
{
    list_init(&rq->run_list);
    rq->proc_num = 0;
    rq->lab6_run_pool = NULL;
}

static void enqueue(struct run_queue *rq, struct proc_struct *p)
{
    assert(!p->rq && list_empty(&p->run_link) && p != idleproc);
    list_add_before(&rq->run_list, &p->run_link);
    p->rq = rq;
    rq->proc_num++;
}

static void dequeue(struct run_queue *rq, struct proc_struct *p)
{
    assert(p->rq == rq && rq->proc_num && !list_empty(&p->run_link));
    list_del_init(&p->run_link);
    p->rq = NULL;
    rq->proc_num--;
}

enum rule { FIFO, SJF, SRTF, HRRN };

static struct proc_struct *choose(struct run_queue *rq, enum rule rule)
{
    struct proc_struct *best = NULL;
    list_entry_t *head = &rq->run_list;
    uint64_t now = ticks;
    for (list_entry_t *it = list_next(head); it != head; it = list_next(it)) {
        struct proc_struct *p = le2proc(it, run_link);
        if (rule == FIFO)
            return p;
        // Compare W/S directly. A strict improvement preserves FIFO ties.
        if (!best || (rule == SJF && p->service < best->service) ||
            (rule == SRTF && p->remaining < best->remaining) ||
            (rule == HRRN &&
             (__uint128_t)(now - p->ready_since) * best->service >
             (__uint128_t)(now - best->ready_since) * p->service))
            best = p;
    }
    return best;
}

static void no_preempt(struct run_queue *rq, struct proc_struct *p) {}

#define POLICY(prefix, rule) \
    static struct proc_struct *prefix##_pick_next(struct run_queue *rq) \
    { return choose(rq, rule); } \
    struct sched_class prefix##_sched_class = { \
        .name = #prefix "_scheduler", .init = queue_init, \
        .enqueue = enqueue, .dequeue = dequeue, \
        .pick_next = prefix##_pick_next, .proc_tick = no_preempt, \
    }

// SRTF checks arrivals in sched_class_enqueue after charging the running tick.
POLICY(fifo, FIFO);
POLICY(sjf, SJF);
POLICY(srtf, SRTF);
POLICY(hrrn, HRRN);
