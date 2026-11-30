## Changes panel follows the tab's worktree

Installed from the `herdr-config` repo (`~/repos/personal/herdr-config`). Make changes there, not here, then run its `install.sh`.

- Layout `my-main` (cloned from `main`) points the right panel's `changes` block at mod `tab-changes` (cloned from `changes`).
- `tab-changes` shows the worktree named by a `herdr.worktree=<path>` label on any terminal in the focused tab (its panes and their sub-agents), preferring the focused terminal. With no label it falls back to the shipped behavior (focused pane's cwd).
- Agents set the label themselves: `hc label "$HC_TERMINAL_ID" herdr.worktree=<abs path>` (rule in `~/.copilot/copilot-instructions.md`). Clear with `herdr.worktree=`.
- The person prefers this over managing worktree spaces in the Spaces sidebar.
