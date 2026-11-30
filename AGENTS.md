# AGENTS.md

Instructions for coding agents working in this repo. The person (MMShep97) keeps their Herdr desktop app customizations here so they can be reinstalled on any computer.

## Repo map

| Path | What it is | Installed to |
|---|---|---|
| `herdr-app/mods/tab-changes/` | Changes panel that follows the focused tab's worktree (clone of Herdr's shipped `changes` mod) | `~/.config/herdr-app/mods/tab-changes/` |
| `herdr-app/AGENTS.local.md` | Notes for agents editing Herdr on that machine | block in `~/.config/herdr-app/AGENTS.local.md` |
| `copilot/herdr-worktrees.md` | Worktree + `hc label` rules for coding agents | block in `~/.copilot/copilot-instructions.md` |
| `install.sh` | Idempotent installer: copies the mod, clones/patches the `my-main` layout, upserts the marker blocks, runs `herdr-app check`, switches the layout | |

The layout is not stored here. `install.sh` clones Herdr's current shipped `main` layout as `my-main` and points the block with id `changes` at `tab-changes`, so it keeps up with Herdr's layout changes.

## Install

1. Confirm `herdr-app`, `hc` and `python3` are on PATH and the Herdr app is open (`herdr-app status` succeeds). If Herdr isn't installed, stop and tell the person.
2. Run `./install.sh` from the repo root and report its output. It's safe to re-run.
3. If it fails because the `main` layout has no block with id `changes`, Herdr changed its layout. Read `~/.config/herdr-app/AGENTS.md`, find the new Changes panel block in `layouts/main.json`, and update the patch step in `install.sh`.

## Making changes

This repo is the source of truth. Never edit only the installed copies.

1. Read `~/.config/herdr-app/AGENTS.md` first. It is Herdr's own guide to mods, layouts, commands and the `herdr` module, rewritten on each Herdr start, so it matches the installed version. The type files `~/.config/herdr-app/herdr.d.ts` and `gpui-kit.d.ts` are the API truth.
2. Edit files here, then run `./install.sh`. Herdr hot-reloads mods within a second.
3. `herdr-app check ~/.config/herdr-app/mods/tab-changes` must pass, and `herdr-app status` must show `"errors": []`.
4. Verify behavior in the running app (see "Testing" below), not just the check.
5. Commit with Conventional Commits (`feat:`, `fix:`, `docs:` ...) and push. `gh`'s git credential helper only serves the active `gh` account, which may be a work account. Before the first push from a fresh clone, give it a repo-local helper that uses MMShep97's token:

   ```sh
   git config --local --replace-all credential.https://github.com.helper ''
   git config --local --add credential.https://github.com.helper '!f() { test "$1" = get && echo username=MMShep97 && echo "password=$(gh auth token --user MMShep97)"; }; f'
   ```

   For other `gh` calls against this repo, prefix them with `GH_TOKEN=$(gh auth token --user MMShep97)`.

Rules:
- Shipped Herdr layouts and mods are read-only (Herdr replaces them on start). Customize clones: `herdr-app do mod.clone '{"name":"<mod>","as":"<new>"}'`, and point `my-main` at the clone from `install.sh`.
- A new customization gets its own folder under `herdr-app/mods/`, an install step in `install.sh` and a row in the repo map above. Keep `install.sh` idempotent.
- Text added to files the person also edits (`copilot-instructions.md`, `AGENTS.local.md`) goes through `upsert_block` with its own marker tag, never a plain append.
- Don't commit Herdr-generated files (`jsconfig.json`, `*.d.ts`).
- Update `README.md` when behavior visible to the person changes.

## Testing

Don't take the person's focus or open panels on them. They are usually working in Herdr while you change it.

- Headless: `HERDR_APP_HOME=$(mktemp -d)/app` with a copy of `layouts/main.json` saved as `layouts/my-main.json` exercises `install.sh` without touching the live config. Point `COPILOT_INSTRUCTIONS` at a temp file too.
- Live label detection: make a scratch repo and worktree under `/tmp`, run `hc label <terminal> herdr.worktree=/tmp/<worktree>` on a terminal in the focused tab (`herdr-app status` → `agent`), and confirm the panel switches. To read mod state without UI, temporarily add `import * as fs from "fs/promises"` and write JSON to a hidden file under `~/.config/herdr-app/` from the mod's timer (`writeTextFile` is compare-and-swap and only writes once). Remove the probe and the label afterwards.
- `herdr-app shot /tmp/shot.png` captures the window if the person has the panel open.

## How `tab-changes` finds the worktree

`tabWorktree()` in `main.js` collects the focused tab's terminals (`panes()` with `tab === focused().tab`, plus their sub-agents via `terminals()[].parent`). It returns the `herdr.worktree` label of the focused terminal, or else the first labelled one. `~` is expanded. The 500 ms timer re-reads the location, so a new label shows within about a second. Everything else (git status, diff, commit box) is the shipped `changes` mod unchanged.
