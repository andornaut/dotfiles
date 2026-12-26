# Run procedure

Shared by `improve-all`, `improve-product`, `improve-structure`, `improve-code`, `improve-tests`,
`improve-comments`, `improve-docs` and `prompt`. Each skill adds its own scope rules, split,
decisions, constraints, method, checks and report.

## Roles

- **The main agent leads.** It sets the scope, tells the user, delegates, checks the
  combined result and asks the user. It does not do the review itself, and edits only a few mechanical lines.
- **Sub-agents do the work.** Each reviews its slice, applies the clear fixes and returns
  the rest. A sub-agent never prompts the user and never widens its slice.
- **A stage lead** runs one skill inside `improve-all`. It is a sub-agent that does steps 2 to 5
  for its stage: it splits the work, checks the combined result and returns one merged result with
  the decisions to the main agent. In its stage it does what the skill assigns to the main agent,
  except prompting the user. The main agent still checks the project before the next stage, and
  sends the user's answers back to the lead to apply.
- An agent already running as a sub-agent when it loads a skill takes the sub-agent role, unless
  it was started as a stage lead.
- If sub-agents are unavailable, the main agent does the work and says so. A stage lead that cannot
  start sub-agents does its stage itself and says so.

## Scope

Arguments: `[changes | project | PATH...]`.

A scope the user names always wins over Git status. Plain words count as the argument:

| The user says                                                | Argument  |
| ------------------------------------------------------------ | --------- |
| "full project", "whole project", "everything", "full review" | `project` |
| "my changes", "the diff"                                     | `changes` |
| A file or directory                                          | `PATH`    |

| Argument  | Checkout            | Scope                                                           |
| --------- | ------------------- | --------------------------------------------------------------- |
| None      | Uncommitted changes | `changes`                                                       |
| None      | Clean               | `project`                                                       |
| `changes` | Uncommitted changes | Staged, unstaged and nonignored untracked files as they are now |
| `changes` | Clean               | Nothing: say so and stop                                        |
| `project` | Either              | Every file in the project, uncommitted changes included         |
| `PATH...` | Either              | Those files and directories                                     |

- If the scope holds nothing the skill works on, say so, offer `project` and stop.
- Check Git status at the checkout root. If it fails, say so and stop.
- A `project` or `PATH` run over a checkout with uncommitted changes says so in its opening
  line, and the protections for uncommitted work in the steps still apply.
- Skip ignored, generated, vendored and binary files. Read anything else needed for
  context, and edit outside the scope only where a change in scope requires it.

## Steps

1. **Tell the user** before starting, in one line: the skill, the scope and why, the file
   count. For example: "improve-docs: uncommitted changes (4 files). Say `project` for the
   whole project."
2. **Delegate** by the size of the work and how much of it can run in parallel. Use one sub-agent
   for a small scope or one whose parts depend on each other, and one per independent slice for a
   larger scope, sized so that each is worth its own agent. Run them in parallel, within the
   limits that the user and the harness set, counting the agents of every level. Give each the paths of this file and the skill, its exact files,
   the applicable global and project instructions, and relevant decisions from the
   conversation. Give edit workers disjoint files.
3. **Sort every finding.** Apply it only when every row holds. Otherwise return it as a
   decision.

   | Apply when                                                                                             | Decision when                                               |
   | ------------------------------------------------------------------------------------------------------ | ----------------------------------------------------------- |
   | The problem is real and verified                                                                       | It rests on a premise you cannot verify                     |
   | One fix is clearly right                                                                               | Reasonable fixes lead to different outcomes, or it is taste |
   | It is within the scope and the skill's purpose                                                         | It widens either                                            |
   | It is easy to reverse                                                                                  | It is destructive, or deletes uncommitted work              |
   | It leaves public interfaces, schemas, config defaults, data formats, dependencies and deployment alone | It changes any of them                                      |
   | Its checks pass                                                                                        | Its checks fail                                             |

   The skill's **Decisions** bullet adds to this table and wins where the two differ.

   Settle a decision without the user when one option is clearly better and easy to reverse:
   apply it if it is within the scope, or leave the code as it is if that is the
   recommendation. Report each one with its reason. Ask only about a decision that
   destroys data or uncommitted work, exposes sensitive data, breaks a public interface or stored data format, changes
   a running service or publishes a package version, or whose options are close and depend on the
   user's preference. Never ask again about something the user approved or answered.

   A recorded decision is settled: an entry in a section named Decisions, Deliberately not
   built, Accepted rough edges, Deferred or similar in `AGENTS.md`, `README.md` or `docs/`.
   Raise one only with new evidence that the record did not weigh, as a decision that names
   the entry. Treat remembered decisions as leads and verify them against current records.

   To undo a failed fix, restore the content from just before it, never the last commit,
   so uncommitted work survives.

4. **Return** what was applied, the checks run, what could not be verified, the decisions
   settled without the user, and each remaining decision ready to ask: the question in plain words, its evidence, a recommendation and two
   to four options.
5. **Check the combined result.** The main agent reviews the full diff against the starting
   state, including untracked files, and runs the project's checks. Never stage or commit
   during the run, and leave unrelated work alone. After it, commit and push as the user's instructions
   say, without asking. Without such instructions, leave the changes uncommitted and say so.
6. **Ask.** The main agent merges duplicate decisions, settles those that step 3 does not
   leave to the user, and asks the user each remaining one, as
   `~/.agents/skills/asking-the-user.md` says. A sub-agent applies the chosen options, and the
   main agent repeats the checks.
7. **Report** the scope, changes or findings, decisions settled without the user, checks run, and anything unresolved or not
   verified, plus what the skill's own Report section asks for.
