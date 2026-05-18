#!/usr/bin/env bash
# Vendor a built-in Zed language's config + queries so this extension can
# shadow it and contribute a tasks.json. Run from extension root.
#
# Usage:
#   scripts/vendor-language.sh <upstream-name> <Zed-Language-Name>
#
# Example:
#   scripts/vendor-language.sh bash Bash
#   scripts/vendor-language.sh go   Go
#   scripts/vendor-language.sh rust Rust
#
# The first arg is the directory under crates/grammars/src/ in zed-industries/zed.
# The second arg is the display name used in Zed's LanguageRegistry (capitalized).

set -euo pipefail

if [[ $# -ne 2 ]]; then
  echo "Usage: $0 <upstream-name> <Zed-Language-Name>" >&2
  exit 2
fi

upstream="$1"
display="$2"
base="https://raw.githubusercontent.com/zed-industries/zed/main/crates/grammars/src/${upstream}"
dest="languages/${display}"

mkdir -p "${dest}"

# Pull whatever's there. Files vary per language.
candidates=(
  config.toml
  brackets.scm
  debugger.scm
  highlights.scm
  indents.scm
  injections.scm
  outline.scm
  overrides.scm
  redactions.scm
  runnables.scm
  semantic_token_rules.json
  textobjects.scm
)

for f in "${candidates[@]}"; do
  if curl -sfL "${base}/${f}" -o "${dest}/${f}"; then
    echo "vendored ${dest}/${f}"
  else
    rm -f "${dest}/${f}"
  fi
done

# Reminder for the human: add this language to extension.toml `languages = [...]`
# and drop a tasks.json next to the vendored files.
echo
echo "Done. Next:"
echo "  1. Add \"${dest}\" to the 'languages' array in extension.toml"
echo "  2. Create ${dest}/tasks.json with a 'Run current file' entry"
