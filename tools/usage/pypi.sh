#!/bin/bash
# Downloads of a PyPI package over the last month (pypistats.org).
# Usage: pypi.sh <package>
# Prints one whole number to stdout, or fails with a message on stderr.
set -euo pipefail
[ $# -ge 1 ] || { echo "usage: $(basename "$0") <package>" >&2; exit 2; }
n=$(curl -sfL --retry 3 --retry-delay 10 --retry-all-errors "https://pypistats.org/api/packages/$1/recent" | jq -r '.data.last_month // empty')
case "$n" in
    ''|*[!0-9]*) echo "$(basename "$0"): no number for $*" >&2; exit 1 ;;
esac
echo "$n"
