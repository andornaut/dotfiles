---
name: improve-all
description: Run the full improvement pass over a software project or its current changes. Runs improve-product to simplify the product and its user experience, reviews what no other improve-* skill covers (failure paths, safety and operation), then runs improve-structure, improve-code, improve-tests, improve-comments and improve-docs over the same scope, applies the non-controversial fixes, and settles or asks the rest. Invoke only when the user prompts with exactly "improve all" or explicitly asks for every improvement at once. Not for a bare "improve" or "improvements", or a general request to improve something; ask which area they mean and use that improve-* skill alone.
argument-hint: "[changes | project | PATH...]"
---

# Improve all

Simplify the product, review how the project fails, guards against harm and operates, then run every other `improve-*` skill over the same scope as one run. Apply the clear fixes and settle or ask the rest as `run.md` says. For one area only, use that skill alone.

## Run

Read `~/.agents/skills/improve-all/run.md` first and follow it. If it is missing, say so and stop.

Run the stages in order. Each starts once the preceding stage's edits pass the project's checks
(step 5 of `run.md`), so no two stages edit the same files at once.

| #   | Stage             | Works from                                           | Why here                                                                                      |
| --- | ----------------- | ---------------------------------------------------- | --------------------------------------------------------------------------------------------- |
| 1   | Product           | `improve-product/SKILL.md`                           | Later stages should not improve what is about to be removed                                   |
| 2   | Review            | Method in this file                                  | Its fixes change behavior that later stages must preserve                                     |
| 3   | Structure         | `improve-structure/SKILL.md`                         | Moves files before anything edits inside them                                                 |
| 4   | Code              | `improve-code/SKILL.md`                              | Needs the final module boundaries                                                             |
| 5   | Tests             | `improve-tests/SKILL.md`                             | Tests the final code                                                                          |
| 6   | Comments and docs | `improve-comments/SKILL.md`, `improve-docs/SKILL.md` | They describe the result. Run them in parallel, comments on source files and docs on the rest |

- **Scope:** the main agent resolves the scope once and names the stages in its one line to the
  user. Every stage gets that scope as explicit paths, plus files an earlier stage created or
  moved out of it, and does not resolve it again from Git status. A stage with nothing in scope
  is skipped and reported, without the offer of `project`, and the run continues.
- **Split** the run by skill: one stage lead for each sibling skill and one for the review, started
  when its stage starts. Each lead reads its `SKILL.md` under `~/.agents/skills/`, or this file for
  the review, and `run.md`, takes the stage lead role, and splits its stage further by that skill's
  Split. No lead needs to invoke a skill. The two leads of stage 6 share the limit on parallel
  sub-agents.
- **Split the review** by pass, or by subsystem for a large project. Passes overlap in files, so
  those sub-agents only review. The review lead merges and ranks the findings, then gives the
  clear fixes to sub-agents with disjoint files.
- **Decisions:** in the review, return any new abstraction, cross-file rename or restructuring.
  A review finding that a later stage owns goes to that stage with its evidence, not into a
  review fix. One that stage 1 owns is returned as a decision.
  Collect the decisions of every stage, merge duplicates and ask them together after stage 6.
  Ask earlier only for a decision that a later stage cannot start without, before that stage.
  The product decisions left to the user are asked at the end of stage 1, and the approved changes applied
  before stage 2, so they need no repeat.
- **After the answers.** Apply the chosen options. Then repeat once, in order, the stages that
  follow the stage each answer belongs to, limited to the files the answers changed, and apply
  the clear fixes. Report a new decision from that repeat as open. Do not repeat again.

## Method

The review covers what no sibling skill does. The product's ease of use, layout, code, tests,
comments and docs belong to the other stages.

### 1. Orient

Read the project's entry points, applicable instructions, current design documents and relevant
past decisions. Use broader files as context for concrete findings in the selected scope.

Judge against these principles, and cite the one a finding violates.

