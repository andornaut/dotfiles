---
name: gog
description: Sync dotfiles with the gog dotfiles manager. Invoke whenever the user prompts with exactly "gog", or asks to add/apply dotfiles, run gog git commands, or sync dotfiles across hosts.
context: fork
agent: general-purpose
---

# gog - Dotfiles Manager

[gog](https://github.com/andornaut/gog) manages dotfiles by symlinking files from
`~/.local/share/gog/<repository>/root/$HOME/` to the home directory.

## Commands

```bash
gog add <path>          # move a file into the repository and symlink it back
gog apply               # link a repository's contents to the filesystem
gog repository ls       # name the repositories
gog git status          # run any git command inside a repository
gog git commit -m "message"
gog git push
```

Always reach the repository through `gog git`, never through git directly. Commands
use the default repository unless given `-r <repository>`.

## Workflow

**CRITICAL:** when the user prompts with exactly "gog" (no other context), that is the
instruction to sync, and you MUST follow every step below. It authorizes only syncing,
committing and pushing. At any other time, commit or push only when asked.

1. Check status with `gog git status`.
2. If there are changes: `gog git add -A`, commit with a message describing them, then
   `gog git push`. If there are none, say so and carry on to step 3 regardless.
3. Sync every host. List them with the script below, which reads the ansible-ctrl
   inventory; never hard-code one here:

   ```bash
   ~/.agents/skills/gog/list-hosts.sh
   ```

   It prints the address to use, because an inventory alias may not resolve over SSH, and
   leaves out the routers, which run no gog.

   - `local` is this machine: run the loop directly, without SSH.
   - `ssh` is every other host. Desktops may be offline, so tolerate failure with
     `ssh -o BatchMode=yes -o ConnectTimeout=<n>` and report which hosts synced and which
     were skipped.
   - Do NOT run `gogstart` or `gog git start` over SSH. `git start` includes `git push`,
     which fails on a host without push access, and `gogstart` is not defined in a
     non-interactive shell. Run pull and apply directly:

     ```bash
     ssh <host> 'for r in $(gog repository ls); do gog -r "$r" git pull -q --autostash && gog -r "$r" apply; done'
     ```

   - CLEANUP (added 2026-12-22): remove this step once every host has `~/.agents/skills`
     as a link. A real folder there blocks the link, so on each host where it is one, run
     this between the pull and the apply. It deletes only links into gog repositories and
     folders left empty. If the folder remains, report what it holds.

     ```bash
     [ -L ~/.agents/skills ] || {
       find ~/.agents/skills -type l -lname "*/.local/share/gog/*" -delete
       find ~/.agents/skills -depth -type d -empty -delete
     }
     find ~/.claude/skills -maxdepth 1 -xtype l -lname "*/.local/share/gog/*" -delete
     ```

## Asking the user

A decision is asked with a tool call, which opens a question (ask, prompt or modal) that the
user answers. A question written in a reply does not count. Call the tool of your harness:

| Harness      | Question tool                                     |
| ------------ | ------------------------------------------------- |
| Claude Code  | `AskUserQuestion`                                 |
| Codex        | `request_user_input`                              |
| Mistral Vibe | `ask_user_question`                               |
| Pi Roam      | `pi__things__workspace__ask`, called in code mode |

In Pi Roam the tool is not in the top-level tool list. Run this in `codemode`, one call per
decision, with 2 to 10 choices:

```js
await tools.pi__things__workspace__ask({ question, choices, why });
```

It returns a receipt at once, and the answer arrives later as a message. The receipt is not an
answer: wait for the answer before acting on the decision.

Give two to four options with the recommendation first. Only when no question tool is available,
end the reply with the question under **Decision required**.

In a subagent, never ask the user. Finish independent work, then return each question to the
parent agent with your recommendation and options, and tell it to ask the user with its question tool.

## Repository layout

- Repositories live at `~/.local/share/gog/<repository>/`.
- Inside one, linked files live under `root/`, where the home directory is the literal
  directory name `$HOME`, unexpanded.

## Editing managed files

- Adding or removing managed files and modifying `gog` itself
  (`~/src/github.com/andornaut/gog/`) require explicit instructions.
- Edit a managed dotfile in place, with the Edit tool or a shell redirect, then verify
  the symlink with `ls -l`. Never use `sed -i`: it replaces the `~/` symlink with a
  local file, and `gog apply` then fails with `already exists`.

## Keeping the global skills in sync

A global skill is written once and read by every tool. The files live in the
repository's top-level `skills/<name>/`. `~/.agents/skills`, which Codex and other
harnesses read, is a link to that whole directory, because Codex ignores a `SKILL.md`
that is itself a link. `~/.claude/skills/<name>` is a link to one skill, for Claude Code.
To add a skill, write it in place, then link it inside the repository and apply:

```bash
mkdir ~/.agents/skills/<name>    # then write SKILL.md in it
ln -s ../../.agents/skills/<name> ~/.local/share/gog/<repository>/root/\$HOME/.claude/skills/<name>
gog apply
```

A symlink rather than a copy, so a skill cannot say one thing to one tool and
something else to another. A skill missing from either location is silent:
nothing reports a skill that is merely absent. So add both, and when checking,
compare the two listings rather than either one.

## Never commit

The dotfiles repository is public. Nothing that identifies a host, a private path or a
credential belongs in it.

- **Never write a host name** into this file or any other durable file. Read hosts from
  the inventory each time.
- Files matching `*private`, `*.private` or `*.private.*` are gitignored.
- Of `~/.agents`, only `skills` syncs. Of `~/.claude`, only `statusline.sh` and the
  symlinks under `skills/` sync. `CLAUDE.md`, `settings.json`, `settings.local.json`,
  `projects/` and all of `~/.cursor` are gitignored, because they carry permission
  rules, MCP configs, transcripts and memory.
