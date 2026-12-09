---
venue: IROS
year: 2026
repo: AiRLab-UNO__bowConnect
url: https://github.com/AiRLab-UNO/bowConnect
commit: cfff50c
paper: "BOWConnect: Parallel Bayesian Optimization over Windows with Learned Local Cost Maps for Sample-Efficient Kinodynamic Motion Planning"
languages: C++20 (vendored limbo, prebuilt collision .so), Python (viz)
ros: none
upstream_docker: none
replication_files: Dockerfile, .dockerignore, docker/run_demo.sh, docker/traj_stats.py, docker/summarize.py, docker/yaml_cpp_alias.cmake
base_image: ubuntu:22.04
gpu_required: "no"
data: bundled (test/ugv 7 maps, test/uav quad1-5)
demo: bow_connect_parallel on 7 bundled UGV maps + bow_uav on 5 UAV scenarios, 3 runs each, 10 s limit, 8 threads; success / planning time / path length table; traj_viewer.py PNG per env
run_command: docker build --progress=plain -t osrr/airlab-uno__bowconnect:demo . && docker run --rm --name osrr_bowconnect --user $(id -u):$(id -g) -v $PWD/out:/out osrr/airlab-uno__bowconnect:demo
result: success
result_detail: 34/36 runs solved (UGV 19/21, UAV 15/15); planning 20-60 ms on most scenes, 3.6 s on intel map; sr_wall_02 1/3 at 10 s (5/6 with 20 s, 16 threads); 12 trajectory PNGs rendered; whole demo 53 s
fixes: ubuntu:22.04 chosen to match prebuilt collision libs (libyaml-cpp.so.0.7, GLIBCXX_3.4.29); yaml-cpp 0.7 lacks yaml-cpp::yaml-cpp target -> alias injected via CMAKE_PROJECT_INCLUDE; YAML map paths relative to build/ -> rewritten to absolute in per-run copies
image_size: 1.2 GB
build_minutes: 1
work_minutes: 30
date: "2026-12-05"
---

## Summary
BOWConnect builds on Ubuntu 22.04 with one CMake shim (yaml-cpp target alias) and no upstream edits.
A headless benchmark ran both executables on every bundled scenario. The parallel bidirectional UGV
planner solved 19/21 runs and the single-tree quadrotor BOW planner solved 15/15. Planning times are
tens of milliseconds, except on the large Intel map (about 3.6 s). Every solved run ends inside the goal
radius. The renders show collision-free paths, for example through the bug trap and through the
narrow gap in sr_wall_02.

## Repository
- C++20, CMake. `main.cpp` -> `bow_connect_parallel` (UGV, 5D, `ugv::UnicycleModel`, PNG occupancy map),
  `main_uav.cpp` -> `bow_uav` (8D quadrotor, single-tree `bow::BOW`, octree checker from prebuilt
  `lib/collision/lib/libOctreeCollisionChecker.so`). Planner in `include/planner/` + `src/planner/`.
  limbo is vendored in `include/limbo`.
- Deps: Eigen, yaml-cpp, NLopt C++, Boost headers. No ROS, no GPU, no neural networks. The "learned local
  cost maps" are limbo GP models fitted online inside BO, so there is no training step.
- No unit tests: the "tests" are the scenario YAMLs in `test/ugv` and `test/uav`. `run.sh` runs one
  scenario and opens an interactive matplotlib window.
- No upstream Dockerfile.

## Steps
1. Read README, CMakeLists, mains, and run.sh. The prebuilt .so files need `libyaml-cpp.so.0.7` and
   GLIBCXX_3.4.29 (objdump), so I chose ubuntu:22.04, which ships exactly these. The upstream CMake
   symlink shim is then not needed.
2. First build failed:
   `Target "bow_uav" links to target "yaml-cpp::yaml-cpp" but the target was not found` (yaml-cpp 0.7
   exports `yaml-cpp`, without the namespace). Fix: `docker/yaml_cpp_alias.cmake`, injected with
   `-DCMAKE_PROJECT_INCLUDE`, does find_package and adds the alias. The second build succeeded in about
   30 s (only warnings).
3. Wrote `docker/run_demo.sh`. For each run it copies the YAML, sets `solver_time` to the limit, makes
   `map_image_path` absolute (the upstream paths are `../test/...`, relative to build/), appends
   `num_threads`, and runs the binary in a per-run work dir. `traj_stats.py` computes success (a
   trajectory file was written), the planner-reported time, wall time, xy/xyz path length, duration
   (states*dt) and the final distance to the goal. For the UAV it drops the synthetic goal row that
   main_uav appends. `summarize.py` prints the table and the RESULT line (PASS if each vehicle solved
   something and >= 80% of runs succeeded).
