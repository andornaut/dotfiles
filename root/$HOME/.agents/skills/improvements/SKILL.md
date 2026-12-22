---
name: improvements
description: Review a software project or its current changes from a user's and a developer's perspective (intuitive, principled, simple in code and operation, safe, well designed), apply the non-controversial fixes, and return every other recommendation as a decision for the user. Invoke whenever the user prompts with exactly "improvements", or asks for a project review, design review, or improvement recommendations.
context: fork
agent: general-purpose
---

# Project improvement review

Rank the recommendations, apply each one that meets the apply criteria below, and return the rest as decisions for the user. A review-only request changes nothing. Use `docs` and `tests` for deeper domain audits.

## Scope

Follow applicable project instructions. Honor explicit files, directories,
whole-project or Git-only scope first. Otherwise, read Git status at the
checkout root before filtering by this skill's subject.

- A successful clean status selects the target project. Explicit Git-only scope
  selects zero files on a clean checkout. A dirty status selects
  staged, unstaged and nonignored untracked files. Use current working contents,
  including partially staged files. Use rename destinations. Use deleted paths
  as context for affected companions and report unresolved conflicts.
- Use `git --no-optional-locks status --porcelain=v1 -z --untracked-files=all
  --ignore-submodules=none`. Split on NUL and strip the three-byte prefix (`XY` and a space)
  from each status record. Preserve whitespace in the path. If either status is
  `R` or `C`, consume the following old-path field. Deduplicate before assignment.
- Keep the user's project boundary. Skip ignored, generated, vendored and binary
  material unless explicitly in scope. Never read secrets or follow links
  outside the project. If Git status fails or filtering leaves nothing, report
  the gap without widening scope.

For the default dirty scope, read relevant surrounding files and include any
directly required companion edit within the skill’s purpose. Tie each one to
the selected change. Keep unrelated cleanup outside scope. Honor explicit file
limits and read-only requests.

## Delegation

Use a sub-agent for substantive work. When the harness forks the skill, count
that lead as the delegated worker for a small pass. The lead assigns independent
slices to additional workers when useful. Use one scope inventory and give each
worker its mode, applicable instructions, exact ownership and verification
requirements. Workers execute their slices without repeating orchestration.
Sequence changes with shared dependencies. If delegation is unavailable or
prohibited, review directly and report that limitation.

Orient once, then divide independent review areas among workers. The lead merges overlapping findings and ranks the recommendations.

## Asking the user

In a subagent, never prompt the user. Finish independent work, then return each question to the
parent agent with your recommendation and options, and tell it to prompt the user.

## Method

### Hard constraints

- **Change only what the apply pile covers.** Edit working files; never stage,
  commit or change refs. Preserve unrelated work and the initial staging state.
  A review-only request keeps everything read-only; verify the starting and
  ending status and working contents agree.
- **Never run a test on the host.** Use the project's container harness. With none,
  do not run tests; say so.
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

### First run, as a new user

Follow the README's install and getting-started path literally, in the order
written, reading (or running `--help` and dry-run/read-only commands) rather than
installing anything. Note every step that needs knowledge the doc has not given
yet, every command whose output does not say what to do next, and every concept
introduced before it is needed.

### The command surface

Enumerate every command, subcommand, flag and config key from the parser, not the
docs. Check the grammar is uniform, names are literal, defaults are safe, related
flags compose, conflicting flags are refused, and every user-facing message fits
one shape. Collect exit codes. Compare `--help` against the parser.

### Failure and error paths

For each entry point, what happens on bad input, missing file, missing permission,
a dependency down, an interrupted run. Is the message actionable? Is partial state
left behind? Is anything silently ignored? Can a failed lookup read as an empty
result? Does anything write to stdout that a caller would not consume? Grep for swallowed errors (`_ =`,
`|| true`, bare `except`, `.ok()`, empty `catch`).

### Safety

Destructive operations, privilege boundaries, secret handling, file permissions,
trust of input, shell and path injection, temp files, symlink following. For each:
is the harm real, and is the guard proportionate? Flag both missing guards and
guards against harm that cannot happen.

### Architecture

Map packages or modules and their dependencies. Look for: the same rule or list
defined twice, a layer that only forwards, circular knowledge, global state,
a module that does two unrelated jobs, and code whose position does not match its
responsibility.

### Code simplicity

Read the largest files and the longest functions. Look for: abstractions with one
implementation, options and branches nothing reaches, dead code (`deadcode`,
`cargo udeps`, `vulture`, or grep for callers), copy-paste that has drifted,
comments that restate code or narrate history, and names that are figurative or
wrong.

### Operation

Install, upgrade, uninstall, config location, state and log files, services,
permissions on disk, what an operator runs day to day, and what `status` or
`doctor` style commands tell them. Is there one obvious way to do each task? What
does an operator have to remember that the tool could tell them?

### Tests, docs and CI (survey only)

Is there a container harness, and does CI run the same thing as the local command?
Are there obvious untested risk areas? Do docs contradict the code in anything you
found in the preceding passes? Record these briefly and name `tests` or `docs` as the
follow-up; do not audit exhaustively.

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

## Apply

Sort every kept recommendation into one pile.

**Apply** when all of these hold: the problem is real, one correct fix is
obvious, the fix stays inside the selected scope, and it is reversible and
changes no public interface, schema, config key or default, data format,
dependency or deployment.

**Ask** when any of these hold: two or more reasonable fixes lead to different
outcomes; it changes anything a caller, another host or another project depends
on; it widens scope (a cross-file rename, a refactor, a new abstraction); it is
destructive or hard to reverse; it is taste. When unsure, ask.

Apply the whole apply pile, then run the project's checks with the required
isolation. A fix that fails its checks moves to the ask pile with the failure,
and its edit is reverted.

## Verify and report

Compare the integrated result with the starting working state, including
selected untracked files and the Git index. Include any committed worker changes
in the combined review. Preserve unrelated work and the initial staging state.
Use relevant project checks with the required isolation. Report scope, changes
or findings, verification and gaps. Explain any related work outside scope.

Keep the final report under about 800 words and link to concrete evidence.

1. **Assessment**: three to six sentences. What the project does well, stated
   specifically, and the one or two themes behind most findings.
2. **Recommendations**, a table ranked most important first:

   | # | Area | Finding | Principle | Evidence | Fix | Effort | Status |
   | --- | --- | --- | --- | --- | --- | --- | --- |

   `Evidence` is `path:line` or a command and its output. `Effort` is S, M or L.
   `Status` is `applied` or `ask`.
3. **Applied**: one line per changed file, and the checks run with their result.
4. **Decisions required**: one entry per `ask` item: the question, the
   recommendation first, and two to four options with their consequences.
5. **Considered and dropped**: one line each for material findings the synthesis withdrew, with
   the reason (usually a recorded decision), so they are not raised again.
6. **Follow-ups**: whether `docs` or `tests` is worth running, and why.
7. **Not verified**: anything you could not check (no container harness, a name
   that did not resolve, a path the guard refused).
