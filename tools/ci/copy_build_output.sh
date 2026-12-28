#!/bin/bash
set -euo pipefail

# icons/ is not copied: the build generates nothing there, and every job that
# downloads this artifact checks out the same commit first.
echo "Copying build outputs..."
mkdir -p "$1"/tgui/public

echo "Copying .dmb and .rsc files..."
cp paradise.dmb paradise.rsc "$1"/

echo "Copying resources..."
cp -r tgui/public/* "$1"/tgui/public/

echo "Build outputs successfully copied!"
