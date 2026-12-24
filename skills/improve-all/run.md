# Run procedure

Shared by `improve-all`, `improve-structure`, `improve-code`, `improve-tests`, `improve-docs`,
`improve-comments` and `prompt`. Each skill adds its own split, decisions, constraints,
method, checks and report.

## Roles

- **The main agent leads.** It sets the scope, tells the user, delegates, checks the
  combined result and asks the user. It does not do the review or the edits itself.
- **Sub-agents do the work.** Each reviews its slice, applies the clear fixes and returns
  the rest. A sub-agent never prompts the user and never widens its slice.
- An agent already running as a sub-agent when it loads a skill takes the sub-agent role.
  If sub-agents are unavailable, the main agent does the work and says so.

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

- If the scope holds nothing the skill works on, say so, offer `project` and stop. For
  `improve-tests`, the tests that cover changed code count. As a stage of `improve-all`, report
  the stage as skipped instead and let the run continue.
- Check Git status at the checkout root. If it fails, say so and stop.
- A `project` or `PATH` run over a checkout with uncommitted changes says so in its opening
  line, and the protections for uncommitted work in the steps still apply.
- Skip ignored, generated, vendored and binary files. Read anything else needed for
  context, and edit outside the scope only where a change in scope requires it.

## Steps

1. **Tell the user** before starting, in one line: the skill, the scope and why, the file
   count. For example: "improve-docs: uncommitted changes (4 files). Say `project` for the
   whole project."
2. **Delegate** to one sub-agent, or to several in parallel when the scope divides into
   independent slices. Give each the paths of this file and the skill, its exact files,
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

   To undo a failed fix, restore the content from just before it, never the last commit,
   so uncommitted work survives.

4. **Return** what was applied, the checks run, what could not be verified, and each
   decision with its evidence, a recommendation and two to four options.
5. **Check the combined result.** The main agent reviews the full diff against the starting
   state, including untracked files, and runs the project's checks. Never stage or commit
   as part of a skill, and leave unrelated work alone.
6. **Ask.** The main agent merges duplicate decisions and asks the user each one, as
   [Asking the user](#asking-the-user) says. A sub-agent applies the chosen options, and the
   main agent repeats the checks.
7. **Report** the scope, changes or findings, checks run, and anything unresolved or not
   verified, plus what the skill's own Report section asks for.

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
