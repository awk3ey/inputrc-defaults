#!/usr/bin/env bash
# Verify that a forced install keeps a timestamped backup.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

target="${tmp}/.inputrc"
bash "${ROOT}/install.sh" --target "$target" >/dev/null
bash "${ROOT}/install.sh" --force --target "$target" >/dev/null

count="$(find "$tmp" -maxdepth 1 -name '.inputrc.bak.*' | wc -l)"
if [ "$count" -lt 1 ]; then
  printf 'expected a backup file\n' >&2
  exit 1
fi

printf 'backup check passed\n'
