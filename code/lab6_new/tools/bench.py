"""Run from lab6_new. Each trial starts a fresh QEMU instance."""
import argparse
import subprocess as sp
import time
from pathlib import Path

POLICIES = ['rr', 'stride', 'fifo', 'sjf', 'srtf', 'hrrn']


def boot(log):
    cmd = ['qemu-system-riscv64', '-machine', 'virt', '-nographic', '-bios', 'default',
           '-device', 'loader,file=bin/ucore.img,addr=0x80200000',
           '-icount', 'shift=5,sleep=off', '-monitor', 'none', '-serial', 'file:' + str(log)]
    log.write_bytes(b'')
    with sp.Popen(cmd, stderr=sp.DEVNULL) as vm:
        try:
            deadline = time.monotonic() + 20
            while time.monotonic() < deadline:
                data = log.read_bytes()
                if b'init check memory pass.' in data:
                    return 'ok'
                if vm.poll() is not None or b'panic' in data:
                    return 'aborted'
                time.sleep(.05)
            return 'timeout'
        finally:
            vm.terminate()
            try:
                vm.wait(2)
            except sp.TimeoutExpired:
                vm.kill()


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--policy', choices=POLICIES + ['all'], default='all')
    parser.add_argument('--scene', type=int, choices=range(7), default=0)
    parser.add_argument('--long-burst', type=int, choices=[12, 16], default=16)
    parser.add_argument('--repeat', type=int, default=3)
    parser.add_argument('--out', type=Path, default=Path('results/batch'))
    args = parser.parse_args()
    if args.repeat < 1:
        parser.error('repeat must be positive')
    out = args.out
    out.mkdir(exist_ok=True, parents=True)
    (out/'config.txt').write_text(str(args)+'\n')
    policies = POLICIES if args.policy == 'all' else [args.policy]
    with (out/'status.csv').open('w') as status:
        print('policy,trial,scene,status', file=status)
        for policy in policies:
            with (out/f'{policy}-build.log').open('w') as build:
                result = sp.run(['make', 'SCHED='+policy, f'SCENE={args.scene}',
                                 f'LONG_BURST={args.long_burst}', 'build-schedbench'], stdout=build, stderr=sp.STDOUT)
            for trial in range(1, args.repeat + 1):
                log = out/f'{policy}-{trial}.log'
                state = 'build-error' if result.returncode else boot(log)
                if state == 'ok':
                    expected = 'RR' if policy == 'rr' else policy
                    data = log.read_text(errors='replace')
                    if f'sched class: {expected}_scheduler' not in data or 'BENCH DONE' not in data:
                        state = 'invalid'
                print(policy, trial, state, flush=True)
                print(policy, trial, args.scene, state, sep=',', file=status, flush=True)
    sp.run(['python3', 'tools/bench_stats.py', str(out)], check=True)


if __name__ == '__main__':
    main()
