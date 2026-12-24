
#!/bin/bash
set -e

FILE_ID="1FFXjl_egat0WH3BCfFo51ZVcXo_bVnSL"

mkdir -p modpack
cd modpack

pip install gdown
gdown "https://drive.google.com/uc?id=$FILE_ID" -O modpack.zip

unzip -o modpack.zip
