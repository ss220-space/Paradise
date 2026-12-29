#!/bin/bash
set -euo pipefail

source _build_dependencies.sh

wget --timeout=20 --tries=8 -O ~/dmdoc "https://github.com/SpaceManiac/SpacemanDMM/releases/download/$SPACEMANDMM_TAG/dmdoc"
chmod +x ~/dmdoc
~/dmdoc --version
