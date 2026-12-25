// Unit tests with Catch2 version 3 (the version of Debian 13).
#include <catch2/catch_test_macros.hpp>

#include "sum.hpp"

TEST_CASE("sum adds the values", "[sum]") {
    REQUIRE(sum({1, 2, 3}) == 6);
    REQUIRE(sum({}) == 0);
}
