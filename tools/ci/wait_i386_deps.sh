#!/bin/bash
# Waits for the i386 library install that CI jobs start in the background before checkout
# (the "Start i386 library install" step), prints its log once and fails if it failed.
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
if [ "$rc" != "0" ]; then
	echo "::error::i386 library install failed (exit code: $rc)"
	exit 1
fi
