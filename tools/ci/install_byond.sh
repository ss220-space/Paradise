#!/bin/bash
set -euo pipefail

# libbyond.so links libcurl.so.4. CI jobs install it in the background before checkout;
# waiting for that job also keeps the two apt runs from failing on the dpkg lock.
if [ -n "${I386_DEPS_PID:-}" ]; then
  bash "$(dirname "$0")/wait_i386_deps.sh"
else
  sudo dpkg --add-architecture i386
  sudo apt-get update
  sudo apt install libcurl4:i386
fi

if [ -z "${BYOND_MAJOR+x}" ]; then
  source _build_dependencies.sh
  # if some other build step hasn't specified the specific BYOND version we're not
  # gonna get it straight from _build_dependencies.sh so one more fallback here
  BYOND_MAJOR=$STABLE_BYOND_MAJOR
  BYOND_MINOR=$STABLE_BYOND_MINOR
  BYOND_SHA256=${STABLE_BYOND_SHA256:-}

  if [ -z "$1" ]; then
    echo "No arg specified. Assuming STABLE."
  else
    if [ "$1" == "BETA" ]; then
      BYOND_MAJOR=$BETA_BYOND_MAJOR
      BYOND_MINOR=$BETA_BYOND_MINOR
      BYOND_SHA256=${BETA_BYOND_SHA256:-}
    fi
  fi


fi

if [ -d "$HOME/BYOND/byond/bin" ] && grep -Fxq "${BYOND_MAJOR}.${BYOND_MINOR}" $HOME/BYOND/version.txt;
then
  echo "Using cached directory."
else
  echo "Setting up BYOND."
  if [ -z "${BYOND_SHA256:-}" ]; then
    echo "_build_dependencies.sh has no SHA-256 for BYOND ${BYOND_MAJOR}.${BYOND_MINOR}. Set it next to the version."
    exit 1
  fi

  rm -rf "$HOME/BYOND"
  mkdir -p "$HOME/BYOND"
  cd "$HOME/BYOND"

  # Not HTTPS: byond.com answers it with 403 on GitHub's runners. The checksum below is what vouches for the file.
  if ! curl -L --fail --retry 3 --retry-max-time 300 --connect-timeout 20 --max-time 120 --max-filesize 50M \
  	-H "User-Agent: ParadiseSS1984/Paradise CI" \
    "http://www.byond.com/download/build/${BYOND_MAJOR}/${BYOND_MAJOR}.${BYOND_MINOR}_byond_linux.zip" \
    -o byond.zip; then
    echo "Failed to download BYOND!"
    exit 1
  fi

  if ! file byond.zip | grep -q "Zip archive"; then
    echo "Invalid archive detected:"
    # The prefix keeps a line of the answer from being read as a GitHub Actions command ("::...").
    head -c 500 byond.zip | cat -v | sed 's/^/| /'
    exit 1
  fi

  if ! echo "$BYOND_SHA256  byond.zip" | sha256sum --check --status; then
    echo "The downloaded BYOND ${BYOND_MAJOR}.${BYOND_MINOR} is not the file named in _build_dependencies.sh:"
    echo "expected SHA-256 $BYOND_SHA256"
    echo "downloaded       $(sha256sum < byond.zip | cut -d' ' -f1)"
    exit 1
  fi

  unzip -q byond.zip

  if [ ! -d "byond" ]; then
    echo "Extraction failed! Contents:"
    ls -la
    exit 1
  fi

  rm byond.zip
  cd byond
  make here
  echo "$BYOND_MAJOR.$BYOND_MINOR" > "$HOME/BYOND/version.txt"
  cd ~/
fi
