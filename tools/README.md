# macOS build toolchain

The project currently builds on macOS using the system-provided Apple Clang
compiler and CMake. Compiler binaries are not vendored in this repository.

## Prerequisites

- macOS with Xcode Command Line Tools installed (`xcode-select --install`)
- CMake 3.16 or newer

`build/build.sh` selects `toolchains/macos.cmake`, which explicitly uses
`/usr/bin/clang` and `/usr/bin/clang++`. Builds use the host's default
architecture and SDK.
