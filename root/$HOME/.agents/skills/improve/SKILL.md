---
name: improve
description: Review a software project or its current changes from a user's and a developer's perspective (intuitive, principled, simple in code and operation, safe, well designed), apply the non-controversial fixes, and return every other recommendation as a decision for the user. Invoke whenever the user prompts with exactly "improve" or "improvements", or asks for a project review, design review, or improvement recommendations. For work limited to one area, use improve-structure, improve-tests, improve-docs or improve-comments.
argument-hint: "[changes | project | PATH...] [review]"
---

# Improve the project

Review the project broadly, apply the clear fixes and ask the user about the rest. Use `improve-structure`, `improve-tests`, `improve-docs` and `improve-comments` for deeper work in one area.

## Run

Arguments: `[changes | project | PATH...] [review]`. The main agent leads: it sets the
scope, delegates the work and asks the user. An agent already running as a sub-agent
does the work itself within its assigned scope and returns the results below.

1. **Set the scope.** Use the scope the user names. Otherwise check Git status at the
   checkout root. With uncommitted changes, use `changes`: the staged, unstaged and
   nonignored untracked files as they are now, plus companion edits they require. With a
   clean tree, use `project`: every file. If the user asks for `changes` on a clean tree,
   or Git status fails, say so and stop. Skip ignored, generated, vendored and binary files.
2. **Tell the user before starting**, in one line: the skill, the scope and why, the file
   count, and whether it edits or only reviews. For example: "improve-docs: uncommitted
   changes (4 files), applying clear fixes. Say `project` for the whole project."
3. **Delegate** to one sub-agent, or to several in parallel when the scope divides into
   independent slices. Give each the path of this file, its exact files, the mode, the
   applicable project instructions and any relevant decisions from the conversation. Give
   edit workers disjoint files. If delegation is unavailable, do the work directly and say so.
4. **Sort every finding.** Each sub-agent applies the clear ones and returns the rest.
   - **Apply** when the problem is real, one fix is clearly right, it is within the scope
     and this skill's purpose, it is easy to reverse, and it changes no public interface,
     schema, config default, data format, dependency or deployment.
   - **Return as a decision** when reasonable fixes lead to different outcomes, it fails any
     test above, it is a matter of taste, or you are unsure. Deleting uncommitted work is
     always a decision.
   - A fix that fails its checks becomes a decision, with the failure. Restore the content
     from just before the fix, never the last commit, so uncommitted work survives.
   - With `review`, change nothing and return every finding.
5. **Return results.** A sub-agent never prompts the user. It returns what it applied, the
   checks run, what it could not verify, and each decision with its evidence, a
   recommendation and two to four options.
6. **Check the combined result.** The main agent reviews the full diff against the starting
   state, including untracked files, and runs the project's checks. Never stage or commit
   as part of the skill, and preserve unrelated work.
7. **Ask the user.** The main agent merges duplicate decisions and puts each to the user
   with the structured question tool, recommendation first, or in text if there is none.
   It has a sub-agent apply the chosen options, then repeats the checks.
8. **Report** the scope used, changes or findings, checks run, and anything unresolved or
   not verified.

### Dividing the work

Divide by review pass, or by subsystem for a large project. Because passes overlap in files, have those workers review only; then merge and rank the findings and give the clear fixes to workers with disjoint files.

## Method

### Hard constraints

- **Never run a test on the host.** Use the project's container harness. With none,
  return whether to run them as a decision.
- **Never read secret material** (`.env`, keys, vault or sops files, `~/.private/`),
  and never quote a value that reaches output.
- **Do not re-litigate a recorded decision.** Sections named Decisions,
  Deliberately not built, Accepted rough edges, Deferred, or similar in
  `AGENTS.md`, `README.md` or `docs/` are settled. Raise one only with new evidence
  the record did not weigh, and say which entry it reopens. Treat remembered decisions as leads and verify them against current records.
- **No emdashes, no emojis, no war stories** in the report. No real host names.

### What good looks like

These are the standards to judge against. They come from the user's own projects;
cite the principle a finding violates.

