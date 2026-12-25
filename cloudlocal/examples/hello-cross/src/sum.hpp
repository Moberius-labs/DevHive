// The function shared by the program and its tests.
#pragma once
#include <numeric>
#include <vector>

// Returns the sum of the values, 0 for an empty list.
inline long sum(const std::vector<long>& values) {
    return std::accumulate(values.begin(), values.end(), 0L);
}
