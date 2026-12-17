#!/bin/bash
# All-time downloads of a Ruby gem.
# Usage: rubygems.sh <gem>
# Prints one whole number to stdout, or fails with a message on stderr.
set -euo pipefail
[ $# -ge 1 ] || { echo "usage: $(basename "$0") <gem>" >&2; exit 2; }
n=$(curl -sfL "https://rubygems.org/api/v1/gems/$1.json" | jq -r '.downloads // empty')
case "$n" in
    ''|*[!0-9]*) echo "$(basename "$0"): no number for $*" >&2; exit 1 ;;
esac
echo "$n"