| Principle | Means |
| --- | --- |
| One source of truth | Define rules that must change together in one place. Independent responsibilities may use similar code. |
| Fewest moving parts | Prefer removing code or steps before adding them. A boundary earns its place by owning a responsibility, even with one caller. Remove unused options. |
| Behave like the standard tool | Match `cp`, `mv`, `ls`, `ssh`, `sudo`, git conventions unless there is a stated reason not to. Surprise is a cost. |
| Fail loudly and early | Validate at the boundary. Anything unrecognised is reported, never ignored. An error names the input and the cause. |
| Guard only real harm | Defend against data loss, privilege and secret leaks. Do not add defenses against races or misuse nobody will attempt; that is complexity with no payoff. |
| Validate at ownership and trust boundaries | Name the source of invalid input and the boundary that owns validation. Avoid repeating a guarantee already enforced on the same data. |
| Absence is not ignorance | An empty result and a failed lookup are distinct outcomes. A zero or "nothing found" that could mean "could not ask" is a defect. |
| Consistent surface | Flags, subcommands and messages follow one grammar: verb-first acting flags, state-named modifier flags, one message shape per failure class, exit codes owned in one place. |
| Streams and exit codes | stdout holds only what a caller consumes; everything else goes to stderr. A wrapped command's exit status is never masked. |
| Literal naming | Names say what the thing is or does, in the precise technical term. |
| Safe defaults | The default is the safe choice; a dangerous one is opt-in, explicit, and says what it will do. Boolean flags default to false and name what they add. |
| Consistent with sibling projects | A deviation from the user's other repositories without a written reason is a finding, even when it works. |
| Set and forget | Prefer a rule that never needs editing over a precise one that goes stale. Temporary code is a plain constant marked `CLEANUP (added YYYY-MM-DD)`, never self-clearing. |
| Accidental leaks first | Weigh what an agent or operator would do by mistake above a determined adversary; machinery that only stops the latter must justify its cost. |
| No polling for what can be delivered | Block on the event, not a timer. |
| Tests at the cheapest layer that can fail | Every test falsifiable; e2e only where the real install is the risk. |
| Docs are reference | Current behaviour only, tables over prose, no history, each fact in one file. |

### Review passes

Orient first with the project’s entry points, applicable instructions, current design documents and relevant past decisions. Use broader files as context for concrete findings in the selected scope. Apply the relevant passes independently; each finding includes location, evidence, principle and smallest fix.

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

#### Architecture

Map packages or modules and their dependencies. Look for: the same rule or list
defined twice, a layer that only forwards, circular knowledge, global state,
a module that does two unrelated jobs, and code whose position does not match its
responsibility.

#### Code simplicity

Read the largest files and the longest functions. Look for: abstractions with one
implementation, options and branches nothing reaches, dead code (`deadcode`,
`cargo udeps`, `vulture`, or grep for callers), copy-paste that has drifted,
comments that restate code or narrate history, and names that are figurative or
wrong.

#### Operation

Install, upgrade, uninstall, config location, state and log files, services,
permissions on disk, what an operator runs day to day, and what `status` or
`doctor` style commands tell them. Is there one obvious way to do each task? What
does an operator have to remember that the tool could tell them?

#### Tests, docs and CI (survey only)

Is there a container harness, and does CI run the same thing as the local command?
Are there obvious untested risk areas? Do docs contradict the code in anything you
found in the preceding passes? Record these briefly and name `improve-tests` or
`improve-docs` as the follow-up; do not audit exhaustively.

### Synthesis

Re-read the findings as the project's author defending the code:

| Drop a finding when | Keep it when |
| --- | --- |
| A recorded decision covers it | New evidence the record did not weigh |
| It is taste, not a principle from the table | It violates a named principle |
| The fix adds more than it removes | The fix deletes code, a flag, a concept or a step |
| It defends against harm nobody will cause | The harm is real: data, privilege, secrets |
| It needs a contrived setup to trigger | A real user or operator can reach the trigger |
| Code looks unreferenced but `git log` shows it is new scaffolding | Nothing calls it and nothing is planned to |
| A dependency is a patch release behind | It is end of life or has an advisory |
| You cannot point to a line or a command output | The evidence is concrete, and any external claim is quoted from its source |

Merge duplicates, then rank by how reachable the trigger is and the impact on the
user, then the impact on the maintainer. Check each fix's consequences (every
platform, filesystem and caller; cost in lines) before recommending it.

## Verify and report

Keep the final report under about 800 words and link to concrete evidence.

1. **Assessment**: three to six sentences. What the project does well, stated
   specifically, and the one or two themes behind most findings.
2. **Recommendations**, a table ranked most important first:

   | # | Area | Finding | Principle | Evidence | Fix | Effort | Status |
   | --- | --- | --- | --- | --- | --- | --- | --- |

   `Evidence` is `path:line` or a command and its output. `Effort` is S, M or L.
   `Status` is `applied` or `ask`.
3. **Applied**: one line per changed file, and the checks run with their result.
4. **Decisions required**: one entry per `ask` item, in the form step 5 of Run gives.
5. **Considered and dropped**: one line each for material findings the synthesis withdrew, with
   the reason (usually a recorded decision), so they are not raised again.
6. **Follow-ups**: which of `improve-structure`, `improve-tests`, `improve-docs` or
   `improve-comments` is worth running, and why.
7. **Not verified**: anything you could not check (no container harness, a name
   that did not resolve, a path the guard refused).
