#ifdef BENCH_SCENE
#include <proc.h>
#include <sched.h>
#include <clock.h>
#include <assert.h>
#include <stdio.h>
#include <string.h>
#include <bench_ops.h>
#include "bench.h"

// Single-user lab harness. Only the coordinator and its children participate.
// Trap entry disables interrupts. Buffer events until the last child exits.
#define LIMIT 16
static struct job {
    struct proc_struct *p;
    int due, cpu, share;
    bool released;
} jobs[LIMIT];
static struct event {
    int time, id;
    char type;
} events[512];
static struct proc_struct *owner;
static int count, registered, done, used;
static uint64_t start;
static bool armed, active;

static int index_of(struct proc_struct *p)
{
    for (int i = 0; i < count; i++)
        if (jobs[i].p == p)
            return i;
    return -1;
}

static void record(char type, int id)
{
    assert(used < 512);
    events[used++] = (struct event){ticks - start, id, type};
}

static void park(void)
{
    current->state = PROC_SLEEPING;
    current->wait_state = 0;
    schedule();
}

int bench_call(uint64_t a[])
{
    int id = a[1];
    switch (a[0]) {
    case SCENARIO:
        return BENCH_SCENE;
    case BEGIN:
        if (owner || id < 1 || id > LIMIT)
            return -1;
        owner = current;
        count = id;
        registered = done = used = 0;
        memset(jobs, 0, sizeof(jobs));
        return 0;
    case REGISTER:
        if (!owner || current->parent != owner || id < 0 || id >= count ||
            jobs[id].p || !a[2] || a[2] > 10000 || a[3] > 10000 ||
            !a[4] || a[4] > 10000)
            return -1;
        jobs[id].p = current;
        jobs[id].due = a[3];
        current->service = current->remaining = a[2];
        current->lab6_priority = a[4];
        current->lab6_stride = current->time_slice = 0;
        registered++;
        park();
        return 0;
    case PARK:
        if (current != owner)
            return -1;
        armed = 1;
        park();
        return 0;
    case NAP: {
        int i = index_of(current);
        if (!active || i < 0 || id <= 0 || id > 10000)
            return -1;
        jobs[i].due = ticks - start + id;
        record('B', i);
        park();
        return 0;
    }
    case REPORT:
        if (current != owner || done != count)
            return -1;
        for (int i = 0; i < used; i++)
            cprintf("E %d %c %d\n", events[i].time, events[i].type, events[i].id);
        for (int i = 0; i < count; i++)
            cprintf("J %d %d %d\n", i, jobs[i].cpu, jobs[i].share);
        owner = NULL;
        count = 0;
        return 0;
    }
    return -1;
}

void bench_tick(struct proc_struct *p)
{
    if (armed && registered == count) {
        start = ticks;
        armed = 0;
        active = 1;
    }
    if (!active)
        return;
    int t = ticks - start;
    for (int i = 0; i < count; i++) {
        struct job *j = &jobs[i];
        if (j->p == p && t > 0) {
            j->cpu++;
            if (t <= WINDOW)
                j->share++;
        }
        if (j->due == t) {
            j->due = -1;
            record(j->released ? 'W' : 'A', i);
            j->released = 1;
            wakeup_proc(j->p);
        }
    }
}

void bench_dispatch(struct proc_struct *prev, struct proc_struct *next)
{
    if (!active || prev == next)
        return;
    int i = index_of(prev);
    if (i >= 0) {
        if (prev->state == PROC_ZOMBIE) {
            record('F', i);
            if (++done == count)
                wakeup_proc(owner);
        } else if (prev->state == PROC_RUNNABLE) {
            record('P', i);
        }
    }
    record('R', index_of(next)); // -1 denotes idle; count only real switches
    if (done == count)
        active = 0;
}
#endif
