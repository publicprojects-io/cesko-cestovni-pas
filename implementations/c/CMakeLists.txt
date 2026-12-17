# An alternative to the Makefile:
#   cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
cmake_minimum_required(VERSION 3.16)
project(cesko_cestovni_pas LANGUAGES C)

set(CMAKE_C_STANDARD 11)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)

add_library(cesko_cestovni_pas STATIC src/cesko_cestovni_pas.c)
target_include_directories(cesko_cestovni_pas PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
if(NOT MSVC)
  target_compile_options(cesko_cestovni_pas PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
endif()

include(CTest)
if(BUILD_TESTING)
  add_executable(test_cesko_cestovni_pas tests/test_cesko_cestovni_pas.c)
  target_link_libraries(test_cesko_cestovni_pas PRIVATE cesko_cestovni_pas)
  if(NOT MSVC)
    target_compile_options(test_cesko_cestovni_pas PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion)
  endif()
  add_test(NAME test_cesko_cestovni_pas COMMAND test_cesko_cestovni_pas)
endif()
