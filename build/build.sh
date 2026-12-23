#!/usr/bin/env bash
set -euo pipefail

usage() {
    echo "Usage: $0 <project-name> [configuration]"
    echo "       $0 clean <project-name>"
    echo "       $0 cleanall"
    echo "       $0 --help | -h"
    echo
    echo "Available projects: sample_hello"
    echo "Configuration defaults to Release."
    echo "Example: $0 sample_hello Debug"
    echo "Build directory: build/<project-name>"
    echo "Final executable: output/<project-name>"
    echo "Build log: build/<project-name>/build.log"
}

if [[ $# -eq 0 || ( $# -eq 1 && ( "$1" == "--help" || "$1" == "-h" ) ) ]]; then
    usage
    exit 0
fi

if [[ $# -gt 2 ]]; then
    usage >&2
    exit 2
fi

script_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
repo_root=$(cd "$script_dir/.." && pwd)
build_root="$script_dir"
output_root="$repo_root/output"

resolve_project() {
    case "$1" in
        sample_hello)
            project_dir="$repo_root/samples/sample_hello"
            target=sample_hello
            ;;
        *)
            echo "Error: unknown project '$1'." >&2
            usage >&2
            exit 2
            ;;
    esac
}

clear_build_dir() {
    local build_dir=$1
    mkdir -p "$build_dir"
    find "$build_dir" -mindepth 1 -maxdepth 1 -exec rm -rf -- {} +
}

case "$1" in
    -h|--help)
        usage
        exit 0
        ;;
    clean)
        if [[ $# -ne 2 ]]; then
            usage >&2
            exit 2
        fi
        resolve_project "$2"
        rm -rf -- "$output_root/$2"
        clear_build_dir "$build_root/$2"
        echo "Cleaned project '$2'."
        exit 0
        ;;
    cleanall)
        if [[ $# -ne 1 ]]; then
            usage >&2
            exit 2
        fi
        rm -rf -- "$output_root"
        mkdir -p "$output_root"
        touch "$output_root/.gitkeep"
        resolve_project sample_hello
        clear_build_dir "$build_root/sample_hello"
        echo "Cleaned all build outputs."
        exit 0
        ;;
    *)
        resolve_project "$1"
        ;;
esac

if [[ ! -f "$project_dir/CMakeLists.txt" ]]; then
    echo "Error: no CMakeLists.txt found for project '$1': $project_dir" >&2
    exit 1
fi

if [[ "$(uname -s)" != "Darwin" ]]; then
    echo "Error: project builds currently support macOS only." >&2
    exit 1
fi

configuration=${2:-Release}
build_dir="$build_root/$1"
output_dir="$output_root/$1"
mkdir -p "$build_dir"
rm -rf -- "$output_dir"
mkdir -p "$output_dir"
build_log="$build_dir/build.log"

echo "Configuring $1 ($configuration)..."
if ! cmake -S "$project_dir" -B "$build_dir" \
    -DCMAKE_BUILD_TYPE="$configuration" \
    "-DCMAKE_TOOLCHAIN_FILE=$repo_root/tools/toolchains/macos.cmake" \
    "-DCMAKE_RUNTIME_OUTPUT_DIRECTORY=$output_dir" >"$build_log" 2>&1; then
    echo "Configuration failed. See log: $build_log" >&2
    exit 1
fi

echo "Building $target..."
if ! cmake --build "$build_dir" --config "$configuration" --target "$target" >>"$build_log" 2>&1; then
    echo "Build failed. See log: $build_log" >&2
    exit 1
fi

executable=""
for candidate in \
    "$output_dir/$target" \
    "$output_dir/$configuration/$target"
do
    if [[ -x "$candidate" && ! -d "$candidate" ]]; then
        executable=$candidate
        break
    fi
done

if [[ -z "$executable" ]]; then
    echo "Build failed: target '$target' was not found in '$output_dir'. See log: $build_log" >&2
    exit 1
fi

echo "Build succeeded."
