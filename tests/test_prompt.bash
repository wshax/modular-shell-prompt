#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=/dev/null
source "${ROOT}/prompt.bash"

failures=0
check_equal() {
  local name="$1"
  local expected="$2"
  local actual="$3"
  if [[ "${actual}" != "${expected}" ]]; then
    printf 'FAIL %s\nexpected: %q\nactual:   %q\n' "${name}" "${expected}" "${actual}"
    failures=$((failures + 1))
  fi
}

check_equal "status zero" "" "$(__prompt_segment_status 0)"
check_equal "status code" "exit 7" "$(__prompt_segment_status 7)"
check_equal "join skips empty" "a b" "$(__prompt_join "a" "" "b")"
check_equal "join keeps one" "a" "$(__prompt_join "" "a" "")"

tmp="$(mktemp -d)"
trap 'rm -rf "${tmp}"' EXIT

if command -v git >/dev/null 2>&1; then
  (
    cd "${tmp}"
    git init -q
    branch="$(__prompt_segment_git)"
    if [[ -z "${branch}" ]]; then
      printf 'FAIL git branch is empty\n'
      exit 1
    fi
    printf 'scratch\n' > scratch.txt
    dirty_branch="$(__prompt_segment_git)"
    case "${dirty_branch}" in
      *"*") ;;
      *)
        printf 'FAIL git dirty marker missing: %s\n' "${dirty_branch}"
        exit 1
        ;;
    esac
  ) || failures=$((failures + 1))
fi

if [[ "${failures}" -ne 0 ]]; then
  printf '%s test(s) failed\n' "${failures}"
  exit 1
fi
printf 'prompt tests passed\n'
