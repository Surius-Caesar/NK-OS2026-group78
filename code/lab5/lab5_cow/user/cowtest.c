#include <ulib.h>
#include <stdio.h>
#include <error.h>

// YOUR CODE:2413993: each object occupies its own page.
static volatile int data[1024] __attribute__((aligned(4096))) = {7};
static int result[1024] __attribute__((aligned(4096)));
static const char readonly[] = "readonly";
int main(void)
{
    int pid = fork(), status;
    assert(pid >= 0);
    if (pid == 0)
    {
        assert(data[0] == 7);
        data[0] = 11;
        int child = fork();
        assert(child >= 0);
        if (child == 0)
        {
            data[0] = 22;
            exit(data[0]);
        }
        assert(waitpid(child, &status) == 0 && status == 22);
        assert(data[0] == 11);
        exit(33);
    }
    assert(waitpid(pid, &status) == 0 && status == 33);
    assert(data[0] == 7);
    data[0] = 44;
    cprintf("cowtest isolation/nested-fork PASS\n");

    result[0] = 99;
    pid = fork();
    assert(pid >= 0);
    if (pid == 0)
    {
        // The parent is blocked while the child checks its shared buffer.
        for (int i = 0; i < 5; i++) yield();
        assert(result[0] == 99);
        exit(55);
    }
    assert(waitpid(pid, result) == 0 && result[0] == 55);
    cprintf("cowtest kernel-write PASS\n");

    pid = fork();
    assert(pid >= 0);
    if (pid == 0)
    {
        *(volatile char *)readonly = 'X';
        exit(123);
    }
    assert(waitpid(pid, &status) == 0 && status == -E_KILLED);
    assert(readonly[0] == 'r');
    cprintf("cowtest readonly PASS\n");
    cprintf("cowtest PASS\n");
    return 0;
}
