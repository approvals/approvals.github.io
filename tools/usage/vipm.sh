#!/bin/bash
# All-time installs of a VIPM (LabVIEW) package, read from its installs badge.
# Usage: vipm.sh <package>
# Prints one whole number to stdout, or fails with a message on stderr.
set -euo pipefail
[ $# -ge 1 ] || { echo "usage: $(basename "$0") <package>" >&2; exit 2; }
n=$(curl -sfL --retry 3 --retry-delay 10 --retry-all-errors "https://www.vipm.io/package/$1/badge.svg?metric=installs" | grep -o '<text[^>]*>[0-9,]*</text>' | tail -1 | sed 's/<[^>]*>//g; s/,//g')
case "$n" in
    ''|*[!0-9]*) echo "$(basename "$0"): no number for $*" >&2; exit 1 ;;
esac
echo "$n"
