# herdr-config

My customizations for the [Herdr](https://herdr.dev) desktop app, plus the Copilot instructions they depend on.

## What's here

**Changes panel follows the current tab's worktree.** Herdr's Changes panel (top right) normally shows the focused pane's folder, which is the main checkout when an agent works in a git worktree, because agents never `cd` their own terminal. Here the panel shows the worktree the current tab's agent is working in:

1. The Copilot instructions tell every agent to run `hc label "$HC_TERMINAL_ID" herdr.worktree=<path>` right after creating a worktree.
2. The `tab-changes` mod (a clone of Herdr's `changes` mod) reads that label from any terminal in the focused tab and shows that worktree's diff. With no label it falls back to the stock behavior.
3. A header line shows **tab worktree** or **pane folder**, the branch and the path.

You don't need to create worktree spaces in the Spaces sidebar.

## Set up a new computer

Prerequisites: Herdr installed and opened once, `gh` logged in to `MMShep97`, `python3`.

Paste this into a coding agent (Copilot CLI, Claude Code, ...):

```text
Set up my Herdr customizations: clone https://github.com/MMShep97/herdr-config to
~/repos/personal/herdr-config (or pull if it exists), read its AGENTS.md, then follow
"Install" there and report what changed.
```

Or by hand:

```sh
GH_TOKEN=$(gh auth token --user MMShep97) gh repo clone MMShep97/herdr-config ~/repos/personal/herdr-config
~/repos/personal/herdr-config/install.sh
```

`install.sh` is safe to re-run. It copies the mod, clones Herdr's `main` layout as `my-main` if needed and points its Changes block at `tab-changes`. It then adds marker-delimited blocks to `~/.copilot/copilot-instructions.md` and `~/.config/herdr-app/AGENTS.local.md`, and finally checks the mod and switches Herdr to `my-main`.

## Change something

Paste into an agent, replacing the last line:

```text
In ~/repos/personal/herdr-config, read AGENTS.md and follow "Making changes" to:
<describe the change, e.g. "show the worktree's ahead/behind count in the Changes header">
```

## Undo

- Switch layouts with `ctrl-shift-l` (or delete `~/.config/herdr-app/layouts/my-main.json`).
- Delete `~/.config/herdr-app/mods/tab-changes`.
- Remove the `<!-- herdr-config:... -->` blocks from `~/.copilot/copilot-instructions.md` and `~/.config/herdr-app/AGENTS.local.md`.
