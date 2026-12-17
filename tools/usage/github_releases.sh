#!/bin/bash
# All-time downloads of all release assets of a GitHub repo.
# Usage: github_releases.sh <owner/repo>
# Prints one whole number to stdout, or fails with a message on stderr.
set -euo pipefail
[ $# -ge 1 ] || { echo "usage: $(basename "$0") <owner/repo>" >&2; exit 2; }
n=$(gh api --paginate "repos/$1/releases?per_page=100" --jq '.[].assets[].download_count' | awk '{s += $1} END {print s + 0}')
case "$n" in
    ''|*[!0-9]*) echo "$(basename "$0"): no number for $*" >&2; exit 1 ;;
esac
echo "$n"
