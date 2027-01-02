#!/bin/bash
# Self-test for tools/ci/wait_i386_deps.sh: it must wait for the background install, pass when it exited 0, install
# once more in the foreground when it failed or left no exit code, and fail when a required step of that install
# fails. Also checks that install_byond.sh uses it and that every workflow starts the same bounded background install.
set -uo pipefail

script="$(cd "$(dirname "$0")" && pwd)/wait_i386_deps.sh"
failures=0

# Writes a sudo stub to <dir>/bin that logs its calls to <dir>/sudo.log. It exits 100 when its arguments match the
# glob pattern $FAKE_SUDO_FAIL (when that is set), else 0. Of the commands it only runs sed, for the mirror list.
make_sudo_stub() {
	mkdir -p "$1/bin"
	# shellcheck disable=SC2016 # $*, $1, $@ and $FAKE_SUDO_FAIL expand when the stub runs
	printf '#!/bin/bash\necho "sudo $*" >> "%s/sudo.log"\n[ -n "${FAKE_SUDO_FAIL:-}" ] && [[ "$*" == $FAKE_SUDO_FAIL ]] && exit 100\n[ "$1" = sed ] && exec "$@"\nexit 0\n' "$1" > "$1/bin/sudo"
	chmod +x "$1/bin/sudo"
}

# The foreground install, as the sudo stub logs it.
foreground=(
	"sudo dpkg --add-architecture i386"
	"sudo timeout -k 10 30 dpkg --configure -a"
	"sudo timeout -k 10 60 apt-get -o Acquire::http::Timeout=20 -o DPkg::Lock::Timeout=60 update"
	"sudo timeout -k 10 60 apt-get -o Acquire::http::Timeout=20 -o DPkg::Lock::Timeout=60 install -f -y --no-install-recommends"
	"sudo timeout -k 10 120 apt-get -o Acquire::http::Timeout=20 -o DPkg::Lock::Timeout=60 install -y --no-install-recommends --download-only libgcc-s1:i386 libcurl4:i386"
	"sudo timeout -k 10 120 apt-get -o Acquire::http::Timeout=20 -o DPkg::Lock::Timeout=60 install -f -y --no-install-recommends libgcc-s1:i386 libcurl4:i386"
)

# usage: check <name> <expected exit code> <exit code the fake install writes after 1 s, or "none">
#   <glob pattern of the sudo call that fails, or ""> <how many foreground calls the sudo log must hold, in order>
#   [calls: how many times the job calls the script; each call must exit with the expected code]
# A second foreground install makes the sudo log longer than expected. There is no mirror list here: check_mirrors has it.
check() {
	local name=$1 expected=$2 install_rc=$3 fail_on=$4 want_lines=$5 calls=${6:-1} tmp pid rc got="" log_ok=yes rc_ok=yes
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
		PATH="$tmp/bin:$PATH" FAKE_SUDO_FAIL="$fail_on" APT_MIRRORS_FILE="$tmp/none" RUNNER_TEMP="$tmp" I386_DEPS_PID="$pid" bash "$script" >> "$tmp/out" 2>&1
		rc=$?
		got="$got $rc"
		[ "$rc" = "$expected" ] || rc_ok=no
	done
	touch "$tmp/sudo.log"
	if [ "$want_lines" = 0 ]; then
		[ -s "$tmp/sudo.log" ] && log_ok=no
	else
		diff <(printf '%s\n' "${foreground[@]:0:want_lines}") "$tmp/sudo.log" > /dev/null || log_ok=no
	fi
	if [ "$rc_ok" = yes ] && [ "$log_ok" = yes ]; then
		echo "ok: $name"
	else
		echo "FAIL: $name: exit codes$got (expected $expected from each call), sudo calls as expected: $log_ok"
		cat "$tmp/out" "$tmp/sudo.log"
		failures=$((failures + 1))
	fi
	rm -rf "$tmp"
}

check "waits for a successful install" 0 0 "" 0
check "installs in the foreground after a failed install" 0 100 "" 6
check "installs in the foreground when the install left no exit code" 0 none "" 6
check "the foreground install goes on when dpkg --configure -a fails" 0 124 "*--configure -a" 6
check "the foreground install goes on when apt-get update fails" 0 124 "* update" 6
check "fails when adding the i386 architecture fails" 1 124 "*--add-architecture*" 1
check "fails when the repair of broken packages fails" 1 124 "*install -f -y --no-install-recommends" 4
check "fails when the foreground download fails" 1 124 "*--download-only*" 5
check "fails when the foreground install from the cache fails" 1 124 "*--no-install-recommends libgcc*" 6
check "a second call after a foreground install passes without another" 0 100 "" 6 2
check "a second call after two failed installs fails without another" 1 100 "*--no-install-recommends libgcc*" 6 2

