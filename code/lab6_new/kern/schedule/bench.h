#ifndef LAB6_BENCH_H
#define LAB6_BENCH_H
#include <defs.h>
struct proc_struct;
int bench_call(uint64_t args[]);
void bench_tick(struct proc_struct *p);
void bench_dispatch(struct proc_struct *prev, struct proc_struct *next);
#endif