4. First smoke run: the appended `num_threads` line was glued onto the last YAML line, because the
   files have no trailing newline (yaml parse error). Fixed by prepending a newline.
5. Full run: 53 s. sr_wall_02 timed out in 2 of 3 runs. An extra run on sr_wall_02 with 6 runs, a
   20 s limit, and 16 threads solved 5/6, at 0.19-0.91 s when solved.
6. Viewed the renders: sr_bugtrap_01 escapes the trap with one loop, sr_wall_02 threads the gap, and
   the quad3 3D path passes between the boxes.

## Result
Demo log (full run):
```
[demo] ---- benchmark summary (means over successful runs) ----
veh  env              success  plan[ms]  wall[ms]   len[m]  dur[s]  goal_d  g_rad
ugv  sr_bugtrap_01      3/3          36        63    29.10    23.5   0.207    0.3
ugv  sr_clutter_01      3/3          60        81    19.54    16.0   0.243    0.3
ugv  sr_clutter_04      3/3          31        57    22.81    26.5   0.186    0.3
ugv  sr_nonconvex_02    3/3          32        52    21.88    26.7   0.220    0.3
ugv  sr_wall_01         3/3          61        92    20.02    13.5   0.240    0.3
ugv  sr_wall_02         1/3         290       324     7.01     8.9   0.260    0.3
ugv  intel              3/3        3595      3654   107.32   301.0   0.152    0.3
uav  quad1              3/3          26        30     5.38     7.3   0.295  0.345
uav  quad2              3/3          19        23    11.89    16.5   0.330  0.345
uav  quad3              3/3          23        28    10.58    15.1   0.288  0.345
uav  quad4              3/3          26        30    11.31    13.2   0.308  0.345
uav  quad5              3/3          23        27     6.60    12.3   0.287  0.345

[demo] solved 34/36 runs (ugv: 19/21, uav: 15/15)
[demo] RESULT: PASS (34/36 runs returned a trajectory)
```
sr_wall_02 extra run (RUNS=6, SOLVER_TIME=20, NUM_THREADS=16): 5/6 solved, plan times 186/204/237/631/914 ms,
path lengths 6.8-10.9 m. Outputs: `out/metrics.csv`, `out/work/<env>/runN/{env.yaml,log.txt,*.csv}`,
`out/traj_<env>.png` (12 PNGs).

## How to reproduce
```
git clone -b osrr-replication https://github.com/OpenSourceRoboticsRepos/AiRLab-UNO__bowConnect.git
cd AiRLab-UNO__bowConnect
docker build --progress=plain -t osrr/airlab-uno__bowconnect:demo .
docker run --rm --name osrr_bowconnect --user $(id -u):$(id -g) -v $PWD/out:/out osrr/airlab-uno__bowconnect:demo
# knobs: -e UGV_ENVS="sr_wall_02" -e UAV_ENVS="quad1" -e RUNS=10 -e SOLVER_TIME=30 -e NUM_THREADS=16 -e RENDER=0
```

## Limitations / notes
- The paper's 100% success claim was not reproduced on sr_wall_02 under a 10 s / 8-thread budget
  (1/3). With 20 s and 16 threads it reached 5/6. The scenario YAML uses `solver_time: 5`. Runs are
  unseeded, so the counts vary from run to run.
- The baselines the paper compares against (other kinodynamic planners) are not in the repo and were
  not run. 3 runs per scene is a smoke-level benchmark, not the paper's tables.
- The README says `bow_connect_parallel` uses BicycleModel when `wheel_base` is set, but `main.cpp` always
  constructs `ugv::UnicycleModel`; I ran the code as shipped.
- The run was made without the optional trajectory shortening (second CLI arg, which `run.sh` passes),
  so the path lengths are for the raw merged trajectories.
- "plan[ms]" is the planner's own printed time; it is printed even on timeout, so success is judged by
  whether a trajectory file was written (all solved runs end within goal_radius).
- `test/ugv/manipulator_test.yaml` has no matching executable and was skipped. UAV YAMLs have no
  `name`, so their PNG titles are blank.
- The collision checkers for the UAV are closed prebuilt binaries (`lib/collision/lib/*.so`).
