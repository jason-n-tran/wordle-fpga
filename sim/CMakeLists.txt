cmake_minimum_required(VERSION 3.16)
project(wordle_sim LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# --- CPM: fetch SDL3 ---
include(cmake/CPM.cmake)

CPMAddPackage(
    NAME SDL3
    GITHUB_REPOSITORY libsdl-org/SDL
    GIT_TAG release-3.2.8
    OPTIONS
        "SDL_SHARED OFF"
        "SDL_STATIC ON"
        "SDL_TEST_LIBRARY OFF"
        "SDL_DISABLE_INSTALL ON"
)

# --- Verilator ---
find_package(verilator REQUIRED HINTS $ENV{VERILATOR_ROOT})

# --- Create the Verilated simulation library ---
add_executable(wordle_sim main.cpp)

set(VERILOG_TOP "${CMAKE_CURRENT_SOURCE_DIR}/sim_top.v")
set(MODULE_ROOT "${CMAKE_CURRENT_SOURCE_DIR}/../modules")

verilate(wordle_sim
    SOURCES ${VERILOG_TOP}
    INCLUDE_DIRS
        "${CMAKE_CURRENT_SOURCE_DIR}/.."
        "${MODULE_ROOT}"
        "${MODULE_ROOT}/alu"
        "${MODULE_ROOT}/latches"
        "${MODULE_ROOT}/memory"
        "${MODULE_ROOT}/multdiv"
        "${MODULE_ROOT}/processor"
        "${MODULE_ROOT}/display"
        "${MODULE_ROOT}/wordle"
        "${MODULE_ROOT}/util"
    VERILATOR_ARGS
        -O3 --x-assign fast --x-initial fast
        -Wno-WIDTH
        -Wno-WIDTHCONCAT
        -Wno-CASEINCOMPLETE
        -Wno-INITIALDLY
        -Wno-UNOPTFLAT
        -Wno-MULTIDRIVEN
        -Wno-PINMISSING
        -Wno-IMPLICIT
        --x-assign unique
        --x-initial unique
)

target_link_libraries(wordle_sim PRIVATE SDL3::SDL3-static)
