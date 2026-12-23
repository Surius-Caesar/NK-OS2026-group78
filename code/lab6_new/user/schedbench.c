#include <ulib.h>
#include <syscall.h>
#include <stdio.h>
#include <bench_ops.h>

#ifndef LONG_BURST
#define LONG_BURST 16
#endif

struct task { int burst, delay, weight, rounds; };
static const struct task cases[][12] = {
    {{24,0,1,1}, {4,0,1,1}, {10,0,1,1}},
    {{32,0,1,1}, {4,7,1,1}},
    {{42,0,1,1}, {42,0,1,1}, {42,0,1,1}},
    {{42,0,1,1}, {42,0,2,1}, {42,0,3,1}},
    {{2,0,1,5}, {45,0,1,1}},
    {{4,0,1,1}, {LONG_BURST,0,1,1}, {4,2,1,1}, {4,5,1,1},
     {4,8,1,1}, {4,11,1,1}, {4,14,1,1}, {4,17,1,1},
     {4,20,1,1}, {4,23,1,1}, {4,26,1,1}},
};

// At -icount shift=5, a nominal 10ms tick covers 312500 instructions.
static void work(int units)
{
    unsigned long n = units * 156250UL;
    asm volatile("1: addi %0,%0,-1\n bnez %0,1b" : "+r"(n) :: "memory");
}

static void command(int op, int arg)
{
    assert(sys_bench(op, arg, 0, 0, 0) == 0);
}

int main(void)
{
    int scene = sys_bench(SCENARIO, 0, 0, 0, 0);
    assert(scene >= 0 && scene <= 6);
    for (int s = 1; s <= 6; s++) {
        if (scene && s != scene)
            continue;
        const struct task *tasks = cases[s-1];
        int n = 0;
        while (tasks[n].burst)
            n++;
        command(BEGIN, n);
        for (int i = 0; i < n; i++) {
            int pid = fork();
            assert(pid >= 0);
            if (!pid) {
                struct task t = tasks[i];
                assert(sys_bench(REGISTER, i, t.burst, t.delay, t.weight) == 0);
                for (int j = 0; j < t.rounds; j++) {
                    if (j)
                        command(NAP, 4);
                    work(t.burst);
                }
                exit(0);
            }
        }
        command(PARK, 0);
        cprintf("CASE %d %d\n", s, n);
        command(REPORT, 0);
        for (int i = 0; i < n; i++)
            assert(wait() == 0);
        cprintf("END %d\n", s);
    }
    cprintf("BENCH DONE\n");
    return 0;
}
