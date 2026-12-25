---
name: workspace-status
description: Report the status of the current project's work as one table, covering what is live, what ships next, what is being built or tested, what is planned, and what waits for the user's decision. Invoke whenever the user types "workspace status", "app status" or "/workspace-status", or asks what is live, what is in progress, what comes next or where things stand. Not for a list of this session's subagents; use subagent-status.
---

# workspace-status - Status table of a project's work

Report only. Do not start, stop, message, merge, push or deploy anything, and do not take
messages: read an inbox only in a mode that leaves them unread.

The scope is the project of the working directory, or the one the user names.

## Gather

Use the sources that exist and skip the rest. The project's `AGENTS.md` gives the exact
commands of its kits.

| Question                       | Source                                                                                                                                                                                  |
| ------------------------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| What is live?                  | Delivery Kit `status APP`: last push, CI, deployment, next delivery. Without it, the last successful deployment or release (`gh run list`, `gh release list`), or the published version |
| What ships next?               | Commits on the default branch that are not in the live version: `git log --oneline LIVE..main`, after `git fetch`                                                                       |
| What is being built or tested? | This conversation, the session's subagents and background tasks, `git worktree list`, and branches with commits that are not on the default branch                                      |
| What is planned?               | Coordination Kit `work list`, else the project's roadmap or open issues                                                                                                                 |
| What waits for the user?       | Questions in this conversation without an answer, and Coordination Kit `status`                                                                                                         |

- Read each state now. An earlier message in the conversation says what was true then.
- A branch or worktree proves only that work exists. Name its state from its latest report or
  commit, and call it "unknown" when neither says.
- A lookup that fails is "unknown", never "nothing".
- Merge the same work from several sources into one row.

## Report

One table, in this order of states: waiting for you, live, ships next, in progress, planned.

| Work                | State              | Next step                        |
| ------------------- | ------------------ | -------------------------------- |
| New boss weapons    | Waiting for you    | Choose the fire rate             |
| Longer second quest | Live since 5:00 PM |                                  |
| Faster map          | Ships next         | Leaves at 7:00 PM                |
| Boss escorts        | In progress        | Test fights, then the full check |

- **Work:** what the user gets, in plain words. No commit hash, branch, worktree or agent name.
- **State:** one of the five states, with a time if a source gives it.
- **Next step:** what happens next and when, or what is in the way. Give a time only if a
  source gives it. Leave it empty when nothing follows.
- **Live:** only what shipped today or in the latest delivery.
- **Planned:** at most five rows, then the number of the rest.

After the table, at most three short lines: failed checks or deployments, sources that could
not be read, and the decision the user is asked for. If nothing is in progress or waiting,
say so in one line above the table.
