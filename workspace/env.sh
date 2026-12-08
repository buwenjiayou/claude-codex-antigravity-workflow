#!/usr/bin/env bash
# 功能：云服务器统一环境入口，自动定位仓库根目录并将各类深度学习缓存重定向至大容量数据盘（防止撑爆系统盘）。
# 输入：可选环境变量 PROJECT_DATA_DISK（默认取仓库所在父目录，如 /root/autodl-tmp）。
# 输出：导出 REPO_DIR、PROJECT_DATA_DISK 及 PyTorch / HuggingFace / Pip / Conda 缓存环境变量。

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)" || return 1
export REPO_DIR

# 默认将仓库上一级目录视为大容量数据盘挂载点（例如 AutoDL 的 /root/autodl-tmp），也可手动指定
export PROJECT_DATA_DISK="${PROJECT_DATA_DISK:-${REPO_DIR%/*}}"

# 统一将模型权重与包管理缓存导向数据盘，避免占满云服务器狭小的系统盘 `/`
export TORCH_HOME="$PROJECT_DATA_DISK/.cache/torch"
export HF_HOME="$PROJECT_DATA_DISK/.cache/huggingface"
export PIP_CACHE_DIR="$PROJECT_DATA_DISK/.cache/pip"
export CONDA_PKGS_DIRS="$PROJECT_DATA_DISK/.cache/conda-pkgs"

mkdir -p "$TORCH_HOME" "$HF_HOME" "$PIP_CACHE_DIR" "$CONDA_PKGS_DIRS"
