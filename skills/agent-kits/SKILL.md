---
name: agent-kits
description: Set up Coordination Kit, Workspace Kit or Delivery Kit in a project or workspace that does not have them yet. Use when the user asks for a project that uses Coordination Kit, a workspace that uses Workspace Kit, scheduled delivery with Delivery Kit, or to add a project to a workspace. Not for daily use of an installed kit, whose own help covers it.
---

# Agent kits

Choose the kit, read its README on GitHub, and follow its "Get started" section. The README names the
current release and commands. Use them instead of remembered ones.

| The user wants                                                   | Install                            | Start at                                               |
| ---------------------------------------------------------------- | ---------------------------------- | ------------------------------------------------------ |
| One project whose agents track work, messages and decisions      | Coordination Kit                   | <https://github.com/andornaut/coordination-kit#readme> |
| Several projects run together, with their agent sessions in tmux | Coordination Kit and Workspace Kit | <https://github.com/andornaut/workspace-kit#readme>    |
| Scheduled, checked delivery as well                              | add Delivery Kit to either         | <https://github.com/andornaut/delivery-kit#readme>     |

- Add Delivery Kit only when the user asks for scheduled or checked delivery. A push with Git needs no kit.
- Run the kit's setup command where it has one. Do not write its files by hand.
- Ask the user which projects belong to a workspace if they have not said.
- Leave folder trust prompts to the user.
- Finish with the kit's own check command and report its result.

## Asking the user

In a subagent, never prompt the user. Finish independent work, then return each question to the
parent agent with your recommendation and options, and tell it to prompt the user.
