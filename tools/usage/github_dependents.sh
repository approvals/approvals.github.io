#!/bin/bash
# Repositories that depend on a GitHub repo ("Used by"), scraped from its dependents page; GitHub has no API for this.
# A repo that publishes several packages has one count per package; this prints the largest, since adding them
# would count the same users more than once.
# Usage: github_dependents.sh <owner/repo>
# Prints one whole number to stdout, or fails with a message on stderr.
set -euo pipefail
[ $# -ge 1 ] || { echo "usage: $(basename "$0") <owner/repo>" >&2; exit 2; }

url="https://github.com/$1/network/dependents"

count() {
    curl -sfL --retry 3 --retry-delay 10 --retry-all-errors --max-time 60 "$1" | tr -s ' \n' ' ' | grep -o '[0-9][0-9,]* Repositories' | head -1 | sed 's/ Repositories//; s/,//g' || true
}

page=$(curl -sfL --retry 3 --retry-delay 10 --retry-all-errors --max-time 60 "$url")
ids=$(echo "$page" | grep -o 'package_id=[^"&]*' | sort -u | sed 's/package_id=//' || true)

n=""
if [ -z "$ids" ]; then
    n=$(count "$url")
else
    for id in $ids; do
        c=$(count "$url?package_id=$id")
        [ -n "$c" ] || continue
        if [ -z "$n" ] || [ "$c" -gt "$n" ]; then n=$c; fi
    done
fi

case "$n" in
    ''|*[!0-9]*) echo "$(basename "$0"): no number for $*" >&2; exit 1 ;;
esac
echo "$n"
