#!/bin/bash
set -e

FILE_ID="1FFXjl_egat0WH3BCfFo51ZVcXo_bVnSL"

pip install gdown

mkdir -p modpack
gdown "https://drive.google.com/uc?id=$FILE_ID" -O modpack/modpack.zip

echo "Conteúdo do ZIP:"
unzip -l modpack/modpack.zip | head -40
