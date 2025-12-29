# =========================================================
# Base image: CUDA 11.8 + cuDNN (devel = nvccあり)
# =========================================================
FROM nvidia/cuda:11.8.0-cudnn8-devel-ubuntu22.04

ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=Asia/Tokyo
ENV TERM=xterm-256color

# =========================================================
# OS packages (build + runtime)
# =========================================================
RUN apt-get update && apt-get install -y --no-install-recommends \
    bash \
    ca-certificates \
    curl \
    wget \
    git \
    build-essential \
    cmake \
    ninja-build \
    pkg-config \
    tzdata \
    ffmpeg \
    libgl1 \
    libglib2.0-0 \
    libsm6 \
    libxext6 \
    libxrender1 \
    software-properties-common \
    && rm -rf /var/lib/apt/lists/*

# =========================================================
# Python 3.9 (deadsnakes) + pip
# # =========================================================
RUN add-apt-repository -y ppa:deadsnakes/ppa \
 && apt-get update \
 && apt-get install -y --no-install-recommends \
    python3.9 \
    python3.9-dev \
    python3.9-venv \
    python3.9-distutils \
 && rm -rf /var/lib/apt/lists/*


RUN ln -sf /usr/bin/python3.9 /usr/local/bin/python \
 && ln -sf /usr/bin/python3.9 /usr/local/bin/python3


RUN curl -fsSL https://bootstrap.pypa.io/get-pip.py -o /tmp/get-pip.py \
 && python /tmp/get-pip.py \
 && rm -f /tmp/get-pip.py \
 && python -m pip install --no-cache-dir -U "pip<25" "setuptools<81" "wheel"

# =========================================================
# PyTorch (CUDA 11.7 build)  
# =========================================================
RUN python -m pip install --no-cache-dir \
    torch==1.13.1+cu117 \
    torchvision==0.14.1+cu117 \
    torchaudio==0.13.1+cu117 \
    --extra-index-url https://download.pytorch.org/whl/cu117

ENV TORCH_CUDA_ARCH_LIST="8.6+PTX"

ENV CUB_HOME=/usr/local/cuda

# =========================================================
# Python deps
# =========================================================
RUN python -m pip install --no-cache-dir \
    "numpy==1.23.1" \
    scipy \
    tqdm \
    omegaconf \
    opencv-python \
    libigl \
    trimesh \
    plyfile \
    imageio \
    pillow \
    tensorboard \
    packaging \
    pybind11 \
    matplotlib \
    lpips

RUN python -m pip install --no-cache-dir \
    chumpy --no-build-isolation --no-use-pep517





# =========================================================
# Bash colors / prompt 
# =========================================================
RUN printf '\n# ---- colors & prompt ----\n' >> /root/.bashrc \
 && printf 'export TERM=xterm-256color\n' >> /root/.bashrc \
 && printf 'force_color_prompt=yes\n' >> /root/.bashrc \
 && printf "alias ls='ls --color=auto'\n" >> /root/.bashrc \
 && printf "alias grep='grep --color=auto'\n" >> /root/.bashrc \
 && printf "PS1='\\[\\033[01;32m\\]\\u@\\h\\[\\033[00m\\]:\\[\\033[01;34m\\]\\w\\[\\033[00m\\]\\$ '\n" >> /root/.bashrc
ENV LD_LIBRARY_PATH=/usr/local/lib/python3.9/dist-packages/torch/lib:$LD_LIBRARY_PATH


SHELL ["/bin/bash", "-lc"]

# =========================================================
# Workspace
# =========================================================
WORKDIR /workspace
CMD ["bash"]
