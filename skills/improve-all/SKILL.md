---
name: improve-all
description: Run the full improvement pass over a software project or its current changes. Reviews it from a user's and a developer's perspective (first run, command surface, failure paths, safety, operation), then runs improve-structure, improve-code, improve-tests, improve-comments and improve-docs over the same scope, applies the non-controversial fixes, and returns every other recommendation as a decision for the user. Invoke only when the user prompts with exactly "improve all" or explicitly asks for every improvement at once. Not for a bare "improve" or "improvements", or a general request to improve something; ask which area they mean and use that improve-* skill alone.
argument-hint: "[changes | project | PATH...]"
---

# Improve everything

Review the project as its user and operator, then run every `improve-*` skill over the same scope as one run. Apply the clear fixes and ask the user about the rest. For one area only, use that skill alone.

## Run

Read `~/.agents/skills/improve-all/run.md` first and follow it. If it is missing, say so and stop.

### Stages

Run the stages in order. Each starts once the preceding stage's edits pass the project's checks
(step 5 of `run.md`), so no two stages edit the same files at once.

| #   | Stage             | Works from                                           | Why here                                                                                      |
| --- | ----------------- | ---------------------------------------------------- | --------------------------------------------------------------------------------------------- |
| 1   | Review            | Method in this file                                  | Its fixes change behavior that later stages must preserve                                     |
| 2   | Structure         | `improve-structure/SKILL.md`                         | Moves files before anything edits inside them                                                 |
| 3   | Code              | `improve-code/SKILL.md`                              | Needs the final module boundaries                                                             |
| 4   | Tests             | `improve-tests/SKILL.md`                             | Tests the final code                                                                          |
| 5   | Comments and docs | `improve-comments/SKILL.md`, `improve-docs/SKILL.md` | They describe the result. Run them in parallel, comments on source files and docs on the rest |

- **One scope, one announcement.** The main agent resolves the scope once and names the stages
  in its one line to the user. Every stage gets that scope as explicit paths, plus files an
  earlier stage created or moved out of it, and does not resolve it again from Git status.
- **Sibling stages.** Each sub-agent reads the sibling `SKILL.md` under `~/.agents/skills/` and
  `run.md` itself, and follows them in the sub-agent role. The main agent divides the stage by
  that skill's Split. No stage needs to invoke a skill.
- **Hand over.** A review finding that a sibling owns goes to that stage with its evidence,
  not into a review fix.
- **Skip.** A stage with nothing in scope is skipped and reported. The run continues.
- **Split** the review by pass, or by subsystem for a large project. Passes overlap in files, so
  those sub-agents only review. The main agent merges and ranks the findings, then gives the
  clear fixes to sub-agents with disjoint files.
- **Decisions:** in the review, return any new abstraction, cross-file rename or restructuring.
  Collect the decisions of every stage, merge duplicates and ask them together after stage 5.
  Ask earlier only for a decision that a later stage cannot start without, before that stage.
- **After the answers.** Apply the chosen options. Then repeat once, in order, the stages that
  follow the stage each answer belongs to, limited to the files the answers changed, and apply
  the clear fixes. Report a new decision from that repeat as open. Do not repeat again.

## Constraints

- **Do not re-litigate a recorded decision.** Sections named Decisions,
  Deliberately not built, Accepted rough edges, Deferred, or similar in
  `AGENTS.md`, `README.md` or `docs/` are settled. Raise one only with new evidence
  the record did not weigh, and say which entry it reopens. Treat remembered decisions as leads and verify them against current records.

## Method

### What good looks like

These are the standards to judge against. They come from the user's own projects;
cite the principle a finding violates.

