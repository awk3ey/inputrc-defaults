#!/usr/bin/env bash
# Install the bundled .inputrc into a user account.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/bindings.sh
. "${ROOT}/lib/bindings.sh"

TARGET="${HOME}/.inputrc"
DRY_RUN=0
FORCE=0

usage() {
  cat <<'EOF'
usage: install.sh [options]

  --target PATH   destination file (default: $HOME/.inputrc)
  --dry-run       print planned actions, change nothing
  --force         replace an existing file after backing it up
  -h, --help      show this message
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --target)
      if [ "$#" -lt 2 ]; then
        printf 'missing value for --target\n' >&2
        exit 2
      fi
      TARGET="$2"
      shift 2
      ;;
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    --force)
      FORCE=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      printf 'unknown option: %s\n' "$1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

SOURCE="${ROOT}/.inputrc"
if [ ! -f "$SOURCE" ]; then
  printf 'missing %s\n' "$SOURCE" >&2
  exit 1
fi

if [ "$DRY_RUN" -eq 1 ]; then
  printf 'source: %s\n' "$SOURCE"
  printf 'target: %s\n' "$TARGET"
  if [ -f "$TARGET" ]; then
    printf 'would back up %s\n' "$TARGET"
  fi
  install_inputrc "$SOURCE" "$TARGET" 1
  exit 0
fi

if [ -f "$TARGET" ] && [ "$FORCE" -eq 1 ]; then
  backup="$(backup_target "$TARGET")"
  if [ -n "$backup" ]; then
    printf 'backup: %s\n' "$backup"
  fi
fi

install_inputrc "$SOURCE" "$TARGET" 0
printf 'reload with: bind -f %s\n' "$TARGET"
