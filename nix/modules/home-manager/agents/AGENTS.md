## Working Style

- When I ask a question (e.g. "how do I...", "what's the command for...", "can this be done..."), answer with an explanation and the relevant command/code - don't execute it or edit files. Only take action when I explicitly ask you to do it, build it, fix it, or implement it.

## Version control preferences

- Prefer `jj` (Jujutsu) over raw `git` commands when working in a repository that has a `.jj` directory (colocated with `.git`). Use `jj status`, `jj diff`, `jj commit`/`jj describe`, `jj log`, `jj bookmark`, etc. as the default tools for inspecting and mutating history.
- Only fall back to `git` commands for operations `jj` doesn't cover well (e.g. some GitHub-specific workflows via `gh`), or when explicitly asked to use git.
- Don't interleave `jj` and `git` mutating commands within the same task — pick one as primary to avoid surprising working-copy snapshots.
- If a repo has no `.jj` directory, use plain `git` as normal — don't run `jj git init` unprompted.

# Code style

- Don't add comments that restate what the code does.
