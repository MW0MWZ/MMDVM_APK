#!/bin/sh
# build-results.sh OUT_DIR ARTIFACT_DIR...
#
# Each build job writes build-results.txt into its artifact, one line per
# package it was asked to build:
#
#   <package> ok|fail <pins>
#
# A package is good only when every job built it, from the same pins.
# Writes OUT_DIR/good ("<package> <pins>" lines) and OUT_DIR/bad (package
# names). Fails when a job left no results.
set -eu

out=${1:?output directory}
shift
mkdir -p "$out"
: >"$out/all"

for dir in "$@"; do
	if [ ! -f "$dir/build-results.txt" ]; then
		echo "Error: $dir has no build-results.txt" >&2
		exit 1
	fi
	cat "$dir/build-results.txt" >>"$out/all"
done

jobs=$#
awk -v jobs="$jobs" '
	{ seen[$1]++; if ($2 != "ok") fail[$1] = 1; if (!($1 in pins)) pins[$1] = $3; else if (pins[$1] != $3) fail[$1] = 1 }
	END {
		for (p in seen) {
			if (fail[p] || seen[p] != jobs) print p > (out "/bad")
			else print p, pins[p] > (out "/good")
		}
	}' out="$out" "$out/all"
touch "$out/good" "$out/bad"
sort -o "$out/good" "$out/good"
sort -o "$out/bad" "$out/bad"
rm -f "$out/all"
