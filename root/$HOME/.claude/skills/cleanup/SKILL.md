---
name: cleanup
description: Retire confirmed dead ends and spent temporary resources during authorized work, and find tasks running over 2 hours that may be stalled or broken. Use also for scoped cleanup and read-only audits of repository leftovers and agent-owned resources.
---

# Cleanup

Delete confirmed dead ends and spent temporary material at the first safe boundary during the task. A switch away from an approach, an accepted handoff or a completed check can be that boundary. Apply the same rule to old leftovers within the requested cleanup scope. Respect the authorized roots, resource classes and exclusions. An audit or estimate is read-only.

## Decide what can go

Use the task outcome or the owner's decision to establish that an item has served its purpose. Verify ownership, release and current consumers. An agent can release its own scratch as soon as it has finished using it. For another owner's material, use an existing release or closure that covers the item. Ask the owner only when disposition or a dependency is unresolved. A failed lookup, resource age or an empty queue gives no clearance.

In a shared workspace, resolve owners from its registry or roster. Send one scoped request per unresolved owner over its existing channel, and track delivery separately from the owner's confirmation.

Remove abandoned branches, worktrees and drafts, along with spent temporary tests, archives, backup refs, builds, traces, screenshots and proof copies. For example, when an approach is superseded, delete its obsolete uncommitted tests as soon as ownership and consumer checks are clear. A dirty checkout, unique bytes, a historical proof link or possible future reuse alone gives no reason to retain them. Discard confirmed dead ends directly, without a stash, salvage branch or commit, patch, fresh backup, copied proof or search for an exact published equivalent.

Preserve active work, unresolved decisions and holds, authoritative records, runtime and recovery data, and resources a named consumer still needs. In a mixed checkout, remove only the verified obsolete items. If an item's ownership or use remains unclear, leave it with the specific open question and continue independent cleanup.

## Check long-running tasks

A task that has been running for more than 2 hours is long-running. Find every long-running task in scope: background shells and commands, containers, workers and subagents, test and build runs, and CI or deployment watches. Skip services that run by design, such as delivery runners, MCP servers and live sessions.

For each one, decide whether it is still making progress. Compare its output, log size or CPU time between two checks a few minutes apart, and look for errors, crash loops, waits on a prompt or lock, and work it reports as done. A task is stalled when its output and CPU time stay unchanged across those checks. It is broken when it is failing, looping or waiting on something that will not arrive.

Stop your own stalled or broken tasks after saving their logs to your scratch, and record the cause. For another owner's task, send the owner its ID, runtime, evidence and the log location, and leave it running unless an existing release covers it. Report each long-running task that is still progressing, with its expected finish if known.

## Verify and remove

- Match each candidate to its exact path, ref or resource ID. Check the relevant work, jobs, sessions and mounts for consumers, including paused jobs and registered role checkouts. Respect filesystem boundaries, symlinks, nested repositories and live resources. Keep credentials and private directories opaque. Use privileged operations only with explicit authorization through the existing broker.
- For Git, use the repository's common directory and `git worktree list --porcelain` to identify the checkout, branch, HEAD and lock. Account for staged, unstaged, untracked and ignored contents before removing a checkout. A missing checkout warrants checking its mount and administrative state. Verify the surviving ref or required files when removal depends on a claim that work shipped. Verify the required restore point when retiring a redundant recovery copy. Keep a bundle or archive only for unique recovery, a live dependency or required evidence, recording its owner, reason and expiry.
- Immediately before deletion, recheck identity, disposition and consumers. Use the resource's normal scoped removal command. For a confirmed abandoned local branch, verify its tip and release from every worktree, then delete it even if unmerged. Respect worktree locks. Avoid bulk pruning and broad forced removals. Remote ref changes require explicit authority for each ref.
- Read back the affected inventory to verify removal and any required survivor. Report what was removed, once per owner, with exact IDs and proof references; mark unavailable scope as pending, and identify the owner and next action for unresolved items. Keep a compact outcome reference in an existing record when it helps a handoff or explains a decision.

For a requested inventory or space estimate, include hidden and ignored project leftovers, nested repositories and linked worktrees within scope. Identify inaccessible areas. Count allocated storage once across overlapping paths and hard links. Report candidate estimates separately from verified removals.
