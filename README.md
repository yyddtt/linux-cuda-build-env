# Linux CUDA 离线开发环境

使用 CUDA Toolkit 12.8 和 CPython 3.11.14，在 Ubuntu 24.04 LTS x86_64 上离线创建开发环境。

## 依赖清单

[dependencies.tsv](dependencies.tsv) 逐文件记录名称、版本、文件名、SHA-256 和官方下载地址。共 **30 个文件，187,615,700 字节（约 179 MiB）**。下载地址来自 PyPI 的文件服务、Ubuntu 软件源、GitHub 上的项目源代码与 NVIDIA 官方下载站。

| 类别 | 需要下载的内容 |
| --- | --- |
| 原生开发库（4 个文件） | Eigen 3.4.0（Ubuntu 修订版 3.4.0-4build0.1）、TinyXML2 11.0.0、Qhull 提交 `d1c2fc0caa5f644f3a0f220290d4a868c68ed4f6`、NVIDIA MathDx 25.12.1（CUDA 12 版） |
| Python 构建工具 | CMake 3.28.3、Ninja 1.13.0、scikit-build-core 1.1.2、pybind11 3.0.2 |
| Python 运行库 | NumPy 2.4.6、SciPy 1.17.1、trimesh 4.12.2、usd-core 26.3、newton-usd-schemas 0.5.0，以及 pycollada、Pillow、ONNX、Matplotlib、NVIDIA NVML Python 绑定及其依赖。构建和运行合计 26 个 wheel，完整版本在清单中 |

[NVIDIA MathDx 下载与许可](https://developer.nvidia.com/cusolverdx-downloads)

## 系统要求

- Ubuntu 24.04 LTS x86_64，NVIDIA 驱动 595.84（CUDA Driver 13.2），CUDA Toolkit 12.8，含 `nvcc`。
- GCC/G++（验证环境为 GCC 13）、Bash、GNU tar 和 `dpkg-deb`。
- CPython 3.11.14，含 `venv`、`ensurepip`、`Python.h`。安装过程使用普通用户权限。

## 1. 下载并打包

使用 Python 3.11 或更新版本。将本仓库克隆或下载并解压，在能看到 `dependencies.tsv` 的目录打开终端。

```bash
python3 download.py downloads --pack linux-cuda-build-env-offline.tar
```

Windows 可将 `python3` 换为 `py -3.11`。脚本输出 `Verified 30 files.` 和生成的 tar 文件的 SHA-256。下载中断后可重跑同一条命令，复用已校验的文件。

## 2. 拷贝到目标机器

拷贝 **`linux-cuda-build-env-offline.tar`** 这一个文件。在目标机器上核对 SHA-256 与下载时的输出一致，然后解包。

```bash
sha256sum linux-cuda-build-env-offline.tar
tar -xf linux-cuda-build-env-offline.tar
cd linux-cuda-build-env
```

包内有 `README.md`、`dependencies.tsv`、`download.py`、`install.sh` 和包含 30 个文件的 `downloads/` 目录。

## 3. 离线安装

在 `linux-cuda-build-env/` 目录执行以下命令。

```bash
nvidia-smi
/usr/local/cuda-12.8/bin/nvcc --version
gcc --version
g++ --version
python3.11 -c 'import sys, sysconfig, venv, ensurepip; from pathlib import Path; print(sys.version); print("Python.h", (Path(sysconfig.get_path("include")) / "Python.h").is_file())'
python3.11 download.py --check-only downloads
bash install.sh downloads
```

默认创建虚拟环境 `$HOME/beihang`。若要安装在其他磁盘，可将新的目标路径作为第二个参数，例如 `bash install.sh downloads /data/beihang`。如果 3.11 解释器名为 `python`，把上面的 `python3.11` 改成 `python`，并用 `PYTHON311="$(command -v python)" bash install.sh downloads` 安装。CUDA Toolkit 路径不同时，先设置 `CUDA_HOME`。

脚本校验输入文件，通过 pip 从本地 wheel 安装 Python 依赖。Eigen、MathDx 以及从源码编译的 TinyXML2 和 Qhull 安装在虚拟环境的 `sdk/` 目录中。安装完成后显示 `Python imports OK`。

## 4. 启用并检查

每次打开新的构建终端执行以下命令。

```bash
source "$HOME/beihang/build-env.sh"
python -m pip check
python -c 'import sys; print(sys.executable)'
cmake --version
ninja --version
nvcc --version
```

`build-env.sh` 同时激活虚拟环境并设置 CUDA 和 CMake 的查找路径。安装后的环境依赖本机绝对路径。在另一台机器使用时，拷贝第 2 步的 tar 包并在新机器安装。
