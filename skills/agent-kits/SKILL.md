---
name: agent-kits
description: Set up Coordination Kit, Workspace Kit or Delivery Kit in a project or workspace that does not have them yet. Use when the user asks for a project that uses Coordination Kit, a workspace that uses Workspace Kit, scheduled delivery with Delivery Kit, or to add a project to a workspace. Not for daily use of an installed kit, whose own help covers it.
---

# Agent kits

Choose the kit, read its README on GitHub, and follow its "Get started" section. The README names the
current release and commands. Use them instead of remembered ones.

| The user wants                                                   | Start at                                               |
| ---------------------------------------------------------------- | ------------------------------------------------------ |
| One project whose agents track work, messages and decisions      | <https://github.com/andornaut/coordination-kit#readme> |
| Several projects run together, with their agent sessions in tmux | <https://github.com/andornaut/workspace-kit#readme>    |
| Scheduled, checked delivery of a project that has the first kit  | <https://github.com/andornaut/delivery-kit#readme>     |

- Run the kit's setup command where it has one. Do not write its files by hand.
- Ask the user which projects belong to a workspace if they have not said.
- Leave folder trust prompts to the user.
- Finish with the kit's own check command and report its result.

## Asking the user

In a subagent, never prompt the user. Finish independent work, then return each question to the
parent agent with your recommendation and options, and tell it to prompt the user.
