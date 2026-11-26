set -e
source ~/miniconda3/etc/profile.d/conda.sh
conda create -y -n gvgs python=3.11 > /dev/null
conda activate gvgs
P="pip --isolated install -q"
$P torch==2.5.1 torchvision==0.20.1 torchaudio==2.5.1 --index-url https://download.pytorch.org/whl/cu121
$P open3d plyfile opencv-python lpips trimesh iopath fvcore tqdm "numpy<2" scipy matplotlib
SP=$(python -c "import site;print(site.getsitepackages()[0])")
SRC=~/miniconda3/envs/sam3d-objects/lib/python3.11/site-packages
cp -r $SRC/pytorch3d $SP/ && cp -r $SRC/pytorch3d-0.7.8*info $SP/
export CUDA_HOME=/usr/local/cuda-12.4 PATH=/usr/local/cuda-12.4/bin:$PATH TORCH_CUDA_ARCH_LIST="8.9"
cd ~/LHAN/GVGS
for m in diff-plane-rasterization simple-knn; do rm -rf submodules/$m/build submodules/$m/*.egg-info; pip --isolated install --no-build-isolation ./submodules/$m; done
python -c "import torch, pytorch3d.transforms, diff_plane_rasterization, simple_knn._C, open3d, lpips; print(\"OK torch\", torch.__version__, torch.cuda.is_available())"
echo SETUPDONE
