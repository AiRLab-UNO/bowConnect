# 🎯 BOW-Connect Planner

This work presents BOWConnect, a bidirectional parallel kinodynamic motion planner that addresses three fundamental limitations of existing sampling-based methods: sample inefficiency in high-dimensional state spaces, unreliable cost heuristics under dynamic constraints, and poor performance in narrow passage environments. Unlike classical planners that rely on random control sampling and geometric distance heuristics, BOWConnect integrates Bayesian Optimization over Windows (BOW) as a learning-based steering function within a parallel tree-based exploration framework, enabling each worker to learn local cost maps and constraints to guide sampling toward dynamically feasible and collision-free controls. A bidirectional architecture simultaneously grows forward and backward trees from the start and goal regions in parallel threads, with a spatial hashing mechanism enabling fast connection queries and a boundary value problem solver generating kinodynamically consistent bridge trajectories. Extensive evaluations across ten benchmark environments demonstrate that BOWConnect achieves 100\% success while delivering the fastest or near-fastest planning time in complex scenarios, including narrow passages and non-convex spaces where state-of-the-art planners fail or degrade substantially. Real-world deployment on a ground vehicle and a quadrotor confirms real-time planning with no collisions.

[![Website](https://img.shields.io/badge/🌐-Project%20Website-blue)](https://bow-web.github.io)
[![C++](https://img.shields.io/badge/C++-20-blue.svg)](https://isocpp.org/)
[![Python](https://img.shields.io/badge/Python-3.10+-blue.svg)](https://python.org/)

---

## 🛠️ Quick Start

### 1. Install Dependencies

#### C++ (Ubuntu/Debian)

```bash
sudo apt update
sudo apt install build-essential cmake git \
    libeigen3-dev libyaml-cpp-dev libnlopt-dev libnlopt-cxx-dev
```

#### Python (trajectory visualization)

```bash
pip install numpy matplotlib pyyaml
```

### 2. Clone the Repository

```bash
git clone git@github.com:AiRLab-UNO/bowConnect.git
cd bowConnect
```

### 3. Build the Project

```bash
cmake -B build
cmake --build build -j$(nproc)
```

---

## 🚗 🚁 Supported Platforms

BOWConnect ships two vehicle targets, each with its own motion model and executable:

| Target | Vehicle | Motion model | State | Executable |
|---|---|---|---|---|
| UGV | Ground vehicle | `ugv::UnicycleModel` / `ugv::BicycleModel` (car-like kinematics) | `[x, y, yaw, v, δ]` (5D) | `bow_connect_parallel` |
| UAV | Quadrotor | `uav::Quadrotor` (first-order velocity-lag dynamics) | `[x, y, z, yaw, ẋ, ẏ, ż, yaẇ]` (8D) | `bow_uav` |

Model selection is automatic: if the environment YAML defines `wheel_base`, `bow_connect_parallel` uses `BicycleModel` with that wheelbase length; otherwise it falls back to `UnicycleModel`.

### Collision Checkers

The `collision_checker` field in an environment YAML selects one of:

| Name | Type | Backing |
|---|---|---|
| `occupancy` | 2D PNG occupancy grid | Local source (`src/collision/OccupancyMap.cpp`) |
| `octree` | 3D octree over point obstacles | Prebuilt library (`lib/collision/lib/libOctreeCollisionChecker.so`) |
| `quadtree` | 2D spatial index over point obstacles | Prebuilt library (`lib/collision/lib/libQuadtreeCollisionChecker.so`) |
| `vamp` | Vectorized collision checking | Prebuilt library (`lib/collision/lib/libVampCollisionChecker.so`) |

`octree` is the one UAV environments use, since a quadrotor needs full 3D obstacle checking rather than a ground-plane grid.

> **Note:** the prebuilt libraries under `lib/collision/` were built against `libyaml-cpp.so.0.7`. If your system only has a newer yaml-cpp (e.g. 0.8), CMake auto-generates a compatibility symlink in the build directory at configure time — no action needed, and nothing is written into the source tree.

---

## 🏃 Running

### UGV

Pass a test environment (path relative to the repo root) to `run.sh`:

```bash
./run.sh test/ugv/sr_bugtrap_01.yaml
```

The script:

1. Runs the `bow_connect_parallel` planner from `build/` on the given environment
2. Writes the solution trajectory to `build/trajectory.csv`
3. Plots the trajectory over the environment map with `traj_viewer.py`

### UAV

Run the `bow_uav` binary directly from `build/`:

```bash
cd build
./bow_uav ../test/uav/quad1.yaml
```

This writes the solution trajectory (`x, y, z, yaw, ẋ, ẏ, ż, yaẇ` per row) to `build/bow_uav_trajectory.csv`. `run.sh`/`traj_viewer.py` are UGV-only (2D map overlay), so UAV trajectories aren't auto-visualized yet.

---

## 🔍 Environment Files

- UGV environments live in `test/ugv/` (e.g., `sr_bugtrap_01.yaml`, `sr_clutter_01.yaml`, `intel.yaml`) — map image, obstacles, start/goal states, and planner configuration.
- UAV environments live in `test/uav/` (`quad1.yaml` – `quad5.yaml`) — 3D boundary, obstacle centers, and quadrotor dynamics limits.

---

## 📊 Results & Publications

Detailed results and analysis are available on our website:

🌐 [bow-connect.github.io](https://bow-connect.github.io)

---

## 📚 Citation

```bibtex
@inproceedings{raxit2026bowconnect,
  author    = {Raxit, Sourav and Newaz, Abdullah Al Redwan and  Fuentes, Jose and Bobadilla, Leonardo},
  title     = {{BOWConnect}: Parallel Bayesian Optimization over Windows with Learned Local Cost Maps for Sample-Efficient Kinodynamic Motion Planning},
  booktitle = {IEEE/RSJ International Conference on Intelligent Robots and Systems (IROS)},
  year      = {2026},
  pages     = {1--8},
  publisher = {IEEE}
}
```

---

<div align="center">

**🌐 [Website](https://bow-connect.github.io)** • **📧 [Support](mailto:unoairlab@gmail.com)** • **🐛 [Issues](https://github.com/AiRLab-UNO/bowConnect/issues)**

</div>
