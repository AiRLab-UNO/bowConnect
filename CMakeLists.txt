cmake_minimum_required(VERSION 3.16)
project(bow_connect_parallel)
if(CMAKE_COMPILER_IS_GNUCXX OR CMAKE_CXX_COMPILER_ID MATCHES "Clang")
    add_compile_options(-Wall -Wextra -Wpedantic -O3 -g)
endif()

find_package(Eigen3 REQUIRED)
find_package(YAML-CPP REQUIRED)

set(CMAKE_CXX_STANDARD 20)
include_directories(
        include
        include/limbo
        include/planner
        include/common
        include/motion
        ${EIGEN3_INCLUDE_DIRS}
)

set(COLLISION_SRC_FILES
        include/common/CollisionChecker.hh
        src/collision/OccupancyMap.cpp
        src/collision/lodepng.cpp)

set(SRC_FILES
        src/planner/BOWConnect.cpp
        src/planner/MotionTree.cpp
        ${COLLISION_SRC_FILES})

# occupancy::OccupancyMap stays a local source build (src/collision/OccupancyMap.cpp).
set(COLLISION_LIB_DIR "${CMAKE_SOURCE_DIR}/lib/collision/lib")
find_library(COLLISION_OCTREE_LIB NAMES OctreeCollisionChecker PATHS ${COLLISION_LIB_DIR} NO_DEFAULT_PATH)
find_library(COLLISION_QUADTREE_LIB NAMES QuadtreeCollisionChecker PATHS ${COLLISION_LIB_DIR} NO_DEFAULT_PATH)
find_library(COLLISION_VAMP_LIB NAMES VampCollisionChecker PATHS ${COLLISION_LIB_DIR} NO_DEFAULT_PATH)

set(COLLISION_PREBUILT_LIBS
        ${COLLISION_OCTREE_LIB}
        ${COLLISION_QUADTREE_LIB}
        ${COLLISION_VAMP_LIB})

# The prebuilt collision libraries were linked against libyaml-cpp.so.0.7; shim it
# in the build tree if this system only has a newer version.
set(COLLISION_COMPAT_DIR "${CMAKE_BINARY_DIR}/collision_compat_libs")
if(NOT EXISTS "/usr/lib/x86_64-linux-gnu/libyaml-cpp.so.0.7" AND NOT EXISTS "/lib/x86_64-linux-gnu/libyaml-cpp.so.0.7")
    find_library(_yaml_cpp_actual_lib NAMES yaml-cpp)
    if(_yaml_cpp_actual_lib)
        file(MAKE_DIRECTORY "${COLLISION_COMPAT_DIR}")
        file(CREATE_LINK "${_yaml_cpp_actual_lib}" "${COLLISION_COMPAT_DIR}/libyaml-cpp.so.0.7" SYMBOLIC)
        message(STATUS "Generated yaml-cpp 0.7 compat symlink -> ${_yaml_cpp_actual_lib}")
    endif()
endif()

add_executable(bow_connect_parallel main.cpp ${SRC_FILES})

target_link_libraries(bow_connect_parallel
    yaml-cpp::yaml-cpp
    Eigen3::Eigen
    -lnlopt_cxx
    ${COLLISION_PREBUILT_LIBS}
)
set_target_properties(bow_connect_parallel PROPERTIES
        BUILD_RPATH "${COLLISION_LIB_DIR};${COLLISION_COMPAT_DIR}"
        LINK_FLAGS "-Wl,--disable-new-dtags")

add_executable(bow_uav main_uav.cpp ${COLLISION_SRC_FILES})

target_link_libraries(bow_uav
    yaml-cpp::yaml-cpp
    Eigen3::Eigen
    -lnlopt_cxx
    ${COLLISION_PREBUILT_LIBS}
)
set_target_properties(bow_uav PROPERTIES
        BUILD_RPATH "${COLLISION_LIB_DIR};${COLLISION_COMPAT_DIR}"
        LINK_FLAGS "-Wl,--disable-new-dtags")