| Principle                        | Means                                                                                                                                                                   |
| -------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Fail loudly and early            | Validate once, at the boundary that owns the input. Anything unrecognized is reported, never ignored. An error names the input and the cause.                           |
| Absence is not ignorance         | An empty result and a failed lookup are distinct outcomes. A zero or "nothing found" that could mean "could not ask" is a defect.                                       |
| Streams and exit codes           | stdout holds only what a caller consumes; everything else goes to stderr. A wrapped command's exit status is never masked.                                              |
| Guard only real harm             | Defend against data loss, privilege and secret leaks. Weigh what an agent or operator would do by mistake above a determined adversary or an unlikely race.             |
| Safe defaults                    | The default is the safe choice; a dangerous one is opt-in, explicit, and says what it will do. Boolean flags default to false and name what they add.                   |
| Set and forget                   | Prefer a rule that never needs editing over a precise one that goes stale. Temporary code is a plain constant marked `CLEANUP (added YYYY-MM-DD)`, never self-clearing. |
| No polling for what is delivered | Block on the event, not a timer.                                                                                                                                        |
| Consistent with sibling projects | A deviation from the user's other repositories without a written reason is a finding, even when it works.                                                               |

### 2. Review

Apply the relevant passes independently. Each finding includes location, evidence, principle and
smallest fix.

#### Failure and error paths

For each entry point, what happens on bad input, conflicting flags, a missing file, a missing
permission, a dependency down, an interrupted run. Is the message actionable? Is partial state
left behind? Is anything silently ignored? Can a failed lookup read as an empty result? Does
anything write to stdout that a caller would not consume? Grep for swallowed errors (`_ =`,
`|| true`, bare `except`, `.ok()`, empty `catch`).

#### Safety

Destructive operations, privilege boundaries, secret handling, file permissions, defaults,
trust of input, shell and path injection, temp files, symlink following. For each:
is the harm real, and is the guard proportionate? Flag both missing guards and
guards against harm that cannot happen.

#### Operation

Install, upgrade, uninstall, config location, state and log files, services,
permissions on disk, and what `status` or `doctor` style commands tell the operator. Does CI
run the same check command as a local run?

### 3. Synthesize

Re-read the findings as the project's author defending the code:

| Drop a finding when                            | Keep it when                                                               |
| ---------------------------------------------- | -------------------------------------------------------------------------- |
| A recorded decision covers it                  | New evidence the record did not weigh                                      |
| It is taste, not a principle from the table    | It violates a named principle                                              |
| The fix adds more than it removes              | The fix deletes code, a flag, a concept or a step                          |
| It defends against harm nobody will cause      | The harm is real: data, privilege, secrets                                 |
| It needs a contrived setup to trigger          | A real user or operator can reach the trigger                              |
| A dependency is a patch release behind         | It is end of life or has an advisory                                       |
| You cannot point to a line or a command output | The evidence is concrete, and any external claim is quoted from its source |

Merge duplicates, then rank by how reachable the trigger is and the impact on the
user, then the impact on the maintainer. Check each fix's consequences (every
platform, filesystem and caller; cost in lines) before recommending it.

## Verify

Confirm that every review finding cites evidence and a principle, that every stage ran its own
Verify section, and that the project's checks pass on the combined result.

## Report

One report for the whole run. Keep it under about 1,500 words and link to concrete evidence.

1. **Assessment**: three to six sentences. What the project does well, stated
   specifically, and the one or two themes behind most findings.
2. **Recommendations**, a table ranked most important first:

   | #   | Area | Finding | Principle | Evidence | Fix | Effort | Status |
   | --- | ---- | ------- | --------- | -------- | --- | ------ | ------ |

   These are the review findings. `Evidence` is `path:line` or a command and its output.
   `Effort` is S, M or L. `Status` is `applied`, `ask`, or the stage it was handed to.

3. **Stages**: for each sibling stage, whether it ran or was skipped and why, then what its
   own Report section asks for, in a few lines or one table.
4. **Applied**: changed files grouped by stage, and the checks run with their result.
5. **Decisions required**: one entry per open decision from any stage, with a recommendation
   and two to four options.
6. **Considered and dropped**: one line each for material findings the synthesis withdrew, with
   the reason (usually a recorded decision), so they are not raised again.
7. **Not verified**: anything you could not check (no container harness, a name
   that did not resolve, a path the guard refused).
