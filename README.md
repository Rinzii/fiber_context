# fiber_context

C++20 reference implementation of [P0876 stackful fibers](https://wg21.link/p0876). See the [ping-pong example](examples/ping_pong.cpp).

## Support

| Platform | Architectures | Toolchain |
| --- | --- | --- |
| macOS | arm64, x86-64 | Apple Clang or LLVM Clang with libc++, GCC with libstdc++ |
| Linux | arm64, x86-64, i686 | GCC or Clang with libstdc++ |
| Linux | x86-64 | Clang with libc++ |
| Windows | arm64, x86-64, x86 | MSVC or clang-cl |

## Build and test

Use CMake 4.0+ and Ninja. On Windows, run from a Visual Studio developer prompt with clang-cl available for assembly.

```sh
cmake --preset checked
cmake --build --preset checked
ctest --preset checked
```

For GCC on macOS, add -DCMAKE_CXX_EXTENSIONS=OFF at configure time. On x86 Linux with CET enabled by default, set CXXFLAGS=-fcf-protection=none.

[Apache License 2.0 with the LLVM exception](LICENSE)
