---
name: improve-tests
description: Improve a project's test suite by pruning tests that do not earn their cost, then making the rest falsifiable, well named and at the right layer. Invoke whenever the user prompts with exactly "improve tests", "tests" or "prune-tests", or asks to review, optimize, prune, reduce, or fix the tests or test suite, or to retire one-off browser checks.
argument-hint: "[changes | project | PATH...] [review]"
---

# Improve tests

Prune the suite and improve the tests that remain, apply the clear fixes and ask the user about the rest. Use isolated checks in either mode.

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

Split by behavior or subsystem. Keep cross-layer coverage for the same behavior together. Give workers separate disposable copies and sequence shared fixture edits.

## Method

### Hard constraints

- **Never run a test on the host.** Every suite, mutation run and harness runs in a
  container with filesystem isolation: the repo mounted read-only and copied inside, nothing
  else from the host mounted writable, no docker socket. A test that deletes, walks or copies
  files can escape its temp directory (via `..`) and act on everything the user can write.
  With no container setup for the project, run nothing and return that as a decision.
- **Never weaken a test to make it pass.** Determine whether a failure comes from application behavior or the
  expectation. Repair an expectation only within the authorized edit scope.
  Report application defects separately.
- **Never delete a failing test** to make the suite green. Diagnose the failure before
  considering its removal.
- **Never leave a mutation in the tree.** Revert every one, and verify.
- **Do not change application code to suit tests** unless asked. Report the
  design problem instead; see step 5. Keep unrelated gate settings intact.
- No emdashes, no emojis, in test names, comments or reports.

### Change only what is wrong

A test that earns its cost, dies to a mutation, and names its behaviour is finished.
Leave it alone. Do not restyle a suite to your taste: a large diff buries the deletions
and corrections that matter, and every touched test is one you must re-prove.

### 1. Measure

Map the selected paths to covered behaviors and find their tests across layers. Record the initial index, changed paths and content, including selected untracked files. In an isolated copy, include the current working edits and relevant untracked inputs. Verify the snapshot before running the project's test discovery and baseline commands.

Identify the normal gate commands and count the cases they execute, including each
executed parameterized row. Record the count and wall time by layer. List ad hoc
browser checks and already-skipped cases separately. Compare before and after with
the same commands, environment and concurrency.

### 2. Prune

Tests cost runtime, attention, and every future refactor. Prune first, so that no
effort goes into proving or reshaping a test that is about to be deleted.

Keep a tight suite: every test the project needs and no more. A test is needed when
it catches a meaningful failure that no other test catches. Judge each test on that,
never by a count or percentage to remove. A suite that is already tight needs no cuts,
so a repeat run on an unchanged suite should find nothing to prune.

Combining cases into one test body, or moving them to another routinely run job, is
not a reduction when the same checks still run.

| Delete | Keep |
| --- | --- |
| Repeats its own mock setup, or asserts what the types, framework or a library already guarantee | Your use of a library at your boundary, and behaviour types cannot express |
| Catches the same failure as a cheaper or clearer test | The cheaper, clearer one, plus any distinct boundary |
| Tests a private helper already covered through the public interface | The public-interface test |
| Asserts implementation detail that changes without a behaviour change | Observable outcomes |
| Checks a simple, low-churn path where a regression is cheap | Essential flows, distinct failure paths, and regressions that are serious or recurring: lost data, double charges, authorization errors, blocked startup |
| One-off browser verification whose outcome is recorded against its work ID | Browser checks of critical paths where real input, layout, storage or lifecycle can fail independently |
| Runtime tests of ordinary docs or copy | Cheap lint and link checks, and tests of machine-consumed documents or executable examples |

Work in disjoint batches grouped by subsystem and failure mode:

1. For each cut, name the surviving test that covers the behaviour, or the low-risk
   behaviour deliberately left without one.
2. Where an overlap is consequential or unclear, probe it with a mutation (step 3)
   before deleting. An obvious cut needs no mutation.
3. Remove the cases and the fixtures they leave unused. Check for callers before
   removing a harness or shared fixture. Remove raw captures and generated output
   once their consumers finish.
4. Run the relevant checks before starting the next batch.

### 3. Prove the remaining tests can fail

A test that cannot fail is worse than no test: it costs runtime and buys false
confidence. Prove the tests that remain in scope before reshaping them.

Work one behaviour at a time, not one test at a time:

1. Break the behaviour in the application code: invert a condition, change a
   constant, return early, drop a branch.
2. Run the suite, or the subset that covers it.
3. Record which tests failed.
4. Restore the captured pre-mutation bytes in the disposable copy. Then confirm
   the same tests return to their baseline result.

A test no mutation killed is a candidate for deletion. Verify why before cutting:
the mutation may simply have missed its behaviour.

**Know what your operators cannot reach.** Survival proves nothing on its own.

