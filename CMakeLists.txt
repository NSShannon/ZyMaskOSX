cmake_minimum_required(VERSION "3.15")

project(ZyMaskCore LANGUAGES C CXX)

# generate compile_commands.json
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)


# Zydis
option(ZYDIS_BUILD_TOOLS "" OFF)
option(ZYDIS_BUILD_EXAMPLES "" OFF)

add_subdirectory(deps/zydis)


# ZyMask core library
add_library(zymask_core STATIC
    ZyMask/ZyMask.cpp
    ZyMask/MachO.cpp
    ZyMask/PatternScan.cpp
)

target_include_directories(zymask_core PUBLIC
    ${CMAKE_CURRENT_SOURCE_DIR}/ZyMask
    ${CMAKE_CURRENT_SOURCE_DIR}/deps/zydis/include
)

target_link_libraries(zymask_core PUBLIC Zydis)

target_compile_features(zymask_core PUBLIC cxx_std_23)
