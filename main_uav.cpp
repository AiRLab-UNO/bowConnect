#include <cassert>
#include <iostream>
#include <fstream>
#include "common/ParamManager.h"
#include "common/CollisionChecker.hh"
#include "planner/BOW.h"
#include "motion/Quadrotor.h"

int limbo::Params::num_samples = 15;
int limbo::Params::num_control_dim = 4;

int main(int argc, char **argv) {
    assert(argc > 1 && "<env.yaml> arg is missing!");
    auto pm = std::make_shared<param_manager>(argv[1]);

    auto start = pm->get_param<std::vector<double>>("start");
    auto goal = pm->get_param<std::vector<double>>("goal");
    auto solver_time = pm->get_param<double>("solver_time");

    auto collision_checker_type = pm->get_param<std::string>("collision_checker");
    CCPtr cc;
    if (collision_checker_type == "occupancy") {
        cc = std::make_shared<occupancy::OccupancyMap>(pm);
    } else {
        cc = std::make_shared<octree::OctreeCollisionChecker>(pm);
    }

    uav::State s0(uav::state_dim);
    s0 << start[0], start[1], start[2], start[3], 0.0, 0.0, 0.0, 0.0;
    uav::Point g;
    g << goal[0], goal[1], goal[2];

    auto motion_model = std::make_shared<uav::Quadrotor>(pm);
    bow::BOW<uav::State, uav::Control, uav::Point, uav::Traj> planner(s0, g, cc, pm, motion_model);

    auto [sol, traj] = planner.solve(solver_time, true);

    if (sol) {
        std::cout << "Solution found with trajectory length: " << traj.size() << std::endl;

        s0(0) = g(0);
        s0(1) = g(1);
        s0(2) = g(2);
        traj.push_back(s0);

        std::ofstream outfile("bow_uav_trajectory.csv");
        for (const auto& state : traj) {
            for (int i = 0; i < state.size(); ++i)
                outfile << state(i) << (i == state.size() - 1 ? "" : ",");
            outfile << "\n";
        }
        outfile.close();
    } else {
        std::cout << "No solution found within the time limit." << std::endl;
    }

    return 0;
}
