// A second translation unit that includes the header. The test program links it with
// test_cesko_cestovni_pas.cpp, which proves that every function in the header is inline: a function that
// is not would be defined twice and fail to link.

#include <publicprojects/cesko_cestovni_pas.hpp>

#include <string_view>

bool second_unit_is_valid(std::string_view value);

bool second_unit_is_valid(std::string_view value) {
    return publicprojects::cesko_cestovni_pas::is_valid(value);
}
