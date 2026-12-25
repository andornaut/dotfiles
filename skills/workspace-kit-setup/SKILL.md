---
name: workspace-kit-setup
description: Set up a workspace with Workspace Kit, or add to one. Use when the user wants agents such as Claude Code, Codex, Vibe or Pi to work on one or more projects in tmux sessions, wants to start a new project that way, or wants to add a project, a role or a harness to an existing workspace or upgrade its kits. Not for daily use, which `workspace-kit help` covers.
---

# Set up a workspace

Lead the user from their projects to running agent sessions. The kit's commands do the work. Your part is
to look, ask little, run them and explain the result in plain words.

- **App**: a project, which is a Git repository.
- **Crew**: one role in an app, such as `review`. An app has one crew unless the user wants several roles.
- **Session**: one agent of a crew, in its own tmux window.
- **Workspace root**: the repository that holds the configuration of all its apps.

Ask each question, also for the confirmation, with a call of your harness's question tool. A question
written in a reply does not open one:

- Claude Code: `AskUserQuestion`
- Codex: `request_user_input`
- Mistral Vibe: `ask_user_question`
- Pi Roam: in `codemode`, run `await tools.pi__things__workspace__ask({ question, choices, why })` once
  for each question, with 2 to 10 choices. It returns a receipt. The answer arrives later as a message:
  wait for it.

Ask in the reply only if none is available. In a subagent, return the questions to the parent agent instead.

## 1. Look

Find out yourself what the machine can tell. Change nothing yet.

- Tools: Node.js 24.24 or later, npm, Git, tmux and `flock`. If one is missing, say how to install it on
  this system and stop until it is there.
