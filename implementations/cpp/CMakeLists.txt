cmake_minimum_required(VERSION 3.16)

project(cesko_cestovni_pas
  VERSION 0.1.0
  DESCRIPTION "Validate the Czech Passport Number of Czech Republic"
  HOMEPAGE_URL "https://github.com/publicprojects-io/cesko-cestovni-pas/tree/main/implementations/cpp"
  LANGUAGES CXX)

include(GNUInstallDirs)

# The header-only library: link publicprojects::cesko_cestovni_pas to get the include path and C++17.
add_library(cesko_cestovni_pas INTERFACE)
add_library(publicprojects::cesko_cestovni_pas ALIAS cesko_cestovni_pas)
target_include_directories(cesko_cestovni_pas INTERFACE
  $<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/include>
  $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>)
target_compile_features(cesko_cestovni_pas INTERFACE cxx_std_17)

# cmake --install puts the header and a package configuration in place, so that
# find_package(cesko_cestovni_pas CONFIG REQUIRED) provides publicprojects::cesko_cestovni_pas.
install(TARGETS cesko_cestovni_pas EXPORT cesko_cestovni_pas-targets)
install(DIRECTORY include/ DESTINATION ${CMAKE_INSTALL_INCLUDEDIR})
install(EXPORT cesko_cestovni_pas-targets
  FILE cesko_cestovni_pasConfig.cmake
  NAMESPACE publicprojects::
  DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/cesko_cestovni_pas)

# The tests build only when this is the top-level project, not when it is fetched by another.
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
  option(BUILD_TESTING "Build the tests" ON)
  if(BUILD_TESTING)
    enable_testing()
    add_executable(test_cesko_cestovni_pas tests/test_cesko_cestovni_pas.cpp tests/second_unit.cpp)
    target_link_libraries(test_cesko_cestovni_pas PRIVATE publicprojects::cesko_cestovni_pas)
    set_target_properties(test_cesko_cestovni_pas PROPERTIES CXX_EXTENSIONS OFF)
    if(MSVC)
      target_compile_options(test_cesko_cestovni_pas PRIVATE /W4 /WX /utf-8)
    else()
      target_compile_options(test_cesko_cestovni_pas PRIVATE -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow)
    endif()
    add_test(NAME test_cesko_cestovni_pas COMMAND test_cesko_cestovni_pas)
  endif()
endif()
