#!/bin/bash

# Line 3 fix: Create directory if it doesn't exist, then enter it
cd build || { echo "[-] Failed to enter build directory"; exit 1; }


execute_benchmark() {
    local test_file="$1"
    local binary="$2"
    echo "$binary planner $test_file"
    ./"$binary" "$test_file" 1
}



viz_results() {
    if [ ! -f traj_viewer.py ]; then
        ln -s ../traj_viewer.py .
    fi
    python3 traj_viewer.py "$1" --result "$2"
}

# Note: Since we are now inside 'build', we might need to adjust
# the path to the test file if it was relative to the root.
test_file="../$1"
echo "[+] executing = $test_file"

# UAV envs declare state_dim: 8; UGV envs declare state_dim: 5.
state_dim=$(grep -E '^state_dim:' "$test_file" | awk '{print $2}')

if [ "$state_dim" = "8" ]; then
    binary="bow_uav"
    result_file="bow_uav_trajectory.csv"
else
    binary="bow_connect_parallel"
    result_file="trajectory.csv"
fi

execute_benchmark "$test_file" "$binary"
echo "[+] visualizing results"
viz_results "$test_file" "$result_file"
