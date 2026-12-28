---
name: coordination-kit
description: Use or set up Coordination Kit, the command through which agent sessions (Claude Code, Codex, Vibe, Pi, Pi Roam) on this machine exchange messages, share work and run in tmux. Use when the user wants to message, ask or hand something to another agent, project, role or workspace, give a one-off task to an agent in another harness, see what agents run or work on, or start, stop, restart or move sessions. Also use to set up the kit, add a project, a role or a harness to a workspace, bring in a project of another workspace, or upgrade the kit.
---

# Coordination Kit

The kit prints its own guides for agents. Read the one that fits, and follow it:

- `coordination-kit instructions show use`: messages, one-off tasks, status and sessions.
- `coordination-kit instructions show setup`: set up the kit, add to a workspace or upgrade the kit.

Use the first of these commands that you have:

1. The exact command in the startup instructions that the kit gave you.
2. `coordination-kit`, when it is on `PATH`.
3. `npx --no-install coordination-kit`, in a folder with a `coordination-kit.json`.
4. None of them: the kit is not installed. This prints the setup guide of the latest release and installs nothing in the
   project. It needs Node.js 26.15.1 or later with npm:

   ```sh
   tag=$(basename "$(curl -fsSLo /dev/null -w '%{url_effective}' https://github.com/andornaut/coordination-kit/releases/latest)")
   npx --yes --ignore-scripts \
     "https://github.com/andornaut/coordination-kit/releases/download/$tag/coordination-kit-${tag#v}.tgz" \
     instructions show setup
   ```

If a command fails, say so with its error. Do not set up or use the kit without its guide.
