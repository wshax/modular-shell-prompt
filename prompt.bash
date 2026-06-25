# shellcheck shell=bash
# Modular Bash prompt. Source this file from .bashrc:
#   source "$HOME/.config/bash-prompt/prompt.bash"
# The PROMPT_COMMAND hook renders git and exit-code segments before each prompt.

__prompt_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)"
PROMPT_ROOT="${PROMPT_ROOT:-${__prompt_dir}}"
unset __prompt_dir
PROMPT_SEGMENT_DIR="${PROMPT_SEGMENT_DIR:-${PROMPT_ROOT}/segments}"
PROMPT_SHOW_GIT="${PROMPT_SHOW_GIT:-1}"
PROMPT_SHOW_EXIT="${PROMPT_SHOW_EXIT:-1}"
PROMPT_COLOR="${PROMPT_COLOR:-1}"
PROMPT_SEPARATOR="${PROMPT_SEPARATOR:- }"

if [[ "${PROMPT_COLOR}" == "1" ]]; then
  __prompt_reset=$'\001\e[0m\002'
  __prompt_dim=$'\001\e[2m\002'
  __prompt_green=$'\001\e[32m\002'
  __prompt_red=$'\001\e[31m\002'
  __prompt_blue=$'\001\e[34m\002'
else
  __prompt_reset=""
  __prompt_dim=""
  __prompt_green=""
  __prompt_red=""
  __prompt_blue=""
fi

__prompt_load_segment() {
  local name="$1"
  local file="${PROMPT_SEGMENT_DIR}/${name}.bash"
  if [[ -r "${file}" ]]; then
    # shellcheck source=/dev/null
    source "${file}"
  fi
}

__prompt_load_segment git
__prompt_load_segment status

__prompt_join() {
  local out=""
  local item
  for item in "$@"; do
    if [[ -n "${item}" ]]; then
      if [[ -n "${out}" ]]; then
        out+="${PROMPT_SEPARATOR}"
      fi
      out+="${item}"
    fi
  done
  printf '%s' "${out}"
}

__prompt_cwd() {
  if [[ -n "${HOME:-}" && "${PWD}" == "${HOME}"* ]]; then
    printf '~%s' "${PWD:${#HOME}}"
  else
    printf '%s' "${PWD}"
  fi
}

__prompt_update() {
  local last_status="${1:-0}"
  local branch=""
  local status_segment=""
  local git_part=""
  local status_part=""
  local cwd_part=""

  if [[ "${PROMPT_SHOW_GIT}" == "1" ]] && declare -F __prompt_segment_git >/dev/null; then
    branch="$(__prompt_segment_git)"
  fi

  if [[ "${PROMPT_SHOW_EXIT}" == "1" && "${last_status}" -ne 0 ]] && declare -F __prompt_segment_status >/dev/null; then
    status_segment="$(__prompt_segment_status "${last_status}")"
  fi

  if [[ -n "${branch}" ]]; then
    git_part="${__prompt_blue}${branch}${__prompt_reset}"
  fi
  if [[ -n "${status_segment}" ]]; then
    status_part="${__prompt_red}${status_segment}${__prompt_reset}"
  fi

  cwd_part="${__prompt_green}$(__prompt_cwd)${__prompt_reset}"
  PS1="$(__prompt_join "${cwd_part}" "${git_part}" "${status_part}")${__prompt_dim}\$${__prompt_reset} "
}

if [[ "${PROMPT_COMMAND:-}" != *"__prompt_update"* ]]; then
  PROMPT_COMMAND='__prompt_update "$?"'
fi
