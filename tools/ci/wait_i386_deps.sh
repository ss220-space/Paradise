#!/bin/bash
# Waits for the i386 library install that CI jobs start in the background before checkout
# (the "Start i386 library install" step) and prints its log once. If that install failed or was stopped by its
# own time limits (a slow or stalled mirror), installs once more in the foreground from another official mirror, so a
# bad mirror costs minutes instead of the job's whole timeout. Fails if that install fails too.
# Does nothing when no such install was started.
set -euo pipefail

if [ -z "${I386_DEPS_PID:-}" ]; then
	exit 0
fi

tail --pid="$I386_DEPS_PID" -f /dev/null

if [ ! -f "$RUNNER_TEMP/i386-deps.shown" ]; then
	echo "::group::i386 library install log"
	cat "$RUNNER_TEMP/i386-deps.log"
	echo "::endgroup::"
	touch "$RUNNER_TEMP/i386-deps.shown"
fi

rc=$(cat "$RUNNER_TEMP/i386-deps.rc" 2>/dev/null || echo "missing")
if [ "$rc" = "0" ]; then
	exit 0
fi

# A job can call this more than once; the foreground install runs only on the first call.
if [ -f "$RUNNER_TEMP/i386-deps.retried" ]; then
	echo "::error::i386 library install failed (exit code: $rc)"
	exit 1
fi
touch "$RUNNER_TEMP/i386-deps.retried"
echo "::warning::Background i386 library install failed (exit code: $rc); installing in the foreground"

# GitHub's images list the mirror of the runner's cloud first (azure.archive.ubuntu.com or a region of
# ec2.archive.ubuntu.com) and Canonical's own https://archive.ubuntu.com second. apt goes to the second only on an
# error, not when the first is slow, so the retry takes the cloud's mirror off the list. A list without that second
# mirror stays as it is.
mirrors=${APT_MIRRORS_FILE:-/etc/apt/apt-mirrors.txt}
if grep -qF 'https://archive.ubuntu.com/' "$mirrors" 2> /dev/null; then
	sudo sed -i '/\.archive\.ubuntu\.com/d' "$mirrors" || true
	echo "apt mirrors for the retry:"
	cat "$mirrors"
else
	echo "::warning::No second apt mirror in $mirrors; retrying with the same one"
fi

# The time limits keep a stalled mirror from using up the job: a stalled connection fails after 20 s and apt
# retries it, and `timeout` stops a mirror that is merely slow. The download and the install get separate limits: a
# kill during the download leaves dpkg clean, and the install from the local cache normally takes 10-20 s, so its
# limit stops only a hang. A background install stopped inside dpkg leaves packages unconfigured or unpacked without
# their dependencies, and apt then refuses any install that names packages: `dpkg --configure -a` finishes the first,
# and `apt-get install -f` with no packages repairs the second (on a healthy system it does nothing). dpkg doesn't wait
# for the lock, so its failure is ignored and apt waits for the lock instead. With both mirrors stalled this takes about
# 5 minutes; even with dpkg hanging too, both installs stay under 12 of the jobs' 15.
packages=(libgcc-s1:i386 libcurl4:i386)
apt_opts=(-o Acquire::http::Timeout=20 -o DPkg::Lock::Timeout=60)
rc=0
{
	sudo dpkg --add-architecture i386 \
		&& { sudo timeout -k 10 30 dpkg --configure -a || true; } \
		&& { sudo timeout -k 10 60 apt-get "${apt_opts[@]}" update || true; } \
		&& sudo timeout -k 10 60 apt-get "${apt_opts[@]}" install -f -y --no-install-recommends \
		&& sudo timeout -k 10 120 apt-get "${apt_opts[@]}" install -y --no-install-recommends --download-only "${packages[@]}" \
		&& sudo timeout -k 10 120 apt-get "${apt_opts[@]}" install -f -y --no-install-recommends "${packages[@]}"
} || rc=$?
echo "$rc" > "$RUNNER_TEMP/i386-deps.rc"
if [ "$rc" != "0" ]; then
	echo "::error::i386 library install failed again in the foreground (exit code: $rc)"
	exit 1
fi
