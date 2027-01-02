# This file has all the information on what versions of libraries are thrown into the code
# For dreamchecker
export SPACEMANDMM_TAG=suite-1.12
# For TGUI
export NODE_VERSION=22.11.0
# Stable Byond Major
export STABLE_BYOND_MAJOR=516
# Stable Byond Minor
export STABLE_BYOND_MINOR=1694
# SHA-256 of that version's Linux zip; a download with another content is refused. To get the one of a new version:
# curl -sSfO https://www.byond.com/download/build/516/516.1694_byond_linux.zip && sha256sum 516.1694_byond_linux.zip
export STABLE_BYOND_SHA256=e2bf06aaa040decfa74fa777611cda94557c5b357ecbe37fb90a00c1ff19bf67
# Beta Byond Major: the next version. CI tests it next to the stable one while these three lines are set, and Deploy can put it on a server
#export BETA_BYOND_MAJOR=516
# Beta Byond Minor
#export BETA_BYOND_MINOR=
# SHA-256 of its Linux zip
#export BETA_BYOND_SHA256=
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
