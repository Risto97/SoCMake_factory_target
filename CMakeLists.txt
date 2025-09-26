cmake_minimum_required(VERSION 3.25)
project(test)

include(FetchContent)
FetchContent_Declare(SoCMake
    GIT_REPOSITORY "https://github.com/HEP-SoC/SoCMake.git"
    GIT_TAG develop)

FetchContent_MakeAvailable(SoCMake)
socmake_add_languages(JSON)
include("./generator/gen.cmake")

add_ip(mcu)

ip_sources(mcu JSON top.json)

gen(mcu)

iverilog(mcu)
