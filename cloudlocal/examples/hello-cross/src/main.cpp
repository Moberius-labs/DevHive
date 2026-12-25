// Prints the target architecture; "--self-check" verifies the computation.
#include <iostream>
#include <string_view>

#include "sum.hpp"

int main(int argc, char* argv[]) {
#if defined(__aarch64__)
    constexpr auto arch = "aarch64";
#elif defined(__arm__)
    constexpr auto arch = "armhf";
#else
    constexpr auto arch = "native";
#endif
    std::cout << "hello from " << arch << '\n';
    if (argc > 1 && std::string_view{argv[1]} == "--self-check") {
        return sum({1, 2, 3}) == 6 ? 0 : 1;
    }
    return 0;
}