| Principle                                 | Means                                                                                                                                                                        |
| ----------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| One source of truth                       | Define rules that must change together in one place. Independent responsibilities may use similar code.                                                                      |
| Fewest moving parts                       | Prefer removing code or steps before adding them. A boundary earns its place by owning a responsibility, even with one caller. Remove unused options.                        |
| Behave like the standard tool             | Match `cp`, `mv`, `ls`, `ssh`, `sudo`, git conventions unless there is a stated reason not to. Surprise is a cost.                                                           |
| Fail loudly and early                     | Validate once, at the boundary that owns the input. Anything unrecognised is reported, never ignored. An error names the input and the cause.                                |
| Guard only real harm                      | Defend against data loss, privilege and secret leaks. Weigh what an agent or operator would do by mistake above a determined adversary or an unlikely race.                  |
| Absence is not ignorance                  | An empty result and a failed lookup are distinct outcomes. A zero or "nothing found" that could mean "could not ask" is a defect.                                            |
| Consistent surface                        | Flags, subcommands and messages follow one grammar: verb-first acting flags, state-named modifier flags, one message shape per failure class, exit codes owned in one place. |
| Streams and exit codes                    | stdout holds only what a caller consumes; everything else goes to stderr. A wrapped command's exit status is never masked.                                                   |
| Literal naming                            | Names say what the thing is or does, in the precise technical term.                                                                                                          |
| Safe defaults                             | The default is the safe choice; a dangerous one is opt-in, explicit, and says what it will do. Boolean flags default to false and name what they add.                        |
| Consistent with sibling projects          | A deviation from the user's other repositories without a written reason is a finding, even when it works.                                                                    |
| Set and forget                            | Prefer a rule that never needs editing over a precise one that goes stale. Temporary code is a plain constant marked `CLEANUP (added YYYY-MM-DD)`, never self-clearing.      |
| No polling for what can be delivered      | Block on the event, not a timer.                                                                                                                                             |
| Tests at the cheapest layer that can fail | Every test falsifiable; e2e only where the real install is the risk.                                                                                                         |
| Docs are reference                        | Current behaviour only, tables over prose, no history, each fact in one file.                                                                                                |

### Review passes

Orient first with the project's entry points, applicable instructions, current design documents and relevant past decisions. Use broader files as context for concrete findings in the selected scope. Apply the relevant passes independently; each finding includes location, evidence, principle and smallest fix. These passes are the review no sibling skill does. Layout, code, tests, comments and docs belong to the later stages.

#### First run, as a new user

Follow the README's install and getting-started path literally, in the order
written, reading (or running `--help` and dry-run/read-only commands) rather than
installing anything. Note every step that needs knowledge the doc has not given
yet, every command whose output does not say what to do next, and every concept
introduced before it is needed.

#### The command surface

Enumerate every command, subcommand, flag and config key from the parser, not the
docs. Check the grammar is uniform, names are literal, defaults are safe, related
flags compose, conflicting flags are refused, and every user-facing message fits
one shape. Collect exit codes. Compare `--help` against the parser.

#### Failure and error paths

For each entry point, what happens on bad input, missing file, missing permission,
a dependency down, an interrupted run. Is the message actionable? Is partial state
left behind? Is anything silently ignored? Can a failed lookup read as an empty
result? Does anything write to stdout that a caller would not consume? Grep for swallowed errors (`_ =`,
`|| true`, bare `except`, `.ok()`, empty `catch`).

#### Safety

Destructive operations, privilege boundaries, secret handling, file permissions,
trust of input, shell and path injection, temp files, symlink following. For each:
is the harm real, and is the guard proportionate? Flag both missing guards and
guards against harm that cannot happen.

#### Operation

Install, upgrade, uninstall, config location, state and log files, services,
permissions on disk, what an operator runs day to day, and what `status` or
`doctor` style commands tell them. Is there one obvious way to do each task? What
does an operator have to remember that the tool could tell them? Does CI run the same
check command as a local run?

### Synthesis

Re-read the findings as the project's author defending the code:

| Drop a finding when                                               | Keep it when                                                               |
| ----------------------------------------------------------------- | -------------------------------------------------------------------------- |
| A recorded decision covers it                                     | New evidence the record did not weigh                                      |
| It is taste, not a principle from the table                       | It violates a named principle                                              |
| The fix adds more than it removes                                 | The fix deletes code, a flag, a concept or a step                          |
| It defends against harm nobody will cause                         | The harm is real: data, privilege, secrets                                 |
| It needs a contrived setup to trigger                             | A real user or operator can reach the trigger                              |
| Code looks unreferenced but `git log` shows it is new scaffolding | Nothing calls it and nothing is planned to                                 |
| A dependency is a patch release behind                            | It is end of life or has an advisory                                       |
| You cannot point to a line or a command output                    | The evidence is concrete, and any external claim is quoted from its source |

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
