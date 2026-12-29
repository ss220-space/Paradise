# This file has all the information on what versions of libraries are thrown into the code
# For dreamchecker
export SPACEMANDMM_TAG=suite-1.12
# For TGUI
export NODE_VERSION=22.11.0
# Stable Byond Major
export STABLE_BYOND_MAJOR=516
# Stable Byond Minor
export STABLE_BYOND_MINOR=1694
# Beta Byond Major: the next version. To test it in CI next to the stable one, set both and add "BETA" to the byondtype matrices in .github/workflows. One station is enough: in run_station_test.yml only if inputs.all_levels is set
#export BETA_BYOND_MAJOR=516
# Beta Byond Minor
#export BETA_BYOND_MINOR=
# For the RUSTG library. Not actually installed by CI but kept as a reference
export RUSTG_VERSION=7.1.2-ss1984

# Python version for mapmerge and other tools
export PYTHON_VERSION=3.13.5

# Bun version
export BUN_VERSION=1.3.5


#hypnagogic repo
export CUTTER_REPO=spacestation13/hypnagogic

#hypnagogic git tag
export CUTTER_VERSION=v5.0.1
