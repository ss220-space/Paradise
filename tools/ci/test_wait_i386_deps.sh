#!/bin/bash
# Self-test for tools/ci/wait_i386_deps.sh: it must wait for the background install, pass only when the install
# exited 0, and fail when the install failed or left no exit code. Also checks that install_byond.sh uses it.
set -uo pipefail

script="$(cd "$(dirname "$0")" && pwd)/wait_i386_deps.sh"
failures=0

# usage: check <name> <expected exit code> <exit code the fake install writes after 1 s, or "none">
check() {
	local name=$1 expected=$2 install_rc=$3 tmp pid got
	tmp=$(mktemp -d)
	echo "fake install log" > "$tmp/i386-deps.log"
	if [ "$install_rc" = "none" ]; then
		sleep 1 &
	else
		(sleep 1; echo "$install_rc" > "$tmp/i386-deps.rc") &
	fi
	pid=$!
	RUNNER_TEMP="$tmp" I386_DEPS_PID="$pid" bash "$script" > "$tmp/out" 2>&1
	got=$?
	if [ "$got" = "$expected" ]; then
		echo "ok: $name"
	else
		echo "FAIL: $name: exit $got, expected $expected"
		cat "$tmp/out"
		failures=$((failures + 1))
	fi
	rm -rf "$tmp"
}

check "waits for a successful install" 0 0
check "fails after a failed install" 1 100
check "fails when the install left no exit code" 1 none

if RUNNER_TEMP=/nonexistent I386_DEPS_PID="" bash "$script"; then
	echo "ok: does nothing without a background install"
else
	echo "FAIL: does nothing without a background install"
	failures=$((failures + 1))
fi

# install_byond.sh: with a background install it waits for it and never runs apt itself (two apt runs fail on the dpkg
# lock), and stops before the BYOND step when that install failed. sudo is a stub that logs its calls; a cached BYOND
# in a fake HOME keeps the BYOND step offline.
install="$(cd "$(dirname "$0")" && pwd)/install_byond.sh"
# usage: check_install <name> <expected exit code> <background install exit code, or "unset" for no background install> <expect apt: yes|no>
check_install() {
	local name=$1 expected=$2 install_rc=$3 want_apt=$4 tmp got apt cached pid=
	tmp=$(mktemp -d)
	mkdir -p "$tmp/bin" "$tmp/home/BYOND/byond/bin"
	echo "1.2" > "$tmp/home/BYOND/version.txt"
	printf '#!/bin/bash\necho "sudo $*" >> "%s/sudo.log"\n' "$tmp" > "$tmp/bin/sudo"
	chmod +x "$tmp/bin/sudo"
	echo "fake install log" > "$tmp/i386-deps.log"
	if [ "$install_rc" != "unset" ]; then
		(sleep 1; echo "$install_rc" > "$tmp/i386-deps.rc") &
		pid=$!
	fi
	PATH="$tmp/bin:$PATH" HOME="$tmp/home" RUNNER_TEMP="$tmp" I386_DEPS_PID="$pid" BYOND_MAJOR=1 BYOND_MINOR=2 \
		bash "$install" > "$tmp/out" 2>&1
	got=$?
	apt=no; grep -q 'apt' "$tmp/sudo.log" 2>/dev/null && apt=yes
	cached=no; grep -q 'Using cached directory' "$tmp/out" && cached=yes
	if [ "$got" = "$expected" ] && [ "$apt" = "$want_apt" ] && { [ "$expected" = 0 ] || [ "$cached" = no ]; }; then
		echo "ok: $name"
	else
		echo "FAIL: $name: exit $got (expected $expected), apt=$apt (expected $want_apt), BYOND step reached=$cached"
		cat "$tmp/out"
		failures=$((failures + 1))
	fi
	rm -rf "$tmp"
}

check_install "install_byond.sh waits for the background install and runs no apt" 0 0 no
check_install "install_byond.sh stops before BYOND when the background install failed" 1 100 no
check_install "install_byond.sh runs apt itself without a background install" 0 unset yes

if [ "$failures" -ne 0 ]; then
	echo "$failures check(s) failed"
	exit 1
fi
