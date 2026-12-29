#!/bin/bash
# Self-test for tools/ci/install_byond.sh: it installs the version and the release channel that _build_dependencies.sh
# names, and refuses a download whose SHA-256 is another one or is not set. Runs offline: curl and sudo
# are stubs, and the "download" is a small zip made here.
set -uo pipefail

ci="$(cd "$(dirname "$0")" && pwd)"
failures=0
tmp=$(mktemp -d)
trap 'rm -rf "${tmp:?}"' EXIT

mkdir -p "$tmp/bin" "$tmp/repo/tools/ci" "$tmp/zip/byond/bin"
cp "$ci/install_byond.sh" "$tmp/repo/tools/ci/"
printf 'here:\n\techo made > bin/byondsetup\n' > "$tmp/zip/byond/Makefile"
echo binary > "$tmp/zip/byond/bin/DreamMaker"
(cd "$tmp/zip" && python3 -m zipfile -c "$tmp/good.zip" byond)
# Whole and installable, so that only the checksum can tell it apart.
echo changed > "$tmp/zip/byond/bin/DreamMaker"
(cd "$tmp/zip" && python3 -m zipfile -c "$tmp/bad.zip" byond)
printf 'an error page\r::error::planted\n::add-mask::planted\n' > "$tmp/page.zip"
sum=$(sha256sum < "$tmp/good.zip" | cut -d' ' -f1)
bad_sum=$(sha256sum < "$tmp/bad.zip" | cut -d' ' -f1)

printf '#!/bin/bash\nexit 0\n' > "$tmp/bin/sudo"
# Writes its arguments to $LOG, and copies $DOWNLOAD to the file named after -o.
cat > "$tmp/bin/curl" <<'STUB'
#!/bin/bash
echo "$*" >> "$LOG"
while [ $# -gt 0 ]; do
	[ "$1" = -o ] && cp "$DOWNLOAD" "$2"
	shift
done
STUB
printf '#!/bin/bash\n[ "$(head -c 2 "$1")" = PK ] && echo "$1: Zip archive data" || echo "$1: ASCII text"\n' > "$tmp/bin/file"
chmod +x "$tmp/bin/"*

# usage: check <name> <expected exit code> <version that must be installed, or "none"> <version that must be asked for,
#   or "none"> <lines the output must hold, "" for any> <zip the download gives> <lines of _build_dependencies.sh>
#   [arguments and NAME=value settings for the script]
check() {
	local name=$1 expected=$2 installed=$3 asked=$4 text=$5 zip=$6 deps=$7 got have=none log=none said=yes line args=() env=()
	shift 7
	for arg in "$@"; do
		if [[ $arg == *=* ]]; then env+=("$arg"); else args+=("$arg"); fi
	done
	rm -rf "${tmp:?}/home" "$tmp/log"
	mkdir "$tmp/home"
	printf '%s\n' "$deps" > "$tmp/repo/_build_dependencies.sh"
	(cd "$tmp/repo" && env -u BYOND_MAJOR -u BYOND_MINOR -u BYOND_SHA256 -u I386_DEPS_PID PATH="$tmp/bin:$PATH" HOME="$tmp/home" \
		LOG="$tmp/log" DOWNLOAD="$tmp/$zip" "${env[@]}" bash tools/ci/install_byond.sh ${args[@]+"${args[@]}"}) > "$tmp/out" 2>&1
	got=$?
	[ -f "$tmp/home/BYOND/byond/bin/byondsetup" ] && have=$(cat "$tmp/home/BYOND/version.txt")
	# A refused download must not even be unpacked.
	[ "$installed" = none ] && [ -n "$(find "$tmp/home" -mindepth 2 ! -name byond.zip)" ] && have=unpacked
	if [ -f "$tmp/log" ]; then
		log=$(grep -oE -- "http://www\.byond\.com/download/build/[0-9]+/[0-9.]+_byond_linux\.zip" "$tmp/log" | sed -E 's#.*/([0-9]+)/([0-9.]+)_byond_linux\.zip#\1/\2#')
	fi
	while IFS= read -r line; do
		grep -qF -- "$line" "$tmp/out" || said="no: $line"
	done <<< "$text"
	if [ "$got" = "$expected" ] && [ "$have" = "$installed" ] && [ "$log" = "$asked" ] && [ "$said" = yes ]; then
		echo "ok: $name"
	else
		echo "FAIL: $name: exit $got (expected $expected), installed $have (expected $installed), asked for $log (expected $asked), output as expected: $said"
		cat "$tmp/out"
		failures=$((failures + 1))
	fi
}

stable="export STABLE_BYOND_MAJOR=1 STABLE_BYOND_MINOR=2"
beta="export BETA_BYOND_MAJOR=3 BETA_BYOND_MINOR=4"
wrong=${sum//[0-9]/0}

check "the stable version is installed" 0 1.2 1/1.2 "" good.zip "$stable STABLE_BYOND_SHA256=$sum" STABLE
check "the beta version is checked against its own checksum" 0 3.4 3/3.4 "" good.zip "$stable STABLE_BYOND_SHA256=$wrong
$beta BETA_BYOND_SHA256=$sum" BETA
check "the version the workflow chose is installed" 0 5.6 5/5.6 "" good.zip "" BYOND_MAJOR=5 BYOND_MINOR=6 BYOND_SHA256="$sum"
check "a changed download is refused" 1 none 1/1.2 "expected SHA-256 $sum
downloaded       $bad_sum" bad.zip "$stable STABLE_BYOND_SHA256=$sum" STABLE
check "an answer that is no zip is refused and gives GitHub no commands" 1 none 1/1.2 "| an error page^M::error::planted
| ::add-mask::planted" page.zip "$stable STABLE_BYOND_SHA256=$sum" STABLE
check "a stable version without a checksum is not downloaded" 1 none none "has no SHA-256 for BYOND 1.2" good.zip "$stable" STABLE
check "a beta version without a checksum is not downloaded" 1 none none "has no SHA-256 for BYOND 3.4" good.zip "$stable STABLE_BYOND_SHA256=$sum
$beta" BETA
check "the workflow's version with an empty checksum is not downloaded" 1 none none "has no SHA-256 for BYOND 5.6" good.zip "" BYOND_MAJOR=5 BYOND_MINOR=6 BYOND_SHA256=
check "the workflow's version without a checksum is not downloaded" 1 none none "has no SHA-256 for BYOND 5.6" good.zip "" BYOND_MAJOR=5 BYOND_MINOR=6

# The file that this repo builds with.
if (source "$ci/../../_build_dependencies.sh" && [[ $STABLE_BYOND_SHA256 =~ ^[0-9a-f]{64}$ ]] &&
	{ [ -z "${BETA_BYOND_MINOR:-}" ] || [[ ${BETA_BYOND_SHA256:-} =~ ^[0-9a-f]{64}$ ]]; }); then
	echo "ok: every version in _build_dependencies.sh has a checksum"
else
	echo "FAIL: a version in _build_dependencies.sh has no SHA-256 (64 lower-case hex digits)"
	failures=$((failures + 1))
fi

[ "$failures" = 0 ] || exit 1
