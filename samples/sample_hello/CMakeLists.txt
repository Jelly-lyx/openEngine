cmake_minimum_required(VERSION 3.16)

project(sample_hello LANGUAGES C)

add_executable(sample_hello main.c)

include(CTest)
if(BUILD_TESTING)
    add_subdirectory("${CMAKE_CURRENT_SOURCE_DIR}/../../test" "${CMAKE_CURRENT_BINARY_DIR}/test")
endif()
