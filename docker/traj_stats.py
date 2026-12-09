#!/usr/bin/env python3
"""One CSV row for a BOWConnect run: success, planner time, path length/duration, final distance to goal."""
import math, os, sys
import yaml
veh, env, run, yml, traj, t_ms, wall_ms, rc = sys.argv[1:9]
cfg = yaml.safe_load(open(yml))
goal = cfg['goal']; dt = float(cfg.get('dt', 0.1)); gr = float(cfg.get('goal_radius', 0))
rows = []
if os.path.isfile(traj):
    rows = [[float(v) for v in l.strip().split(',') if v] for l in open(traj) if l.strip()]
if veh == 'uav' and rows:
    rows = rows[:-1]  # main_uav appends a synthetic goal state; measure on the planned states only
nd = 3 if veh == 'uav' else 2
ok = len(rows) > 0
L = sum(math.dist(a[:nd], b[:nd]) for a, b in zip(rows, rows[1:])) if ok else float('nan')
gd = math.dist(rows[-1][:nd], goal[:nd]) if ok else float('nan')
print(f"{veh},{env},{run},{int(ok)},{t_ms},{wall_ms},{len(rows)},{L:.3f},{(len(rows)-1)*dt if ok else float('nan'):.2f},{gd:.3f},{gr},{rc}")
