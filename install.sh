#!/usr/bin/env bash
set -euo pipefail

if (( $# < 1 || $# > 2 )); then
    echo "Usage: bash install.sh DOWNLOAD_DIR [NEW_VENV_DIR]" >&2
    exit 2
fi
root=$(cd -- "$(dirname -- "$0")" && pwd -P)
files=$(realpath -e -- "$1")
env_dir=$(realpath -m -- "${2:-$HOME/beihang}")
cuda=$(realpath -e -- "${CUDA_HOME:-/usr/local/cuda-12.8}")
python=${PYTHON311:-python3.11}
if [[ -z ${PYTHON311:-} ]] && ! command -v python3.11 >/dev/null; then
    python=python
fi
unset PYTHONHOME PYTHONPATH CMAKE_TOOLCHAIN_FILE CMAKE_PREFIX_PATH
"$python" -c 'import sys, sysconfig, platform, ensurepip, venv; from pathlib import Path; assert sys.implementation.name == "cpython" and sys.version_info[:2] == (3, 11), "CPython 3.11 required"; assert sys.platform == "linux" and platform.machine() == "x86_64", "Linux x86_64 required"; assert (Path(sysconfig.get_path("include")) / "Python.h").is_file(), "Python.h missing"; print(sys.version, sys.executable)'
for tool in gcc g++ dpkg-deb; do
    command -v "$tool" >/dev/null || { echo "Missing system tool: $tool" >&2; exit 1; }
done
"$cuda/bin/nvcc" --version
"$python" "$root/download.py" --check-only "$files"

mkdir -p -- "$(dirname "$env_dir")"
mkdir -- "$env_dir"
"$python" -m venv "$env_dir"
python="$env_dir/bin/python"
export PATH="$env_dir/bin:$cuda/bin:$PATH"
export PIP_CONFIG_FILE=/dev/null PIP_NO_INDEX=1 PIP_DISABLE_PIP_VERSION_CHECK=1 PYTHONNOUSERSITE=1
"$python" -m pip install --no-cache-dir --find-links "$files" \
    cmake==3.28.3 ninja==1.13.0 scikit-build-core==1.1.2 pybind11==3.0.2 \
    numpy==2.4.6 scipy==1.17.1 trimesh==4.12.2 usd-core==26.3 newton-usd-schemas==0.5.0 \
    pycollada==0.9.3 Pillow==12.1.1 onnx==1.23.2 matplotlib==3.11.2 nvidia-ml-py==13.615.71

sdk="$env_dir/sdk"
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
mkdir -p "$sdk"
dpkg-deb -x "$files/libeigen3-dev_3.4.0-4build0.1_all.deb" "$sdk"
tar -xf "$files/nvidia-mathdx-25.12.1-cuda12.tar.gz" -C "$sdk"
tar -xf "$files/tinyxml2-11.0.0.tar.gz" -C "$work"
tar -xf "$files/qhull-d1c2fc0.tar.gz" -C "$work"
export CC=gcc CXX=g++ CMAKE_BUILD_PARALLEL_LEVEL="${CMAKE_BUILD_PARALLEL_LEVEL:-3}"
common=(-G Ninja -DCMAKE_BUILD_TYPE=Release "-DCMAKE_INSTALL_PREFIX=$sdk" -DCMAKE_INSTALL_LIBDIR=lib)
cmake -S "$work/tinyxml2-11.0.0" -B "$work/xml-build" "${common[@]}" -DBUILD_SHARED_LIBS=ON -Dtinyxml2_BUILD_TESTING=OFF
cmake --build "$work/xml-build"
cmake --install "$work/xml-build"
cmake -S "$work/qhull-d1c2fc0caa5f644f3a0f220290d4a868c68ed4f6" -B "$work/hull-build" "${common[@]}" \
    -DBUILD_APPLICATIONS=OFF -DQHULL_ENABLE_TESTING=OFF -DBUILD_SHARED_LIBS=ON -DBUILD_STATIC_LIBS=ON
cmake --build "$work/hull-build"
cmake --install "$work/hull-build"

{
    printf 'source %q\n' "$env_dir/bin/activate"
    printf 'export CUDA_HOME=%q\n' "$cuda"
    printf 'export CMAKE_PREFIX_PATH=%q${CMAKE_PREFIX_PATH:+:$CMAKE_PREFIX_PATH}\n' "$sdk:$sdk/usr:$sdk/nvidia-mathdx-25.12.1-cuda12/nvidia/mathdx/25.12"
    printf '%s\n' 'export PATH="$CUDA_HOME/bin:$PATH"' 'export LD_LIBRARY_PATH="$CUDA_HOME/targets/x86_64-linux/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"'
} > "$env_dir/build-env.sh"
"$python" -m pip check
"$python" -c 'import numpy, scipy, trimesh, pxr.Usd, collada, PIL, onnx, matplotlib, pynvml; print("Python imports OK")'
printf 'Activate for building: source %q\n' "$env_dir/build-env.sh"
