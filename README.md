# Linux CUDA 离线开发环境

使用 CUDA Toolkit 12.8 和 CPython 3.11，在 Ubuntu x86_64 上离线创建开发环境。

## 依赖清单

[dependencies.tsv](dependencies.tsv) 逐文件记录名称、版本、文件名、SHA-256 和官方下载地址。共 **29 个文件，187,593,420 字节（约 179 MiB）**。下载地址来自 PyPI 的文件服务、Ubuntu 软件源、GitHub 上的项目源代码与 NVIDIA 官方下载站。

| 类别 | 需要下载的内容 |
| --- | --- |
| 原生开发库（4 个文件） | Eigen 3.4.0（Ubuntu 修订版 3.4.0-4build0.1）、TinyXML2 11.0.0、Qhull 提交 `d1c2fc0caa5f644f3a0f220290d4a868c68ed4f6`、NVIDIA MathDx 25.12.1（CUDA 12 版） |
| Python 构建工具 | CMake 3.28.3、Ninja 1.13.0、scikit-build-core 1.1.2、pybind11 3.0.2 |
| Python 运行库 | NumPy、SciPy、trimesh、USD、pycollada、Pillow、ONNX、Matplotlib、NVIDIA NVML Python 绑定及其依赖。构建和运行合计 25 个 wheel，完整版本在清单中 |

[NVIDIA MathDx 下载与许可](https://developer.nvidia.com/cusolverdx-downloads)

## 系统要求

- Ubuntu x86_64（验证环境为 24.04），可用的 NVIDIA 驱动及 CUDA Toolkit 12.8，含 `nvcc`。
- GCC/G++（验证环境为 GCC 13）、Bash、GNU tar 和 `dpkg-deb`。
- CPython 3.11，含 `venv`、`ensurepip`、`Python.h`。安装过程使用普通用户权限。

## 1. 在联网电脑下载

使用 Python 3.11 或更新版本。将本仓库克隆或下载并解压，在能看到 `dependencies.tsv` 的目录打开终端。

```bash
python3 download.py downloads
```

Windows 可用 `py -3.11 download.py downloads`。显示 `Verified 29 files.` 表示全部文件通过校验。下载中断后可重跑同一命令，脚本会复用已通过校验的文件。

## 2. 复制文件

将以下文件和整个 `downloads/` 目录复制到目标机器上，保留目录结构。

```text
linux-cuda-build-env/
├── README.md
├── dependencies.tsv
├── download.py
├── install.sh
└── downloads/              # 29 个已校验的文件
```

## 3. 离线安装

在 `linux-cuda-build-env/` 目录执行以下命令。

```bash
nvidia-smi
/usr/local/cuda-12.8/bin/nvcc --version
gcc --version
g++ --version
python3.11 -c 'import sys, sysconfig, venv, ensurepip; from pathlib import Path; print(sys.version); print("Python.h", (Path(sysconfig.get_path("include")) / "Python.h").is_file())'
python3.11 download.py --check-only downloads
bash install.sh downloads "$HOME/build-env"
```

安装目标应为新目录。如果 3.11 解释器名为 `python`，把上面的 `python3.11` 改成 `python`，并用 `PYTHON311="$(command -v python)" bash install.sh downloads "$HOME/build-env"` 安装。CUDA Toolkit 路径不同时，先设置 `CUDA_HOME`。

脚本校验输入文件，通过 pip 从本地 wheel 安装 Python 依赖。Eigen、MathDx 以及从源码编译的 TinyXML2 和 Qhull 安装在虚拟环境的 `sdk/` 目录中。安装完成后显示 `Python imports OK`。

## 4. 启用并检查

每次打开新的构建终端执行以下命令。

```bash
source "$HOME/build-env/build-env.sh"
python -m pip check
python -c 'import sys; print(sys.executable)'
cmake --version
ninja --version
nvcc --version
```

`build-env.sh` 同时激活虚拟环境并设置 CUDA 和 CMake 的查找路径。安装后的环境依赖本机绝对路径。跨设备转移时拷贝第 2 步的文件，在目标机执行第 3 步。
