# Sample project proving the chain: native tests, then cross builds run under QEMU.
cmake_minimum_required(VERSION 3.20)
project(hello_cross LANGUAGES CXX)
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

add_executable(hello src/main.cpp)
enable_testing()
# The program checks itself; under cross compilation CTest runs it with QEMU.
add_test(NAME self_check COMMAND hello --self-check)

# Unit tests need Catch2 for the target, so they are built natively only.
if(NOT CMAKE_CROSSCOMPILING)
  find_package(Catch2 3 REQUIRED)
  add_executable(unit_tests src/tests.cpp)
  target_link_libraries(unit_tests PRIVATE Catch2::Catch2WithMain)
  add_test(NAME unit_tests COMMAND unit_tests)
endif()
