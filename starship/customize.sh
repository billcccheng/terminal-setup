#!/usr/bin/env bash
# Apply my tweaks to a starship.toml generated from the tokyo-night preset:
#   1. show the Python virtualenv segment after $php
#   2. keep the prompt character on the same line (drop the "\n" before $character)
#   3. append the extra module settings in custom.toml
# Usage: customize.sh <starship.toml>
set -euo pipefail

file="$1"
dir="$(cd "$(dirname "$0")" && pwd)"

perl -0pi -e 's/^\$php\\\n/\$php\\\n\$python\\\n/m; s/\\n\$character"""/\$character"""/' "$file"
cat "$dir/custom.toml" >> "$file"

# Warn if the preset changed and an edit no longer applies.
grep -q '^\$python\\$' "$file" || echo "warning: could not add \$python to the starship format" >&2
grep -q '\\n\$character' "$file" && echo "warning: could not move \$character onto the same line" >&2
exit 0
