#!/bin/bash
# Downloads of a Ruby gem over the last 30 days. RubyGems only publishes an all-time total, so this uses the
# daily totals kept by BestGems (bestgems.org): today's total minus the total 30 days ago.
# Usage: rubygems.sh <gem>
# Prints one whole number to stdout, or fails with a message on stderr.
set -euo pipefail
[ $# -ge 1 ] || { echo "usage: $(basename "$0") <gem>" >&2; exit 2; }
month_ago=$(date -u -d '30 days ago' +%Y-%m-%d 2>/dev/null || date -u -v-30d +%Y-%m-%d)
n=$(curl -sfL --retry 3 --retry-delay 10 --retry-all-errors "https://bestgems.org/api/v1/gems/$1/total_downloads.json" \
    | jq -r --arg d "$month_ago" '(.[0].total_downloads) - ([.[] | select(.date <= $d)][0].total_downloads) // empty')
case "$n" in
    ''|*[!0-9]*) echo "$(basename "$0"): no number for $*" >&2; exit 1 ;;
esac
echo "$n"
