#!/usr/bin/env python3
"""Summarise metrics.csv from run_demo.sh and print the RESULT line."""
import csv, math, statistics as st, sys
rows = list(csv.DictReader(open(sys.argv[1])))
envs = []
for r in rows:
    k = (r['vehicle'], r['env'])
    if k not in envs: envs.append(k)
print("\n[demo] ---- benchmark summary (means over successful runs) ----")
print(f"{'veh':4} {'env':16} {'success':>7} {'plan[ms]':>9} {'wall[ms]':>9} {'len[m]':>8} {'dur[s]':>7} {'goal_d':>7} {'g_rad':>6}")
tot = solved = 0; per_veh = {}
for k in envs:
    rs = [r for r in rows if (r['vehicle'], r['env']) == k]
    ok = [r for r in rs if r['success'] == '1']
    tot += len(rs); solved += len(ok)
    pv = per_veh.setdefault(k[0], [0, 0]); pv[0] += len(ok); pv[1] += len(rs)
    m = lambda f: st.mean(float(r[f]) for r in ok if r[f] not in ('-', 'nan')) if ok and any(r[f] not in ('-', 'nan') for r in ok) else float('nan')
    print(f"{k[0]:4} {k[1]:16} {len(ok):>3}/{len(rs):<3} {m('time_ms'):9.0f} {m('wall_ms'):9.0f} {m('path_len_m'):8.2f} {m('duration_s'):7.1f} {m('goal_dist_m'):7.3f} {rs[0]['goal_radius']:>6}")
print(f"\n[demo] solved {solved}/{tot} runs (" + ", ".join(f"{v}: {a}/{b}" for v, (a, b) in per_veh.items()) + ")")
ok = all(a > 0 for a, b in per_veh.values()) and solved >= 0.8 * tot
print(f"[demo] RESULT: {'PASS' if ok else 'FAIL'} ({solved}/{tot} runs returned a trajectory)")
sys.exit(0 if ok else 1)
