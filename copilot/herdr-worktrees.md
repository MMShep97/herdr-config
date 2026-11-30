## Worktrees and Herdr

- Use a separate git worktree for each independent repository change, including changes intended for a local review or pull request. Reuse the task's worktree for follow-up work, run task commands from it, and include its path in the handoff so I can open it in Herdr.
- Right after creating or switching to a task's worktree, when `HC_TERMINAL_ID` is set, run `hc label "$HC_TERMINAL_ID" herdr.worktree=<absolute worktree path>` so Herdr's Changes panel shows that worktree for this tab.
