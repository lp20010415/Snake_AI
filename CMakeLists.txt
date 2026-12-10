
cmake_minimum_required(VERSION 3.24)
project(Snake LANGUAGES C CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

include(FetchContent)

# 不编译 raylib 自带的示例
set(BUILD_EXAMPLES OFF CACHE BOOL "" FORCE)

if(EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/raylib-src/CMakeLists.txt")
    add_subdirectory(raylib-src)
else()
    message(STATUS "Downloading raylib source. For offline builds, extract it into raylib-src.")
    set(FETCHCONTENT_QUIET OFF)
    FetchContent_Declare(
        raylib
        URL https://github.com/raysan5/raylib/archive/refs/tags/6.2.tar.gz
        DOWNLOAD_EXTRACT_TIMESTAMP OFF
        TIMEOUT 60
        INACTIVITY_TIMEOUT 15
    )
    FetchContent_MakeAvailable(raylib)
endif()

add_executable(Snake main.cpp
        main.h)

# 让我们的程序使用 raylib
target_link_libraries(Snake PRIVATE raylib)
