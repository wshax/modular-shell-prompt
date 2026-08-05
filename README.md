# modular-shell-prompt

A modular Bash prompt that renders the current directory, git branch, and last exit code. It is sourced from `.bashrc` and refreshed through a `PROMPT_COMMAND` hook.

## Quick start

Clone the repository and source the entry point from `.bashrc`:

    git clone https://github.com/wshax/modular-shell-prompt.git
    printf '\n%s\n' 'source "$HOME/modular-shell-prompt/prompt.bash"' >> "$HOME/.bashrc"
    exec bash

The prompt refreshes before every command. A clean checkout shows the directory and branch:

    ~/code/modular-shell-prompt main $

A failing command adds an exit segment and a dirty worktree adds `*`:

    ~/code/modular-shell-prompt main* $ false
    ~/code/modular-shell-prompt main* exit 1 $

## How it works

`prompt.bash` loads the segment files in `segments/` and registers a single `PROMPT_COMMAND` callback. The callback captures `$?`, asks the git segment for a branch name, and assembles `PS1` from non-empty parts.

No background process or external daemon is involved; each update runs in the current shell.

The git segment reads `git symbolic-ref` first, falling back to a short commit hash for detached HEADs. It appends `*` when `git status --porcelain` returns output. The status segment only renders when the previous command failed.

## Configuration

Set these environment variables before sourcing `prompt.bash`:

| Variable | Default | Purpose |
| --- | --- | --- |
| `PROMPT_SHOW_GIT` | `1` | Set to `0` to hide the git segment. |
| `PROMPT_SHOW_EXIT` | `1` | Set to `0` to hide failed exit codes. |
| `PROMPT_COLOR` | `1` | Set to `0` for plain text prompts. |
| `PROMPT_SEPARATOR` | space | Text placed between rendered segments. |
| `PROMPT_SEGMENT_DIR` | `segments` | Directory containing segment modules. |

Example with plain text and a pipe separator:

    export PROMPT_COLOR=0
    export PROMPT_SEPARATOR=' | '
    source "$HOME/modular-shell-prompt/prompt.bash"

## Project layout

    prompt.bash             entry point and PROMPT_COMMAND hook
    segments/git.bash       branch and dirty-worktree segment
    segments/status.bash    last exit-code segment
    tests/test_prompt.bash  segment and prompt tests

## Development and tests

Run the test suite with Bash:

    bash tests/test_prompt.bash

The tests source the prompt modules directly, check segment output, and create a temporary git repository for the branch marker. No network access is required.

## Limitations and license

The prompt targets Bash 4 and newer. It does not manage virtualenvs, Kubernetes contexts, or other tool-specific segments; add a new file under `segments/` and load it from `prompt.bash` when needed. MIT licensed.
