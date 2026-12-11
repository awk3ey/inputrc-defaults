#!/usr/bin/env bash
# Syntax and content checks for the inputrc defaults.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=lib/bindings.sh
. "${ROOT}/lib/bindings.sh"

FAILURES=0

pass() {
  printf 'ok   %s\n' "$1"
}

fail() {
  printf 'fail %s\n' "$1"
  FAILURES=$((FAILURES + 1))
}

syntax_check() {
  local script="$1"
  if bash -n "$script"; then
    pass "syntax $(basename "$script")"
  else
    fail "syntax $(basename "$script")"
  fi
}

syntax_check "${ROOT}/install.sh"
syntax_check "${ROOT}/lib/bindings.sh"
syntax_check "${ROOT}/tests/check.sh"

if grep -q 'history-search-backward' "${ROOT}/.inputrc"; then
  pass 'history search binding'
else
  fail 'history search binding'
fi

if grep -q 'history-search-forward' "${ROOT}/.inputrc"; then
  pass 'forward search binding'
else
  fail 'forward search binding'
fi

if grep -q '^default_profile: history-search$' "${ROOT}/config/inputrc.yml"; then
  pass 'yaml default profile'
else
  fail 'yaml default profile'
fi

names="$(profile_list || true)"
if [ "$names" = "history-search
vi-lite" ]; then
  pass 'yaml profile list'
else
  fail 'yaml profile list'
fi

if profile_exists history-search; then
  pass 'profile lookup hit'
else
  fail 'profile lookup hit'
fi

if profile_exists missing-profile; then
  fail 'profile lookup miss'
else
  pass 'profile lookup miss'
fi

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

out="$(bash "${ROOT}/install.sh" --dry-run --target "${tmp}/.inputrc")"
if printf '%s' "$out" | grep -q 'would write'; then
  pass 'dry run output'
else
  fail 'dry run output'
fi

if [ -e "${tmp}/.inputrc" ]; then
  fail 'dry run writes nothing'
else
  pass 'dry run writes nothing'
fi

bash "${ROOT}/install.sh" --target "${tmp}/.inputrc" >/dev/null
if [ -f "${tmp}/.inputrc" ]; then
  pass 'install writes target'
else
  fail 'install writes target'
fi

if inputrc_status "${tmp}/.inputrc" >/dev/null; then
  pass 'status reports present'
else
  fail 'status reports present'
fi

if [ "$FAILURES" -ne 0 ]; then
  printf '%s checks failed\n' "$FAILURES" >&2
  exit 1
fi

printf 'all checks passed\n'
