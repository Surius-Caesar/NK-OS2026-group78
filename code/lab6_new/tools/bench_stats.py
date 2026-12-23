"""Validate QEMU traces and reconstruct the per-job ready intervals."""
import csv
import re
import sys
from pathlib import Path
from statistics import mean

out = Path(sys.argv[1])
jobs, runs, failures = [], [], []


def save(name, rows):
    with (out/(name+'.csv')).open('w', newline='') as f:
        if rows:
            writer = csv.DictWriter(f, fieldnames=rows[0])
            writer.writeheader()
            writer.writerows(rows)


def analyze(text, policy, trial, scene):
    n = [0, 3, 2, 3, 3, 2, 11][scene]
    body = re.search(rf'^CASE {scene} {n}\n(.*?)^END {scene}$', text, re.M | re.S)[1]
    rows = [dict(policy=policy, trial=trial, scene=scene, job=i, wait=0,
                 preemptions=0, switches_in=0) for i in range(n)]
    ready, wakes, order = {}, [], []
    running, last, switches = -1, 0, 0
    charged = [0]*n
    for line in body.splitlines():
        pieces = line.split()
        if pieces[0] == 'J':
            i, cpu, window = map(int, pieces[1:])
            assert cpu == charged[i]
            rows[i].update(cpu=cpu, window_cpu=window)
            continue
        tag, t, event, i = pieces
        t, i = int(t), int(i)
        assert tag == 'E' and t >= last and -1 <= i < n
        if running >= 0:
            charged[running] += t-last
        last = t
        row = rows[i]
        if event in 'AWP':
            assert i not in ready
            ready[i] = (t, event)
            if event == 'A':
                order.append(i)
                row.update(arrival=t, arrival_order=len(order))
            if event == 'P':
                assert running == i
                row['preemptions'] += 1
        elif event == 'R':
            assert running != i
            running = i
            switches += 1
            if i >= 0:
                since, kind = ready.pop(i)
                row['wait'] += t-since
                row['switches_in'] += 1
                row.setdefault('first', t)
                if kind == 'W':
                    wakes.append(t-since)
        elif event in 'BF':
            assert running == i
            if event == 'F':
                row['finish'] = t
        else:
            raise ValueError(line)
    assert not ready and sorted(order) == list(range(n)) and running == -1
    assert len(wakes) == (4 if scene == 5 else 0)
    for r in rows:
        r.update(response=r['first']-r['arrival'], turnaround=r['finish']-r['arrival'])
        r['wake_delays'] = '|'.join(map(str, wakes)) if scene == 5 and r['job'] == 0 else ''
        assert r['turnaround'] == r['cpu'] + r['wait'] + (16 if r['wake_delays'] else 0)
    elapsed = max(r['finish'] for r in rows)
    shares = ['']*3
    if scene in (3, 4):
        assert sum(r['window_cpu'] for r in rows) == 30 and min(r['finish'] for r in rows) >= 30
        shares = [100*r['window_cpu']/30 for r in rows]
    summary = dict(policy=policy, trial=trial, scene=scene, elapsed=elapsed,
                   response=mean(r['response'] for r in rows),
                   turnaround=mean(r['turnaround'] for r in rows),
                   wait=mean(r['wait'] for r in rows), jobs_per_s=100*n/elapsed,
                   switches=switches, wake_avg=mean(wakes) if wakes else '',
                   wake_max=max(wakes, default=''), pct0=shares[0], pct1=shares[1],
                   pct2=shares[2], long_wait=rows[1]['wait'] if scene == 6 else '')
    jobs.extend(rows)
    runs.append(summary)


with (out/'status.csv').open() as f:
    for record in csv.DictReader(f):
        policy, trial, scene, status = record.values()
        for s in ([int(scene)] if int(scene) else range(1, 7)):
            try:
                if status != 'ok':
                    raise ValueError(status)
                analyze((out/f'{policy}-{trial}.log').read_text(), policy, trial, s)
            except (ValueError, AssertionError, KeyError, IndexError, TypeError, OSError) as err:
                failures.append(dict(policy=policy, trial=trial, scene=s, error=repr(err)))

groups = []
for s, p in sorted({(r['scene'], r['policy']) for r in runs}):
    batch = [r for r in runs if (r['scene'], r['policy']) == (s, p)]
    group = dict(scene=s, policy=p, valid=len(batch))
    for key in list(batch[0])[3:]:
        vals = [r[key] for r in batch if r[key] != '']
        for func in (mean, min, max):
            group[key+'_'+func.__name__] = round(func(vals), 4) if vals else ''
    groups.append(group)
for name, data in [('jobs', jobs), ('runs', runs), ('summary', groups), ('failed', failures)]:
    save(name, data)
print(len(runs), 'valid,', len(failures), 'failed')
if failures:
    sys.exit(1)
