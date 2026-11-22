#!/usr/bin/env bash
# Run one non-interactive Codex turn for claudex.
#
#   codex-run.sh --check
#   codex-run.sh review <prompt-file> <out-file> [repo-dir]   # read-only sandbox
#   codex-run.sh build  <prompt-file> <out-file> [repo-dir]   # workspace-write sandbox
#
# Writes Codex's final message to <out-file>.
# Exit: 0 ok, 2 usage error, 3 codex not installed, other = codex failed.
set -euo pipefail

CODEX_BIN="${CODEX_BIN:-codex}"

usage() {
  sed -n '2,9p' "$0" | sed 's/^# \{0,1\}//' >&2
  exit 2
}

if ! command -v "$CODEX_BIN" >/dev/null 2>&1; then
  echo "claudex: codex CLI not found (install: npm install -g @openai/codex && codex login)" >&2
  exit 3
fi

[ $# -ge 1 ] || usage

if [ "$1" = "--check" ]; then
  "$CODEX_BIN" --version 2>/dev/null || echo "codex (version unknown)"
  exit 0
fi

[ $# -ge 3 ] && [ $# -le 4 ] || usage

role="$1"; prompt_file="$2"; out_file="$3"; repo="${4:-$PWD}"

case "$role" in
  review) sandbox="read-only" ;;
  build)  sandbox="workspace-write" ;;
  *) echo "claudex: role must be 'review' or 'build', got '$role'" >&2; exit 2 ;;
esac

[ -f "$prompt_file" ] || { echo "claudex: prompt file not found: $prompt_file" >&2; exit 2; }
[ -d "$repo" ] || { echo "claudex: repo dir not found: $repo" >&2; exit 2; }
mkdir -p "$(dirname "$out_file")"

# Prompt goes in on stdin ("-") so long prompts and special characters are safe.
"$CODEX_BIN" exec \
  --sandbox "$sandbox" \
  --cd "$repo" \
  --skip-git-repo-check \
  --output-last-message "$out_file" \
  - < "$prompt_file"

if [ ! -s "$out_file" ]; then
  echo "claudex: codex finished but wrote no final message to $out_file" >&2
  exit 4
fi
