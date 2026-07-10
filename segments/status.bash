# shellcheck shell=bash
__prompt_segment_status() {
  local code="${1:-0}"
  if [[ "${code}" -eq 0 ]]; then
    return 0
  fi
  printf 'exit %s' "${code}"
}