| Operator | Blind to |
| --- | --- |
| Appending to a string literal | Assertions that check a substring, which still hold |
| Flipping a comparison or a boolean | Input-shape variation: one regex, many accepted forms |
| Anything that makes the code do less | Tests asserting an absence, which pass harder when it does less |

An equivalent mutant, one that cannot change behaviour, is not a gap either.
Reason it through before writing a test for it: a boundary no input can reach,
or a branch whose arms return the same value, needs a simplification rather
than a test.

Common tests that survive every mutation:

| Shape | Why it cannot fail |
| --- | --- |
| Asserts on a mock's configured return value | It tests the mock |
| Calls the unit but asserts nothing, or `assert True` | No claim |
| Snapshot or golden output nobody reviews | Records behaviour, does not judge it |
| Only asserts "did not raise" on a function that cannot raise | Vacuous |

Tests killed by the same mutations are candidates for consolidation only when the
operators can tell them apart. Two cases that feed different inputs to one regex
always die together under coarse operators, and cutting them would throw away the
variation they exist for. Before deleting on co-death, check that some mutation could
in principle kill one and not the other. **Report the mutation score by operator and
the size of the largest blast radius**: one mutation that kills most of the suite
makes every signature it appears in worthless.

Add a permanent test only for a meaningful failure the retained suite cannot catch.

Use the project’s configured mutation tool when available. Leave tool installation outside the audit.

### 4. Reshape what survives

**Layer.** Prefer the cheapest layer that can fail for the right reason.

| Layer | Exercises | Use for |
| --- | --- | --- |
| Unit | One module through its public interface, no I/O | The default. Most logic belongs here |
| Integration | Real collaborators: filesystem, database, subprocess | Where the contract with that collaborator is the risk |
| End to end | The shipped artifact from outside: spawn the CLI, drive the browser, call the service over HTTP | A few paths a user actually takes |

An end-to-end test that imports application code is a unit test in costume. If it
does not go through the same entry point a user does, it is not end to end, and it
is buying none of the confidence its runtime is charging for.

**Names.** The name states the behaviour and the condition that triggers it, so a
failure is legible without opening the file. Name the behaviour, never the method.

- Bad: `test_parse`, `test_case_2`, `test_it_works`, `test_returns_true`
- Good: `test_a_release_inside_the_window_is_dropped`

**Data-driven.** Where three or more tests differ only in inputs and expected
output, collapse them into one parameterized test over a table of cases. Each row
must be a distinct behaviour, and each must carry a readable id so a failure names
the case rather than an index.

Do not collapse cases whose bodies would then need an `if`. Branching inside a
parameterized test means those rows are different behaviours: split them back out.

Collapsing also makes step 3 cheaper, since one mutation now proves many rows.

**Comments.** The name carries the intent, so a comment restating the code is
noise. Keep only what names a non-obvious reason: why this value is the boundary,
why this input is the dangerous one.

### 5. Read the suite as design feedback

A test that is hard to write is reporting a problem in the code, not in itself.
Collect these and put them in the report. Do not act on them unasked.

| Symptom in the test | Likely cause | Suggest |
| --- | --- | --- |
| Long arrange block, many mocks | The unit has too many collaborators | Split it, or inject fewer |
| Many near-identical cases at an input boundary | The input space is too permissive | Validate and normalise at the boundary, fail fast |
| Asserts on internal state | The behaviour is not observable through the interface | Return it, or stop testing it |
| Asserts the order of internal calls | Implementation is leaking into the contract | Assert outcomes |
| Setup differs per case in ways the name cannot express | The unit does more than one thing | Split the unit |
| Needs an elaborate fixture to reach one branch | That branch may be unreachable, or the edge case should not exist | Delete the branch, or reject the input earlier |

## Verify and report

Apply a cut when a named surviving test covers the behaviour, or the behaviour is
clearly low-risk. Return as a decision any cut that drops coverage of an essential
flow, boundary or past regression.

Run the affected suites and the integrated gate required by the project. Verify mutation restoration and coverage across slices.

Then review your own diff, hunk by hunk:

| Ask | Fail means |
| --- | --- |
| Is every surviving test still proven falsifiable after the edit? | You changed it and did not re-prove it. Re-run its mutation. |
| For each deletion: which test covers that behaviour now, or why is it low-risk enough to leave uncovered? | You can answer neither. Restore it. |
| For each collapsed table: does each row still fail for its own reason? | Mutate once and check every row you expect to die does. |
| Did any name stop matching what the test asserts? | The rename outran the assertion. |
| Is any hunk only a restyle? | Restore the pre-edit working version for those lines. |

### Results

- Case count and wall time by layer, before and after. Report retired
  ad hoc checks and changes to the gate itself separately.
- Every test deleted, with what it covered and what covers it now, or the coverage
  deliberately dropped. Group repetitive cuts.
- Every test that no mutation could kill, and what you did about it.
- Mutations run, and which tests each one killed.
- Design problems found in step 5, as suggestions, with the test that revealed each.
