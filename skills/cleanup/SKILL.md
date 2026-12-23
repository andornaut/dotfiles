---
name: cleanup
description: Retire confirmed dead ends and spent temporary resources during authorized work, including orphaned, spent, hung or stalled processes, containers and MCP servers. Use also for scoped cleanup and read-only audits of repository leftovers and agent-owned resources.
---

# Cleanup

Delete confirmed dead ends and spent temporary material at the first safe boundary during the task. A switch away from an approach, an accepted handoff or a completed check can be that boundary. Apply the same rule to old leftovers within the requested cleanup scope. Respect the authorized roots, resource classes and exclusions. An audit or estimate is read-only.

## Decide what can go

Use the task outcome or the owner's decision to establish that an item has served its purpose. Verify ownership, release and current consumers. An agent can release its own scratch as soon as it has finished using it. For another owner's material, use an existing release or closure that covers the item. Ask the owner only when disposition or a dependency is unresolved. A failed lookup, resource age or an empty queue gives no clearance.

In a shared workspace, resolve owners from its registry or roster. Send one scoped request per unresolved owner over its existing channel, and track delivery separately from the owner's confirmation.

Remove abandoned branches, worktrees and drafts, along with spent temporary tests, archives, backup refs, builds, traces, screenshots and proof copies. For example, when an approach is superseded, delete its obsolete uncommitted tests as soon as ownership and consumer checks are clear. A dirty checkout, unique bytes, a historical proof link or possible future reuse alone gives no reason to retain them. Discard confirmed dead ends directly, without a stash, salvage branch or commit, patch, fresh backup, copied proof or search for an exact published equivalent.

Preserve active work, unresolved decisions and holds, authoritative records, runtime and recovery data, and resources a named consumer still needs. In a mixed checkout, remove only the verified obsolete items. If an item's ownership or use remains unclear, leave it with the specific open question and continue independent cleanup.

## Check processes, containers and MCP servers

Every cleanup covers system resources as well as files. List background shells and commands, processes, containers and their volumes, networks and images, MCP servers, workers and subagents, test and build runs, and CI or deployment watches. Include those left by earlier sessions, matching each to its owner by parent process, working directory, labels and mounts.

Stop and remove what is no longer necessary:

- Orphaned: the session, job or process that launched it has exited and nothing else uses it. This includes MCP servers and their containers. No owner release is needed.
- Spent: its work is done, such as a finished test container, a watch on a closed run or a server started for one check.
- Hung, stalled or broken: a task running for more than 2 hours, or visibly failing, whose output and CPU time stay unchanged across two checks a few minutes apart, that crash loops, or that waits on a prompt, lock or event that will not arrive. An idle server waiting for requests is not stalled.
- Duplicate: a second copy serving the same owner where only one is connected.
- Unused images: a locally built image that no container uses and whose checkout, worktree or task is gone, or that a newer build has replaced. Check images tagged by a hash of the checkout path are spent once no existing checkout hashes to the tag. Count tags as well as image IDs, and remove every spent tag, since one image can carry many.

Keep services that have a current consumer or run by design, such as delivery runners, live sessions and their connected MCP servers. Age or idleness alone gives no clearance.

A `keep` label only exempts an image from the scheduled prune. It does not show that the image is in use, so apply the same checks to labelled images. Put the label only on an image that later work reuses and that is costly to rebuild, on the final stage that needs it, because stages built from a labelled stage inherit it. When a build leaves an image per worktree or run, fix its labels or tags in the project that owns it. Remove a worktree's check image together with the worktree.

Act directly on your own resources and on orphans. For a live owner's resource, send the owner its ID, runtime and evidence, and leave it running unless an existing release covers it. Save the logs of a stalled or broken task to your scratch and record the cause before stopping it. Report what you stopped, what still runs and why, with the expected finish of work in progress.

## Verify and remove

- Match each candidate to its exact path, ref or resource ID. Check the relevant work, jobs, sessions and mounts for consumers, including paused jobs and registered role checkouts. Respect filesystem boundaries, symlinks, nested repositories and live resources. Keep credentials and private directories opaque. Use privileged operations only with explicit authorization through the existing broker.
- For Git, use the repository's common directory and `git worktree list --porcelain` to identify the checkout, branch, HEAD and lock. Account for staged, unstaged, untracked and ignored contents before removing a checkout. A missing checkout warrants checking its mount and administrative state. Verify the surviving ref or required files when removal depends on a claim that work shipped. Verify the required restore point when retiring a redundant recovery copy. Keep a bundle or archive only for unique recovery, a live dependency or required evidence, recording its owner, reason and expiry.
- Immediately before deletion, recheck identity, disposition and consumers. Use the resource's normal scoped removal command. For a confirmed abandoned local branch, verify its tip and release from every worktree, then delete it even if unmerged. Respect worktree locks. Avoid bulk pruning and broad forced removals. Remote ref changes require explicit authority for each ref.
- Read back the affected inventory to verify removal and any required survivor. Report what was removed, once per owner, with exact IDs and proof references; mark unavailable scope as pending, and identify the owner and next action for unresolved items. Keep a compact outcome reference in an existing record when it helps a handoff or explains a decision.

For a requested inventory or space estimate, include hidden and ignored project leftovers, nested repositories and linked worktrees within scope. Identify inaccessible areas. Count allocated storage once across overlapping paths and hard links. Report candidate estimates separately from verified removals.
