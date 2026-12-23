# openEngine
engine for everything.

## Build and run a CMake project

Project builds currently target macOS and use the system Apple Clang toolchain;
see [tools/README.md](./tools/README.md) for prerequisites.

From the repository root, pass a registered project name to the helper script:

```sh
./build/build.sh sample_hello
```

Run the script without arguments, or pass `-h` / `--help`, to see usage:

```sh
./build/build.sh --help
```

Project names map to their CMake source directories and executable targets in
`build/build.sh`. To choose another build configuration, pass it as the
second argument:

```sh
./build/build.sh sample_hello Debug
```

Test cases are defined in `test/CMakeLists.txt`. Run them separately after
building:

```sh
cd build/sample_hello
ctest --output-on-failure
```

The script keeps CMake's intermediate files and build log in
`build/<project-name>`, and places the final executable in the separate
`output/<project-name>` directory. It reports build success without running
the executable. The console shows concise configuration/build status, while
full CMake output is saved to `build.log`. If configuration or compilation
fails, the script prints the log path. Use `clean` with a project name to
remove that project's final output and clear the contents of its persistent
`build/<project-name>` directory:

```sh
./build/build.sh clean sample_hello
```

Use `cleanall` to remove all final outputs and clear each project's
`build/<project-name>` directory, while preserving the root `build` directory
and the script:

```sh
./build/build.sh cleanall
```

## Agent and MCP scaffolds

- OpenSpec: `openspec/`, with a sample spec in `openspec/specs/example/`.
- Agent Skills: `.agents/skills/`, including `example-skill`.
- Superpowers: a minimal workflow example is in `superpowers/examples/`; its
  Copilot-compatible skill is in `.agents/skills/superpowers-example/`.
- MCP: the TypeScript stdio server scaffold is in `mcp/`.
