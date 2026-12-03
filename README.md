# Linux CUDA 可迁移开发环境

在联网的 Ubuntu 24.04 x86_64 机器上激活已有的干净 CPython 3.11.14 虚拟环境，运行一次安装脚本。准备好的 `beihang/` 可以复制到相同平台的离线机器，在新路径激活并编译。

## 1. 在联网机准备现有环境

使用 Bash。假设已有的虚拟环境位于 `$HOME/beihang`。先进入本仓库目录，再执行：

```bash
source "$HOME/beihang/bin/activate"
python --version
bash install.sh --active
```

如果虚拟环境尚未创建，可先运行 `python3.11 -m venv "$HOME/beihang"`。安装脚本将 31 个公开文件下载到仓库的 `downloads/`，逐一校验 SHA-256，在当前环境安装 Python 包，并在 `$VIRTUAL_ENV/sdk/` 中部署 Eigen、TinyXML2、Qhull 和 MathDx。为支持路径变化，脚本将同版本 CPython 解释器、标准库和开发头文件放入该环境，并更新 Bash 激活入口和命令行工具。重复运行会复用已校验的下载。

## 2. 复制整个环境

在 Linux 文件系统之间可以直接复制整个 `beihang/` 目录，保留隐藏文件、符号链接和执行权限。经过 U 盘或远控传输时可在联网机将该目录归档：

```bash
tar -czf beihang.tar.gz -C "$(dirname "$VIRTUAL_ENV")" "$(basename "$VIRTUAL_ENV")"
```

将生成的 `beihang.tar.gz` 拷到离线机。在目标目录打开终端并解压：

```bash
tar -xzf beihang.tar.gz
```

## 3. 在离线机激活

在能看到 `beihang/` 的目录打开 Bash：

```bash
source ./beihang/build-env.sh
python -c 'import sys; print(sys.executable, sys.base_prefix, sep="\n")'
python -m pip check
cmake --version
nvcc --version
```

两条 Python 路径都应位于刚复制的目录内。此后可从同一终端进入项目源码目录编译。离线机可以使用新的用户名或目录路径，无需再次运行安装脚本。

## 系统工具

两端使用兼容的 Ubuntu 24.04 LTS x86_64、CUDA Toolkit 12.8 和 GCC/G++（验证版本为 GCC 13）。联网机还需 Bash、GNU tar、`dpkg-deb` 和初始 Python 3.11.14 环境。离线机执行 GPU 程序时使用本机的 NVIDIA 驱动（验证版本 595.84）。随环境提供的解释器支持离线机直接使用 Python。

默认的系统 CUDA 路径为 `/usr/local/cuda-12.8`。若离线机的系统 Toolkit 在其他位置，激活前设置 `CUDA_HOME`。若完整 Toolkit 原本就安装在虚拟环境内部，激活脚本按复制后的相对位置定位它。

## 公开依赖

[dependencies.tsv](dependencies.tsv) 列出每个文件的版本、原始下载地址及 SHA-256。包括 26 个 Python wheel、CPython 3.11.14 可迁移运行时、Eigen 3.4.0、TinyXML2 11.0.0、Qhull 固定版本和 NVIDIA MathDx 25.12.1 CUDA 12。Python 构建工具包括 pybind11 3.0.2、CMake 3.28.3、Ninja 1.13.0、scikit-build-core 1.1.2。

[CPython 运行时发布页](https://github.com/astral-sh/python-build-standalone/releases/tag/20251209) · [NVIDIA MathDx 下载与许可](https://developer.nvidia.com/cusolverdx-downloads)

## 仅下载依赖

任何装有 Python 3.11 或更新版本的联网机器都可以下载依赖原件。Windows 将 `python3` 换为 `py -3.11`：

```bash
python3 download.py downloads --pack linux-cuda-build-env-offline.tar
```

此 tar 包含依赖原件和安装脚本。若选择在目标 Ubuntu 上创建环境，解压该包，进入 `linux-cuda-build-env/`，运行 `bash install.sh downloads`。已在联网机完成第 1 步时，直接传输第 2 步的环境即可。
