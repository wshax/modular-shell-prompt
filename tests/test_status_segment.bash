#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=/dev/null
source "${ROOT}/prompt.bash"

if [[ "$(__prompt_segment_status 0)" != "" ]]; then
  printf 'zero status should render nothing\n'
  exit 1
fi
if [[ "$(__prompt_segment_status 42)" != "exit 42" ]]; then
  printf 'status 42 should render exit 42\n'
  exit 1
fi
printf 'status segment tests passed\n'
