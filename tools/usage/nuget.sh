#!/bin/bash
# Downloads of a NuGet package over the last 30 days. NuGet only publishes an all-time total, so this uses the
# weekly totals kept by NuGet Trends (nugettrends.com): the last four weeks, scaled to 30 days.
# Usage: nuget.sh <package-id>
# Prints one whole number to stdout, or fails with a message on stderr.
set -euo pipefail
[ $# -ge 1 ] || { echo "usage: $(basename "$0") <package-id>" >&2; exit 2; }
n=$(curl -sfL --retry 3 --retry-delay 10 --retry-all-errors "https://www.nugettrends.com/api/package/history/$1?months=3" \
    | jq -r '[.downloads[] | select(.count != null)] | if length >= 5 then ((.[-1].count - .[-5].count) * 30 / 28 | floor) else empty end')
case "$n" in
    ''|*[!0-9]*) echo "$(basename "$0"): no number for $*" >&2; exit 1 ;;
esac
echo "$n"