# usage: check_mirrors <name> <exit code of the background install> <mirror list before> <mirror list expected after>
#   [glob pattern of the sudo call that fails]
# The job passes in every case, and the retry never touches the list before the background install is over.
check_mirrors() {
	local name=$1 install_rc=$2 before=$3 after=$4 fail_on=${5:-} tmp rc first
	tmp=$(mktemp -d)
	make_sudo_stub "$tmp"
	echo "fake install log" > "$tmp/i386-deps.log"
	echo "$install_rc" > "$tmp/i386-deps.rc"
	printf '%b' "$before" > "$tmp/mirrors"
	true &
	PATH="$tmp/bin:$PATH" FAKE_SUDO_FAIL="$fail_on" APT_MIRRORS_FILE="$tmp/mirrors" RUNNER_TEMP="$tmp" I386_DEPS_PID=$! bash "$script" > "$tmp/out" 2>&1
	rc=$?
	# The list has to change before the first apt run.
	first=$(grep -nE 'sed|apt-get' "$tmp/sudo.log" 2> /dev/null | head -n 1)
	if [ "$rc" = 0 ] && [ "$(cat "$tmp/mirrors")" = "$(printf '%b' "$after")" ] && { [ "$before" = "$after" ] || [[ "$first" == *"sudo sed"* ]]; }; then
		echo "ok: $name"
	else
		echo "FAIL: $name: exit $rc (expected 0), mirror list:"
		cat "$tmp/mirrors" "$tmp/out"
		failures=$((failures + 1))
	fi
	rm -rf "$tmp"
}

azure='http://azure.archive.ubuntu.com/ubuntu/\tpriority:1\n'
ec2='http://us-west-2.ec2.archive.ubuntu.com/ubuntu/\tpriority:1\n'
official='https://archive.ubuntu.com/ubuntu/\tpriority:2\nhttps://security.ubuntu.com/ubuntu/\tpriority:3\n'
check_mirrors "the retry takes the Azure mirror off the list" 124 "$azure$official" "$official"
check_mirrors "the retry takes an EC2 mirror off the list" 124 "$ec2$official" "$official"
check_mirrors "a successful install keeps the list" 0 "$azure$official" "$azure$official"
check_mirrors "a list with no second mirror stays" 124 "$azure" "$azure"
check_mirrors "the retry goes on when the list can't be changed" 124 "$azure$official" "$azure$official" "sed *"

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
#   <glob pattern of the sudo call that fails, or ""> <apt use: yes (an install of libcurl4:i386) or no (no sudo call)>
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
	PATH="$tmp/bin:$PATH" FAKE_SUDO_FAIL="$fail_on" APT_MIRRORS_FILE="$tmp/none" HOME="$tmp/home" RUNNER_TEMP="$tmp" I386_DEPS_PID="$pid" BYOND_MAJOR=1 BYOND_MINOR=2 \
		bash "$install" > "$tmp/out" 2>&1
	got=$?
	apt=no
	if [ -s "$tmp/sudo.log" ]; then
		apt=other
		grep -q 'apt.* install.*libcurl4:i386' "$tmp/sudo.log" && apt=yes
	fi
	cached=no; grep -q 'Using cached directory' "$tmp/out" && cached=yes
	if [ "$got" = "$expected" ] && [ "$apt" = "$want_apt" ] && { [ "$expected" = 0 ] || [ "$cached" = no ]; }; then
		echo "ok: $name"
	else
		echo "FAIL: $name: exit $got (expected $expected), apt=$apt (expected $want_apt), BYOND step reached=$cached"
		cat "$tmp/out" "$tmp/sudo.log" 2>/dev/null
		failures=$((failures + 1))
	fi
	rm -rf "$tmp"
}

check_install "install_byond.sh waits for the background install and runs no apt" 0 0 "" no
check_install "install_byond.sh stops before BYOND when both installs failed" 1 100 "*--no-install-recommends libgcc*" yes
check_install "install_byond.sh runs apt itself without a background install" 0 unset "" yes

# The jobs that need the i386 libraries, and any other workflow that starts the background install, run this exact
# command and pass its PID on: each apt run bounded, each step chained with && so a failure stops it, and the same
# packages as the foreground install.
read -r -d '' start_command <<'EOF'
nohup bash -c 'o="-o Acquire::http::Timeout=20"; p="libgcc-s1:i386 libcurl4:i386"; sudo dpkg --add-architecture i386 && { sudo timeout -k 10 30 apt-get $o update || true; } && sudo timeout -k 10 45 apt-get $o install -y --no-install-recommends --download-only $p && sudo timeout -k 10 120 apt-get install -y --no-install-recommends $p; echo $? > "$RUNNER_TEMP/i386-deps.rc"' < /dev/null > "$RUNNER_TEMP/i386-deps.log" 2>&1 &
EOF
# shellcheck disable=SC2016 # the workflow line itself, expanded by the runner
pid_line='echo "I386_DEPS_PID=$!" >> "$GITHUB_ENV"'
workflows="$(cd "$(dirname "$0")/../../.github/workflows" && pwd)"
required=(run_station_test setup_build_artifact_station_tests setup_build_artifact_unit_tests run_unit_tests compile_all_maps)
for wf in "$workflows"/*.yml; do
	name=$(basename "$wf" .yml)
	if [[ " ${required[*]} " != *" $name "* ]] && ! grep -q 'i386-deps.rc' "$wf"; then
		continue
	fi
	# The command line and the line after it, without indentation.
	lines=$(sed 's/^[[:space:]]*//' "$wf" | grep -xF -A1 -- "$start_command")
	if [ "$lines" = "$start_command"$'\n'"$pid_line" ]; then
		echo "ok: $name.yml starts the bounded background install"
	else
		echo "FAIL: $name.yml: needs this exact line, followed by $pid_line: $start_command"
		failures=$((failures + 1))
	fi
done
for name in "${required[@]}"; do
	if [ ! -f "$workflows/$name.yml" ]; then
		echo "FAIL: $name.yml is missing; update the list of jobs that need the i386 libraries"
		failures=$((failures + 1))
	fi
done

if [ "$failures" -ne 0 ]; then
	echo "$failures check(s) failed"
	exit 1
fi
