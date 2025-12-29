#!/usr/bin/env bash
set -euo pipefail

# ==============================
# Config
# ==============================
export MAX_JOBS=${MAX_JOBS:-6}

ROOT_DIR=$(cd "$(dirname "$0")" && pwd)
AVATAR_DIR="$ROOT_DIR/SplattingAvatar"
TP_DIR="$AVATAR_DIR/third_party"

AVATAR_REPO="https://github.com/initialneil/SplattingAvatar.git"
PYTORCH3D_REPO="https://github.com/facebookresearch/pytorch3d.git"

pip_has () {
  python - <<EOF
import importlib.util, sys
sys.exit(0 if importlib.util.find_spec("$1") else 1)
EOF
}

echo "== Setup: SplattingAvatar =="

# ==============================
# Clone SplattingAvatar
# ==============================
if [ ! -d "$AVATAR_DIR" ]; then
  echo "[clone] SplattingAvatar"
  git clone --recursive "$AVATAR_REPO" "$AVATAR_DIR"
else
  echo "[skip] SplattingAvatar already exists"
fi

# ==============================
# PyTorch3D (inside SplattingAvatar)
# ==============================
echo "== PyTorch3D =="

mkdir -p "$TP_DIR"

if pip_has pytorch3d; then
  echo "[skip] pytorch3d already installed"
else
  if [ ! -d "$TP_DIR/pytorch3d" ]; then
    echo "[clone] pytorch3d"
    git clone --recursive "$PYTORCH3D_REPO" "$TP_DIR/pytorch3d"
  else
    echo "[info] pytorch3d source exists"
  fi

  pushd "$TP_DIR/pytorch3d" >/dev/null
  pip install . --no-build-isolation
  popd >/dev/null
fi

python - <<EOF
from pytorch3d import _C
print("[ok] pytorch3d _C loaded")
EOF

# ==============================
# SplattingAvatar submodules
# ==============================
echo "== Gaussian submodules =="

pushd "$AVATAR_DIR" >/dev/null
git submodule update --init --recursive

if ! pip_has diff_gaussian_rasterization; then
  pip install submodules/diff-gaussian-rasterization
else
  echo "[skip] diff_gaussian_rasterization"
fi

if ! pip_has simple_knn; then
  pip install submodules/simple-knn
else
  echo "[skip] simple_knn"
fi

# ==============================
# simple_phongsurf (REQUIRED)
# ==============================
echo "== simple_phongsurf =="

if [ ! -d model/simple_phongsurf ]; then
  echo "[error] model/simple_phongsurf directory not found"
  exit 1
fi

# always reinstall (non-editable)
pip uninstall -y simple_phongsurf || true

pip install model/simple_phongsurf --no-build-isolation

# hard runtime check
python - <<'EOF'
try:
    from simple_phongsurf import PhongSurfacePy3d
    print("[ok] simple_phongsurf import OK")
except Exception as e:
    print("[error] simple_phongsurf import failed:", e)
    raise
EOF


popd >/dev/null

# ==============================
# Final sanity check
# ==============================
echo "== Sanity check =="

python - <<EOF
import torch
print("torch:", torch.__version__)
print("cuda:", torch.version.cuda)
print("cuda available:", torch.cuda.is_available())

import pytorch3d
import diff_gaussian_rasterization
import simple_knn
import simple_phongsurf
print("ALL OK")
EOF

echo "== Setup completed successfully =="
