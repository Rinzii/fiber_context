# fiber_context

`fiber_context` is a reference implementation of the stackful fibers proposed in [P0876](https://wg21.link/p0876) that is written in C++20.

## Support

| Operating system | Architecture | Compiler and standard library | Runtime support |
| --- | --- | --- | --- |
| macOS | arm64, x86-64 | Apple Clang or LLVM Clang with libc++ | Backend implemented |
| macOS | arm64, x86-64 | GCC with libstdc++ | Backend implemented |
| Linux | arm64, x86-64, i686 | GCC or Clang with libstdc++ | Backend implemented |
| Linux | x86-64 | Clang with libc++ | Backend implemented |
| Windows | arm64, x86-64, x86 | MSVC or clang-cl with the MSVC standard library | Backend implemented |
| Windows | x86-64 | MinGW-w64 (GCC or Clang) | Build rules for header checks and assembly label generation only |

## Callbacks

The entry function and the callback passed to resume_with must return either fiber_context or fiber_context&&. If you return a reference, the handle must still be alive when the library moves from it. The library takes the handle by value before it destroys the stored entry function.

The library forwards the callback passed to resume_with. It calls the stored entry function as an lvalue if possible and otherwise as an rvalue. An invalid return type on the lvalue overload is an error. For a supplied stack, the library first checks whether it can call the stored deleter and pass the span as lvalues. Otherwise it passes both as rvalues.

## Setup

### Unix systems

| Software | Minimum requirement for the fiber runtime |
| --- | --- |
| CMake | 4.0 or newer |
| Build tool | Ninja for the supplied presets. Use 1.11 or newer with [C++ module scanning][module-scanning]. |
| macOS toolchain | The macOS SDK with Apple Clang, LLVM Clang or GCC. For GCC, pass -DCMAKE_CXX_EXTENSIONS=OFF to use C++20 mode. |
| Linux toolchain | GCC or Clang in C++20 mode with the system development headers. On x86, use -fcf-protection=none if the compiler enables CET by default. |
| Assembler | An assembler that accepts the target's preprocessed .S files. Clang's integrated assembler works. |
| Symbol reader | A target-compatible nm or objdump. On Linux, readelf also works for ELF objects. |

Run these commands from the project root to build the runtime with canary checks.

```sh
cmake --preset checked
cmake --build --preset checked
```

CMake selects a symbol reader automatically. To choose one, pass its name or full path at configure time.

```sh
cmake --preset checked -DFIBER_CONTEXT_SYMBOL_READER=llvm-objdump
```

### Windows

Use a Visual Studio developer command prompt for the target architecture. The runtime requires CMake 4.0 or newer, Ninja for the supplied presets and clang-cl to assemble the .S files even if you use MSVC for C++.

## License

fiber_context is licensed under the [Apache License 2.0 with the LLVM exception](LICENSE).

[module-scanning]: https://cmake.org/cmake/help/v4.0/manual/cmake-cxxmodules.7.html#limitations
