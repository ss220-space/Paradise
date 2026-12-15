#!/bin/bash
# Self-test for tools/ci/wait_i386_deps.sh: it must wait for the background install, pass when it exited 0, install
# once more in the foreground when it failed or left no exit code, and fail when a required step of that install
# fails. Also checks that install_byond.sh uses it and that every workflow starts the same bounded background install.
set -uo pipefail

script="$(cd "$(dirname "$0")" && pwd)/wait_i386_deps.sh"
failures=0

# Writes a sudo stub to <dir>/bin that logs its calls to <dir>/sudo.log. It exits 100 when its arguments contain
# $FAKE_SUDO_FAIL (when that is set), else 0.
make_sudo_stub() {
	mkdir -p "$1/bin"
	# shellcheck disable=SC2016 # $* and $FAKE_SUDO_FAIL expand when the stub runs
	printf '#!/bin/bash\necho "sudo $*" >> "%s/sudo.log"\n[ -n "${FAKE_SUDO_FAIL:-}" ] && [[ "$*" == *"$FAKE_SUDO_FAIL"* ]] && exit 100\nexit 0\n' "$1" > "$1/bin/sudo"
	chmod +x "$1/bin/sudo"
}

# The foreground install, as the sudo stub logs it.
foreground=(
	"sudo dpkg --add-architecture i386"
	"sudo timeout -k 10 60 dpkg --configure -a"
	"sudo timeout -k 10 60 apt-get -o Acquire::http::Timeout=20 -o DPkg::Lock::Timeout=60 update"
	"sudo timeout -k 10 120 apt-get -o Acquire::http::Timeout=20 -o DPkg::Lock::Timeout=60 install -y --no-install-recommends --download-only libgcc-s1:i386 libcurl4:i386"
	"sudo timeout -k 10 120 apt-get -o Acquire::http::Timeout=20 -o DPkg::Lock::Timeout=60 install -f -y --no-install-recommends libgcc-s1:i386 libcurl4:i386"
)

# usage: check <name> <expected exit code> <exit code the fake install writes after 1 s, or "none">
#   <text of the sudo call that fails, or ""> <how many foreground calls the sudo log must hold, in order>
#   [calls: how many times the job calls the script]
# A second foreground install makes the sudo log longer than expected.
check() {
	local name=$1 expected=$2 install_rc=$3 fail_on=$4 want_lines=$5 calls=${6:-1} tmp pid got log_ok=yes
	tmp=$(mktemp -d)
	make_sudo_stub "$tmp"
	echo "fake install log" > "$tmp/i386-deps.log"
	if [ "$install_rc" = "none" ]; then
		sleep 1 &
	else
		(sleep 1; echo "$install_rc" > "$tmp/i386-deps.rc") &
	fi
	pid=$!
	for ((i = 0; i < calls; i++)); do
		PATH="$tmp/bin:$PATH" FAKE_SUDO_FAIL="$fail_on" RUNNER_TEMP="$tmp" I386_DEPS_PID="$pid" bash "$script" >> "$tmp/out" 2>&1
		got=$?
	done
	touch "$tmp/sudo.log"
	if [ "$want_lines" = 0 ]; then
		[ -s "$tmp/sudo.log" ] && log_ok=no
	else
		diff <(printf '%s\n' "${foreground[@]:0:want_lines}") "$tmp/sudo.log" > /dev/null || log_ok=no
	fi
	if [ "$got" = "$expected" ] && [ "$log_ok" = yes ]; then
		echo "ok: $name"
	else
		echo "FAIL: $name: exit $got (expected $expected), sudo calls as expected: $log_ok"
		cat "$tmp/out" "$tmp/sudo.log"
		failures=$((failures + 1))
	fi
	rm -rf "$tmp"
}