- Harnesses on `PATH`: `claude`, `codex`, `vibe`, `pi` and `pi-roam`.
- An existing workspace: a `coordination-kit.json` and a `workspace-kit.json` in the working directory or
  a folder beside it. If there is one, run `npx --no-install workspace-kit check --root .` and
  `npx --no-install workspace-kit status --root .` in it, and use it unless the user wants another.
  If `status` lists a session as `blocked`, settle that with the user before you add anything.
  To upgrade its kits, go to [Upgrade](#upgrade).
- Projects: the working directory, the Git repositories beside it, and what the user named.

If the user has one project and wants no tmux sessions, use only
[Coordination Kit](https://github.com/andornaut/coordination-kit#readme) and stop here.

## 2. Ask

Ask only what is still open, at most four questions at once, each with a recommended answer:

| Question                                                                              | Recommend                                                                     |
| ------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------- |
| Which projects? Existing folders, or a new one and its name                           | The project in the working directory                                          |
| One agent for each project, or several roles? Which ones?                             | One agent. Roles suit work that differs in kind, such as `build` and `review` |
| Which harness?                                                                        | The one that you run in                                                       |
| Which permission mode? `auto` asks the user before risky actions. `bypass` never asks | `auto`                                                                        |

In an existing workspace, ask only about what is added.

**Root.** For one project, the project itself is the root. For several, use a repository of its own beside
them, such as `games-workspace`. If the user expects more projects later, recommend that from the start.

## 3. Confirm

Show one short summary: the root, each project with its roles, the harness and permission mode, new
folders and repositories, and that you commit the files that the setup writes. Wait for the user's yes. It
covers steps 4 and 5, but not folder trust or a remote repository.

## 4. Set up

1. For each new project or root, create the folder, run `git init -b main`, add a `README.md` with one line
   on its purpose, and commit it.
2. In the root, run `init` with each project. Use `--app .` when the project is the root:

   ```sh
   npx --yes --legacy-peer-deps \
     https://github.com/andornaut/workspace-kit/releases/download/v12.0.0/workspace-kit-12.0.0.tgz \
     init --app ../ada --app ../archie
   ```

   In a workspace that already has the kits, use `npx --no-install workspace-kit init` with the same options
   instead. The command with the URL also upgrades older kits, and refuses that while sessions run.

   Leave a project with several roles out of that command. Run `init` once for it alone, with each role as
   `--crew`. If the kits are not installed in the root yet, use the `npx` command with the URL above. The
   first role is the default, which gets the messages that name only the project:

   ```sh
   npx --no-install workspace-kit init --app ../ada --crew build --crew review
   ```

   The same command adds a role to a project that is already there. If it had one crew, that crew is then
   called `main`.

3. Write the instructions of each new crew in the file that `init` lists, `docs/crews/CREW.md` of the
   project: what the crew does, what it leaves to others, and to whom it hands its work. Five to ten lines,
   from what the user told you.
4. For `bypass`, add `"mode": "bypass"` to `workspace-kit.json`. It applies to Claude, Codex and Vibe.
   Pi and Pi Roam always run without prompts.
5. Commit the files under "Changed files" and your edits, each in its own repository. Commit nothing else,
   and do not push.

Never write `coordination-kit.json` or a kit's files by hand when a command does it.

`remote-missing` is no obstacle: sessions start without a Git remote, which only publishing needs. Offer to
create one, and do so only if the user agrees and says whether it is private. For `branch-unresolved`, run
the command that the message names. Fix any other problem before you go on. Its message names the fix.

## 5. Start

1. Vibe and Pi Roam need a setup of their own first. For Vibe, add its
   [identity hooks](https://github.com/andornaut/workspace-kit/blob/main/docs/guides/operations.md#configure-vibes-identity-hooks)
   to the user's `hooks.toml`, once the user agrees. For Pi Roam, follow
   [its setup](https://github.com/andornaut/workspace-kit/blob/main/docs/guides/operations.md#set-up-pi-roam).
   The user signs in to the model provider on its page.
2. Run the `start` command that `init` printed under "Next" for the chosen harness.
3. On `directory-not-trusted`, ask the user whether they trust the listed folders with any skills and
   plugins in them. Only if they agree, run the command that the message prints. Never answer a trust
   prompt in a pane yourself.
4. In the root, run `npx --no-install workspace-kit status --root .` and
   `npx --no-install workspace-kit check --root .`, and report any problem as it is.

## 6. Hand over

Tell the user, with the real names:

- how to open the sessions, with the commands that `start` printed under "Next"; `Ctrl-b n` goes to the
  next window. Pi Roam sessions are on its page instead;
- that they now work in those sessions, and can simply tell an agent what they want, also to pass
  something on to another crew;
- these commands, run in the root:

| Command                                     | Use                                              |
| ------------------------------------------- | ------------------------------------------------ |
| `npx --no-install workspace-kit status`     | See what runs and what waits for an answer       |
| `npx --no-install workspace-kit start`      | Bring every session back, such as after a reboot |
| `npx --no-install workspace-kit stop --all` | Stop everything; conversations are kept          |

Add that this skill also adds a project, a role or a harness later, and upgrades the kits. Offer
[Delivery Kit](https://github.com/andornaut/delivery-kit#readme) only if the user asked for scheduled or
checked delivery.

## Upgrade

For newer kits in an existing workspace:

1. Read the notes of each
   [release](https://github.com/andornaut/workspace-kit/releases) after the installed one, and tell the user
   which configuration changes they need.
2. The upgrade ends every running session, also yours if it belongs to this workspace. In that case, give the
   user the commands below to run in a terminal instead. Otherwise ask for the user's yes.
3. In the root, stop the workspace, run the `init` of the new release, and start again:

   ```sh
   npx --no-install workspace-kit stop --all --root .
   npx --yes --legacy-peer-deps \
     https://github.com/andornaut/workspace-kit/releases/download/v12.0.0/workspace-kit-12.0.0.tgz \
     init --root .
   npx --no-install workspace-kit start --root .
   ```

   Make the configuration changes of the release notes after `init` and before `start`, because the
   installed release has to read the configuration until `init` replaces it. `init` changes no settings and leaves
   Delivery Kit alone, so it fails when the release needs a newer one. If it refuses or fails, report the reason as it is.

4. Commit the files under "Changed files", and check as in the last step of [Start](#5-start).
