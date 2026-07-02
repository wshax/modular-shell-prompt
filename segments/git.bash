# shellcheck shell=bash
__prompt_segment_git() {
  if ! command -v git >/dev/null 2>&1; then
    return 0
  fi

  local branch
  branch="$(git symbolic-ref --short HEAD 2>/dev/null || true)"
  if [[ -z "${branch}" ]]; then
    branch="$(git rev-parse --short HEAD 2>/dev/null || true)"
  fi
  if [[ -z "${branch}" ]]; then
    return 0
  fi

  local dirty
  dirty="$(git status --porcelain 2>/dev/null || true)"
  if [[ -n "${dirty}" ]]; then
    printf '%s*' "${branch}"
  else
    printf '%s' "${branch}"
  fi
}
