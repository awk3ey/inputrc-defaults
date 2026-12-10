# shellcheck shell=bash
# Helper functions shared by install.sh and the test scripts.

INPUTRC_NAME=".inputrc"

repo_root() {
  cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd
}

profile_file() {
  printf '%s/config/inputrc.yml\n' "$(repo_root)"
}

profile_list() {
  local file
  file="$(profile_file)"
  if [ ! -f "$file" ]; then
    return 1
  fi
  awk '/^profiles:/ { inside = 1; next }
       inside && /^  [a-z0-9-]+:/ { gsub(/[: ]/, "", $0); print }
       inside && /^[a-z]/ { inside = 0 }' "$file"
}

profile_exists() {
  local wanted="$1"
  local name
  while IFS= read -r name; do
    if [ "$name" = "$wanted" ]; then
      return 0
    fi
  done < <(profile_list)
  return 1
}

backup_target() {
  local target="$1"
  local stamp backup
  if [ ! -f "$target" ]; then
    return 0
  fi
  stamp="$(date -u +%Y%m%dT%H%M%S)"
  backup="${target}.bak.${stamp}"
  cp -p "$target" "$backup"
  printf '%s\n' "$backup"
}

install_inputrc() {
  local source="$1"
  local target="$2"
  local dry_run="${3:-0}"
  if [ "$dry_run" -eq 1 ]; then
    printf 'would write %s\n' "$target"
    return 0
  fi
  mkdir -p "$(dirname "$target")"
  cp "$source" "$target"
  printf 'wrote %s\n' "$target"
}

inputrc_status() {
  local target="${1:-$HOME/$INPUTRC_NAME}"
  if [ -f "$target" ]; then
    printf 'present %s\n' "$target"
    return 0
  fi
  printf 'missing %s\n' "$target"
  return 1
}
