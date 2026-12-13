#!/usr/bin/env bash
# EB 项目环境一键安装：空白 Ubuntu 22.04 → torch.cuda.is_available() == True
# 用法：cd 到仓库根目录（有 requirements.txt），然后 bash setup.sh
set -e

echo "==> 1/6 apt 基础包"
sudo apt update
sudo apt install -y build-essential git curl wget unzip htop tmux ffmpeg

echo "==> 2/6 Miniconda"
if [ ! -d "$HOME/miniconda3" ]; then
  wget -q https://repo.anaconda.com/miniconda/Miniconda3-latest-Linux-x86_64.sh -O /tmp/miniconda.sh
  bash /tmp/miniconda.sh -b -p "$HOME/miniconda3"
  "$HOME/miniconda3/bin/conda" init bash
fi
eval "$("$HOME/miniconda3/bin/conda" shell.bash hook)"

echo "==> 3/6 conda 只走 conda-forge（避开 anaconda 频道条款）"
cat > "$HOME/.condarc" <<'EOF'
channels:
  - conda-forge
default_channels: []
channel_priority: strict
EOF

echo "==> 4/6 建 eb 环境"
conda env list | awk '{print $1}' | grep -qx eb || conda create -n eb python=3.10 -y
conda activate eb

echo "==> 5/6 装依赖"
[ -f requirements.txt ] || { echo "错误：当前目录没有 requirements.txt"; exit 1; }
pip install -r requirements.txt

echo "==> 6/6 验证"
python -c "import torch; assert torch.cuda.is_available(), 'CUDA 不可用'; print('OK', torch.__version__, torch.cuda.get_device_name(0))"
echo "全部完成。"
