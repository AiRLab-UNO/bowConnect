# Injected via -DCMAKE_PROJECT_INCLUDE: Ubuntu 22.04's yaml-cpp 0.7 exports target "yaml-cpp",
# while upstream CMakeLists links "yaml-cpp::yaml-cpp" (the 0.8 name). Provide the alias.
find_package(YAML-CPP REQUIRED)
if(TARGET yaml-cpp AND NOT TARGET yaml-cpp::yaml-cpp)
    add_library(yaml-cpp::yaml-cpp ALIAS yaml-cpp)
endif()
