#!/bin/bash
# Headless BOWConnect benchmark on the bundled scenarios.
set -u
UGV_ENVS=${UGV_ENVS:-"sr_bugtrap_01 sr_clutter_01 sr_clutter_04 sr_nonconvex_02 sr_wall_01 sr_wall_02 intel"}
UAV_ENVS=${UAV_ENVS:-"quad1 quad2 quad3 quad4 quad5"}
RUNS=${RUNS:-3}
SOLVER_TIME=${SOLVER_TIME:-10}
NUM_THREADS=${NUM_THREADS:-8}
RENDER=${RENDER:-1}
OUT=${OUT:-/out}
WS=/ws
mkdir -p "$OUT" 2>/dev/null || OUT=/tmp/out
mkdir -p "$OUT"
CSV="$OUT/metrics.csv"
echo "vehicle,env,run,success,time_ms,wall_ms,n_states,path_len_m,duration_s,goal_dist_m,goal_radius,rc" > "$CSV"

run_one() {  # vehicle env run
  local veh=$1 env=$2 run=$3
  local bin yaml traj
  if [ "$veh" = ugv ]; then bin=bow_connect_parallel; traj=trajectory.csv
  else bin=bow_uav; traj=bow_uav_trajectory.csv; fi
  # map_image_path is "../test/..." (relative to build/): make it absolute in a per-run copy
  local wd="$OUT/work/$env/run$run"; mkdir -p "$wd"
  yaml="$wd/env.yaml"
  sed -e "s/^solver_time:.*/solver_time: $SOLVER_TIME/" -e 's#"\.\./test/#"/ws/test/#' "$WS/test/$veh/$env.yaml" > "$yaml"
  grep -q "^num_threads:" "$yaml" || printf "\nnum_threads: %s\n" "$NUM_THREADS" >> "$yaml"
  rm -f "$wd/$traj"
  local t0; t0=$(date +%s%N)
  ( cd "$wd" && timeout $((SOLVER_TIME*3+30)) "$WS/build/$bin" "$yaml" > "$wd/log.txt" 2>&1 )
  local rc=$?
  local wall=$(( ($(date +%s%N) - t0) / 1000000 ))
  local t; t=$(grep -oE "Solution found in time: [0-9]+" "$wd/log.txt" | tail -1 | awk '{print $NF}')
  python3 /ws/docker/traj_stats.py "$veh" "$env" "$run" "$yaml" "$wd/$traj" "${t:--}" "$wall" "$rc" >> "$CSV"
}

echo "[demo] BOWConnect benchmark: RUNS=$RUNS SOLVER_TIME=${SOLVER_TIME}s NUM_THREADS=$NUM_THREADS"
for e in $UGV_ENVS; do for r in $(seq 1 "$RUNS"); do echo "[demo] ugv $e run $r"; run_one ugv "$e" "$r"; done; done
for e in $UAV_ENVS; do for r in $(seq 1 "$RUNS"); do echo "[demo] uav $e run $r"; run_one uav "$e" "$r"; done; done

if [ "$RENDER" = 1 ]; then
  echo "[demo] ---- rendering first successful run per env with traj_viewer.py (Agg) ----"
  for veh in ugv uav; do
    envs=$UGV_ENVS; traj=trajectory.csv
    [ $veh = uav ] && envs=$UAV_ENVS && traj=bow_uav_trajectory.csv
    for e in $envs; do
      for r in $(seq 1 "$RUNS"); do
        f="$OUT/work/$e/run$r/$traj"
        if [ -f "$f" ]; then
          ( python3 "$WS/traj_viewer.py" "$OUT/work/$e/run$r/env.yaml" --result "$f" --output "$OUT/traj_$e.png" >/dev/null 2>&1 ) \
            && echo "  wrote $OUT/traj_$e.png"
          break
        fi
      done
    done
  done
fi
python3 /ws/docker/summarize.py "$CSV"
