#!/bin/bash
# Downloads of one or more npm packages over the last 30 days, added together.
# Usage: npm.sh <package> [package...]
# Prints one whole number to stdout, or fails with a message on stderr.
set -euo pipefail
[ $# -ge 1 ] || { echo "usage: $(basename "$0") <package> [package...]" >&2; exit 2; }
n=0
for p in "$@"; do
    d=$(curl -sfL --retry 3 --retry-delay 10 --retry-all-errors "https://api.npmjs.org/downloads/point/last-month/$p" | jq -r '.downloads // empty')
    case "$d" in ''|*[!0-9]*) echo "$(basename "$0"): no number for $p" >&2; exit 1 ;; esac
    n=$((n + d))
done
case "$n" in
    ''|*[!0-9]*) echo "$(basename "$0"): no number for $*" >&2; exit 1 ;;
esac
echo "$n"
