# BOWConnect (IROS 2026) -- parallel Bayesian Optimization over Windows kinodynamic planner.
# Headless replication image.
#
# Build:
#   docker build --progress=plain -t osrr/airlab-uno__bowconnect:demo .
# Run the default demo (bow_connect_parallel on the 7 bundled UGV maps and bow_uav on the 5 bundled
# UAV scenarios, RUNS=3 each, solver_time capped at SOLVER_TIME=10 s, NUM_THREADS=8 workers;
# prints a success / planning-time / path-cost table and renders PNGs with traj_viewer.py):
#   docker run --rm --name osrr_bowconnect --user $(id -u):$(id -g) -v $PWD/out:/out osrr/airlab-uno__bowconnect:demo
# Knobs (env vars): UGV_ENVS="sr_bugtrap_01 ..." UAV_ENVS="quad1 ..." RUNS=3 SOLVER_TIME=10 NUM_THREADS=8 RENDER=1
# Ends with "[demo] RESULT: PASS|FAIL". Shell: docker run --rm -it ... bash
#
# Notes: ubuntu:22.04 is chosen because the prebuilt collision libraries in lib/collision/lib
# link against libyaml-cpp.so.0.7 and GLIBCXX_3.4.29, which is exactly what 22.04 ships
# (no compat symlink needed). limbo is vendored in include/limbo; Boost headers are needed by it.
# Its yaml-cpp 0.7 CMake config has no yaml-cpp::yaml-cpp target: docker/yaml_cpp_alias.cmake adds the alias.
FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential cmake git ca-certificates \
        libeigen3-dev libyaml-cpp-dev libnlopt-dev libnlopt-cxx-dev libboost-dev \
        python3 python3-numpy python3-matplotlib python3-yaml \
    && rm -rf /var/lib/apt/lists/*

COPY . /ws
WORKDIR /ws
RUN cmake -S . -B build -DCMAKE_BUILD_TYPE=Release -DCMAKE_PROJECT_INCLUDE=/ws/docker/yaml_cpp_alias.cmake \
    && cmake --build build -j"$(nproc)"

ENV MPLBACKEND=Agg
CMD ["bash", "/ws/docker/run_demo.sh"]
