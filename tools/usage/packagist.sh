#!/bin/bash
# Monthly downloads of a Packagist package.
# Usage: packagist.sh <vendor/package>
# Prints one whole number to stdout, or fails with a message on stderr.
set -euo pipefail
[ $# -ge 1 ] || { echo "usage: $(basename "$0") <vendor/package>" >&2; exit 2; }
n=$(curl -sfL --retry 3 --retry-delay 10 --retry-all-errors "https://packagist.org/packages/$1/stats.json" | jq -r '.downloads.monthly // empty')
case "$n" in
    ''|*[!0-9]*) echo "$(basename "$0"): no number for $*" >&2; exit 1 ;;
esac
echo "$n"
