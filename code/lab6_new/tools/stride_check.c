// Host-only boundary tests for the actual static scheduler callbacks.
#include "default_sched_stride.c"

void __panic(const char *file, int line, const char *fmt, ...)
{
    __builtin_trap();
}

int main(void)
{
    struct run_queue q = {.max_time_slice = 7};
    struct proc_struct a = {0}, b = {0};
    skew_heap_entry_t *x = &a.lab6_run_pool, *y = &b.lab6_run_pool;
    stride_init(&q);
    assert(q.max_time_slice == 7 && !stride_pick_next(&q));
    assert(proc_stride_comp_f(x, y) == 0);
    b.lab6_stride = 1;
    assert(proc_stride_comp_f(x, y) == -1 && proc_stride_comp_f(y, x) == 1);
    a.lab6_stride = 0xfffffffeU;
    assert(proc_stride_comp_f(x, y) == -1 && proc_stride_comp_f(y, x) == 1);
    b.time_slice = 8;
    stride_enqueue(&q, &b);
    a.time_slice = 2;
    stride_enqueue(&q, &a);
    assert(q.lab6_run_pool == x && a.time_slice == 2 && b.time_slice == 7);
    stride_dequeue(&q, &b);
    assert(q.proc_num == 1 && q.lab6_run_pool == x && !b.rq && !y->parent);
    assert(stride_pick_next(&q) == &a && a.lab6_stride == 0x7ffffffdU);
    assert(q.proc_num == 1);
    stride_dequeue(&q, &a);
    a.lab6_priority = 0xffffffffU;
    for (int i = 0; i < 10; i++) {
        uint32_t before = a.lab6_stride;
        stride_enqueue(&q, &a);
        assert(stride_pick_next(&q) == &a && a.lab6_stride == before + 1);
        stride_dequeue(&q, &a);
        assert(!q.proc_num && !q.lab6_run_pool && !a.rq);
    }
    stride_proc_tick(&q, &a);
    assert(a.time_slice == 1 && !a.need_resched);
    stride_proc_tick(&q, &a);
    assert(a.time_slice == 0 && a.need_resched);
    a.need_resched = 0;
    stride_proc_tick(&q, &a);
    assert(a.time_slice == 0 && a.need_resched);
    return 0;
}