check "waits for a successful install" 0 0 "" 0
check "installs in the foreground after a failed install" 0 100 "" 5
check "installs in the foreground when the install left no exit code" 0 none "" 5
check "the foreground install goes on when dpkg --configure -a fails" 0 124 "--configure -a" 5
check "the foreground install goes on when apt-get update fails" 0 124 " update" 5
check "fails when adding the i386 architecture fails" 1 124 "--add-architecture" 1
check "fails when the foreground download fails" 1 124 "--download-only" 4
check "fails when the foreground install from the cache fails" 1 124 "install -f" 5
check "a second call after a foreground install passes without another" 0 100 "" 5 2
check "a second call after two failed installs fails without another" 1 100 "install -f" 5 2

if RUNNER_TEMP=/nonexistent I386_DEPS_PID="" bash "$script"; then
	echo "ok: does nothing without a background install"
else
	echo "FAIL: does nothing without a background install"
	failures=$((failures + 1))
fi

# install_byond.sh: with a background install it waits for it and never runs apt itself while it runs (two apt runs
# fail on the dpkg lock), and stops before the BYOND step when that install and its foreground retry failed. sudo is a
# stub that logs its calls; a cached BYOND in a fake HOME keeps the BYOND step offline.
install="$(cd "$(dirname "$0")" && pwd)/install_byond.sh"
# usage: check_install <name> <expected exit code> <background install exit code, or "unset" for no background install>
#   <text of the sudo call that fails, or ""> <expect an apt install of libcurl4:i386: yes|no>
check_install() {
	local name=$1 expected=$2 install_rc=$3 fail_on=$4 want_apt=$5 tmp got apt cached pid=
	tmp=$(mktemp -d)
	mkdir -p "$tmp/home/BYOND/byond/bin"
	echo "1.2" > "$tmp/home/BYOND/version.txt"
	make_sudo_stub "$tmp"
	echo "fake install log" > "$tmp/i386-deps.log"
	if [ "$install_rc" != "unset" ]; then
		(sleep 1; echo "$install_rc" > "$tmp/i386-deps.rc") &
		pid=$!
	fi
	PATH="$tmp/bin:$PATH" FAKE_SUDO_FAIL="$fail_on" HOME="$tmp/home" RUNNER_TEMP="$tmp" I386_DEPS_PID="$pid" BYOND_MAJOR=1 BYOND_MINOR=2 \
		bash "$install" > "$tmp/out" 2>&1
	got=$?
	apt=no; grep -q 'apt.* install.*libcurl4:i386' "$tmp/sudo.log" 2>/dev/null && apt=yes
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

check_install "install_byond.sh waits for the background install and runs no apt" 0 0 "" no
check_install "install_byond.sh stops before BYOND when both installs failed" 1 100 "install -f" yes
check_install "install_byond.sh runs apt itself without a background install" 0 unset "" yes

# Every workflow that starts the background install runs this exact command: each apt run bounded, each step chained
# with && so a failure stops it, and the same packages as the foreground install.
read -r -d '' start_command <<'EOF'
nohup bash -c 'o="-o Acquire::http::Timeout=20"; p="libgcc-s1:i386 libcurl4:i386"; sudo dpkg --add-architecture i386 && { sudo timeout -k 10 90 apt-get $o update || true; } && sudo timeout -k 10 120 apt-get $o install -y --no-install-recommends --download-only $p && sudo timeout -k 10 120 apt-get install -y --no-install-recommends $p; echo $? > "$RUNNER_TEMP/i386-deps.rc"' < /dev/null > "$RUNNER_TEMP/i386-deps.log" 2>&1 &
EOF
workflows="$(cd "$(dirname "$0")/../../.github/workflows" && pwd)"
started=0
for wf in "$workflows"/*.yml; do
	line=$(grep -h 'i386-deps.rc' "$wf") || continue
	started=$((started + 1))
	if [ "${line#"${line%%[![:space:]]*}"}" = "$start_command" ]; then
		echo "ok: $(basename "$wf") starts the bounded background install"
	else
		echo "FAIL: $(basename "$wf"): the background install command must be exactly: $start_command"
		failures=$((failures + 1))
	fi
done
if [ "$started" = 0 ]; then
	echo "FAIL: no workflow starts the background install; the workflow check matched nothing"
	failures=$((failures + 1))
fi

if [ "$failures" -ne 0 ]; then
	echo "$failures check(s) failed"
	exit 1
fi
