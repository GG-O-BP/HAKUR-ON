#!/bin/bash
# SPDX-License-Identifier: MPL-2.0
set -eu
cd /tmp/goban
export HF_HUB_DISABLE_PROGRESS_BARS=1 HF_HUB_ENABLE_HF_TRANSFER=0
python -m pip install -q --no-cache-dir sgfmill==1.1.1 transformers==4.57.6 huggingface-hub==0.36.2 safetensors==0.7.0 tiktoken==0.12.0 soundfile==0.13.1 accelerate==1.13.0
test -d YuE || git clone --quiet https://github.com/multimodal-art-projection/YuE.git
git -C YuE checkout -q 1116bea76032bee5668e5f097294d082fa0b84f0
export PYTHONPATH=/tmp/goban/YuE/src
python -c 'import torch;print(torch.__version__,torch.cuda.get_device_name(0))'
if [[ $# == 0 ]];then set -- game4.sgf logos.json;fi
python -u logos.py "$@"
echo LOGOS_FINISHED
python -c 'from yue2 import YuE2Pipeline; p=YuE2Pipeline.from_pretrained(device="cuda",revision="14fc6c6f146441b1dd6363fcb2e01e82a6914cb7",vae_revision="9a94e1d0ea9f8087e98f77fa88df4a4068104d2a");p.close()'
echo PREPARED
