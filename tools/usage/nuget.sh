#!/bin/bash
# All-time downloads of a NuGet package.
# Usage: nuget.sh <package-id>
# Prints one whole number to stdout, or fails with a message on stderr.
set -euo pipefail
[ $# -ge 1 ] || { echo "usage: $(basename "$0") <package-id>" >&2; exit 2; }
n=$(curl -sfL "https://azuresearch-usnc.nuget.org/query?q=packageid:$1&prerelease=true" | jq -r '.data[0].totalDownloads // empty')
case "$n" in
    ''|*[!0-9]*) echo "$(basename "$0"): no number for $*" >&2; exit 1 ;;
esac
echo "$n"
