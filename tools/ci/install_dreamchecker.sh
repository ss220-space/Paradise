#!/bin/bash
set -euo pipefail

source _build_dependencies.sh

wget --timeout=20 --tries=8 -O ~/dreamchecker "https://github.com/SpaceManiac/SpacemanDMM/releases/download/$SPACEMANDMM_TAG/dreamchecker"
chmod +x ~/dreamchecker
~/dreamchecker --version
