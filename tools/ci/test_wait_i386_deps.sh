#!/bin/bash
# Self-test for tools/ci/wait_i386_deps.sh: it must wait for the background install, pass only when the install
# exited 0, and fail when the install failed or left no exit code.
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

if [ "$failures" -ne 0 ]; then
	echo "$failures check(s) failed"
	exit 1
fi
