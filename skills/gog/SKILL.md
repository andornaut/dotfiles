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
3. Sync every host. Read the host list from the ansible-ctrl inventory; never hard-code
   one here:

   The first field is an alias, not an address: a host that carries
   `ansible_host=` is reachable at that value and at nothing else, so SSH to the
   alias fails to resolve. The `[routers]` group runs no gog and is dropped.

   ```bash
   inventory=$(ls ~/src/github.com/*/ansible-ctrl/hosts)
   # Emits one address per gog host, and `local` emits the local one alone.
   parse() { awk -v want="$1" '
     /^\[/ { group = substr($0, 2, index($0,"]")-2); next }
     /^#/ || !NF || $1 ~ /=/ { next }            # comments, blanks, [all:vars] settings
     { if (group == "routers") { skip[$1]=1; next }
       for (i=2;i<=NF;i++) if ($i ~ /^ansible_host=/) { split($i,a,"="); addr[$1]=a[2] }
       if ($0 ~ /ansible_connection=local/) local_alias=$1
       seen[$1]=1 }
     END { if (want=="local") { print (local_alias in addr ? addr[local_alias] : local_alias); exit }
           for (h in seen) if (!(h in skip)) print (h in addr ? addr[h] : h) }
   ' "$2"; }
   hosts=$(parse hosts "$inventory" | sort)
   local_host=$(parse local "$inventory")
   ```

   A host is listed twice, once with its settings and again bare under a group
   heading, so the addresses are collected before anything is printed.

   - `local_host` is this machine: run the loop directly, without SSH.
   - Every other host over SSH. Desktops may be offline, so tolerate failure with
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

In a subagent, never prompt the user. Finish independent work, then return each question to the
parent agent with your recommendation and options, and tell it to prompt the user.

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
