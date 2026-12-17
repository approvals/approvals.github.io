#!/bin/bash
# Downloads of a pub.dev package over the last 30 days.
# Usage: pubdev.sh <package>
# Prints one whole number to stdout, or fails with a message on stderr.
set -euo pipefail
[ $# -ge 1 ] || { echo "usage: $(basename "$0") <package>" >&2; exit 2; }
n=$(curl -sfL --retry 3 --retry-delay 10 --retry-all-errors "https://pub.dev/api/packages/$1/score" | jq -r '.downloadCount30Days // empty')
case "$n" in
    ''|*[!0-9]*) echo "$(basename "$0"): no number for $*" >&2; exit 1 ;;
esac
echo "$n"
