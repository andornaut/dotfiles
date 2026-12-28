---
name: coordination-kit
description: Use Coordination Kit, the command through which agent sessions (Claude Code, Codex, Vibe, Pi, Pi Roam) on this machine exchange messages, share work and run in tmux. Use when the user wants to message, ask or hand something to another agent, project, role or workspace, see what agents run or work on, or start, stop, restart or move sessions. Also use to set up the kit, add a project, a role or a harness to a workspace, bring in a project of another workspace, or upgrade the kit.
---

# Coordination Kit

`coordination-kit` is on `PATH`. `coordination-kit help` lists the commands, and `--help` after a command explains it.
If the kit gave you startup instructions, use the exact command in them instead.

## Set up, add or upgrade

Read <https://raw.githubusercontent.com/andornaut/coordination-kit/main/skills/coordination-kit-setup/SKILL.md>
in full and follow it. If it cannot be read, say so and stop.

## Find the workspace

A workspace is a folder with a `coordination-kit.json`, which lists its projects. In a workspace or the checkout of one of its
projects, the commands find it. From elsewhere, a command that names a project finds its workspace; for the others, name
the folder with `--root PATH`. To find all of them:

```sh
ls ~/src/github.com/*/*/coordination-kit.json
```

`coordination-kit --root PATH status` shows its sessions, questions, messages and work, and `session list` its addresses:
`PROJECT`, or `PROJECT/ROLE` in a project with several roles.

## Send a message

```sh
coordination-kit msg send --to ADDRESS --body TEXT
```

- `ADDRESS` can be in any workspace of this machine.
- It goes to the lead of the role. Add `--harness HARNESS` for the role's session on that harness.
- The kit adds the sender. If you have no role, say in the text who you are and what you need: nobody can reply to you.
- For an answer, or to take work, you need a role: `coordination-kit session join ADDRESS` in that workspace. Join only
  when the user wants you to work there.
- Message an agent only when it has to act or decide.

Start, stop, restart or move sessions only when the user asks for it.
