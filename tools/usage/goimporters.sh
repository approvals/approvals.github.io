#!/bin/bash
# Known modules importing a Go module, scraped from pkg.go.dev.
# Usage: goimporters.sh <module-path>
# Prints one whole number to stdout, or fails with a message on stderr.
set -euo pipefail
[ $# -ge 1 ] || { echo "usage: $(basename "$0") <module-path>" >&2; exit 2; }
n=$(curl -sfL --retry 3 --retry-delay 10 --retry-all-errors "https://pkg.go.dev/$1?tab=importedby" | tr -s ' \n' ' ' | grep -o 'Known importing modules:</strong> [0-9,]*' | head -1 | sed 's/.*> //; s/,//g')
case "$n" in
    ''|*[!0-9]*) echo "$(basename "$0"): no number for $*" >&2; exit 1 ;;
esac
echo "$n"
