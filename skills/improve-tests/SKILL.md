---
name: improve-tests
description: Improve a project's test suite by pruning tests that are not worth their cost, then making the rest falsifiable, well named and at the right layer. Invoke whenever the user prompts with exactly "improve tests", "tests" or "prune-tests", or asks to review, optimize, prune, reduce, or fix the tests or test suite, or to retire one-off browser checks. Not for the code under test; use improve-code.
argument-hint: "[changes | project | PATH...]"
---

# Improve tests

Prune the suite and improve the tests that remain, apply the clear fixes and settle or ask the rest as `run.md` says. Run every check in isolation.

## Run

Read `~/.agents/skills/improve-all/run.md` first and follow it. If it is missing, say so and stop.

- **Scope:** the tests that cover the selected code count as in scope.
- **Split** by behavior or subsystem. Keep cross-layer coverage of one behavior together. Give sub-agents separate disposable copies and sequence shared fixture edits.
- **Decisions:** apply a cut when a named surviving test covers the behavior, or the behavior is clearly low-risk. Return any cut that drops coverage of an essential flow, boundary or past regression, and return the lack of a container setup.

## Constraints

- **Isolate every run.** Run suites, mutations and harnesses in a container with the repo mounted read-only and copied inside, nothing else from the host mounted writable, and no docker socket. With no container setup, run nothing.
- **Never weaken a test to make it pass.** Determine whether a failure comes from application behavior or the expectation. Repair an expectation only within the authorized edit scope. Report application defects separately.
- **Never delete a failing test** to make the suite green. Diagnose the failure before considering its removal.
- **Never leave a mutation in the tree.** Revert every one, and verify.
- **Do not change application code to suit tests** unless asked. Report the design problem instead; see step 5. Keep unrelated gate settings intact.
- **Change only what is wrong.** A test that is worth its cost, fails under a mutation, and names its behavior is finished. Every touched test is one you must re-prove.

## Method

### 1. Measure

Map the selected paths to covered behaviors and find their tests across layers. Record the initial index, changed paths and content, including selected untracked files. In an isolated copy, include the current working edits and relevant untracked inputs. Verify the snapshot before running the project's test discovery and baseline commands.

Identify the normal gate commands and count the cases they execute, including each executed parameterized row. Record the count and wall time by layer. List ad hoc browser checks and already-skipped cases separately. Compare before and after with the same commands, environment and concurrency.

### 2. Prune

Prune first, so that no effort goes into proving or reshaping a test that is about to be deleted.

A test is needed when it catches a meaningful failure that no other test catches. Judge each test on that, never by a count or percentage to remove. A repeat run on an unchanged suite should find nothing to prune. Combining cases into one test body, or moving them to another routinely run job, is not a reduction when the same checks still run.

| Delete                                                                                          | Keep                                                                                                                                                     |
| ----------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Repeats its own mock setup, or asserts what the types, framework or a library already guarantee | Your use of a library at your boundary, and behavior types cannot express                                                                                |
| Catches the same failure as a cheaper or clearer test                                           | The cheaper, clearer one, plus any distinct boundary                                                                                                     |
| Tests a private helper already covered through the public interface                             | The public-interface test                                                                                                                                |
| Asserts implementation detail that changes without a behavior change                            | Observable outcomes                                                                                                                                      |
| Checks a simple, low-churn path where a regression is cheap                                     | Essential flows, distinct failure paths, and regressions that are serious or recurring: lost data, double charges, authorization errors, blocked startup |
| One-off browser verification whose outcome is recorded against its work ID                      | Browser checks of critical paths where real input, layout, storage or lifecycle can fail independently                                                   |
| Runtime tests of ordinary docs or copy                                                          | Cheap lint and link checks, and tests of machine-consumed documents or executable examples                                                               |

Work in disjoint batches grouped by subsystem and failure mode:

1. For each cut, name the surviving test that covers the behavior, or the low-risk behavior deliberately left without one. Where the overlap is consequential or unclear, probe it with a mutation (step 3) before deleting. An obvious cut needs no mutation.
2. Remove the cases and the fixtures they leave unused. Check for callers before removing a harness or shared fixture. Remove raw captures and generated output once their consumers finish.
3. Run the relevant checks before starting the next batch.

### 3. Prove that tests can fail

A test that cannot fail costs runtime and gives false confidence. Prove a test when any of these hold:

- This run adds, changes or collapses it.
- It is unclear what failure it catches, or it matches a shape below that cannot fail.
- A consequential cut relies on it for coverage.

Leave other tests unproven and say so in the report. Prove every test in scope only when the user asks for it.

Work one behavior at a time, not one test at a time:

1. Break the behavior in the application code: invert a condition, change a constant, return early, drop a branch.
2. Run the suite, or the subset that covers it.
3. Record which tests failed.
4. Restore the captured pre-mutation bytes in the disposable copy. Then confirm the same tests return to their baseline result.

A test no mutation killed is a candidate for deletion. Verify why before cutting, because survival alone proves nothing: the mutation may have missed its behavior, and each operator is blind to some tests.

| Operator                             | Blind to                                                       |
| ------------------------------------ | -------------------------------------------------------------- |
| Appending to a string literal        | Assertions that check a substring, which still hold            |
| Flipping a comparison or a boolean   | Input-shape variation: one regex, many accepted forms          |
| Anything that makes the code do less | Tests asserting an absence, which still pass when it does less |

An equivalent mutant, one that cannot change behavior, is not a gap either. A boundary no input can reach, or a branch whose arms return the same value, needs a simplification rather than a test.

These shapes cannot fail:

- An assertion on a mock's configured return value.
- A call to the unit with no assertion, or `assert True`.
- A snapshot or golden output nobody reviews.
- Only "did not raise", on a function that cannot raise.

Tests killed by the same mutations are candidates for consolidation only when the operators can tell them apart. Before deleting on co-death, check that some mutation could in principle kill one and not the other: two cases that feed different inputs to one regex always die together under coarse operators. **Report the mutation score by operator and the size of the largest blast radius**: one mutation that kills most of the suite makes every signature it appears in worthless.

Add a permanent test only for a meaningful failure the retained suite cannot catch. Use the project's configured mutation tool when available. Leave tool installation outside the audit.

### 4. Reshape what survives

**Layer.** Prefer the cheapest layer that can fail for the right reason.

| Layer       | Exercises                                                                                       | Use for                                               |
| ----------- | ----------------------------------------------------------------------------------------------- | ----------------------------------------------------- |
| Unit        | One module through its public interface, no I/O                                                 | The default, for most logic                           |
| Integration | Real collaborators: filesystem, database, subprocess                                            | Where the contract with that collaborator is the risk |
| End to end  | The shipped artifact from outside: spawn the CLI, drive the browser, call the service over HTTP | A few paths a user actually takes                     |

A test that imports application code, or does not go through the same entry point as a user, is not end to end and gives none of the confidence that its runtime pays for.

**Names.** The name states the behavior and the condition that triggers it, so a failure is legible without opening the file. Name the behavior, never the method: `test_a_release_inside_the_window_is_dropped`, not `test_parse` or `test_returns_true`.

**Data-driven.** Where three or more tests differ only in inputs and expected output, collapse them into one parameterized test over a table of cases. Each row must be a distinct behavior with a readable id, so a failure names the case rather than an index. Do not collapse cases whose bodies would then need an `if`: those rows are different behaviors, so split them back out.

**Comments.** The name carries the intent. Keep only a comment that gives a non-obvious reason: why this value is the boundary, why this input is the dangerous one.

### 5. Read the suite as design feedback

A test that is hard to write points to a problem in the code. Collect these and put them in the report. Do not act on them unasked.

| Symptom in the test                                    | Likely cause                                                      | Suggest                                           |
| ------------------------------------------------------ | ----------------------------------------------------------------- | ------------------------------------------------- |
| Long arrange block, many mocks                         | The unit has too many collaborators                               | Split it, or inject fewer                         |
| Many near-identical cases at an input boundary         | The input space is too permissive                                 | Validate and normalize at the boundary, fail fast |
| Asserts on internal state                              | The behavior is not observable through the interface              | Return it, or stop testing it                     |
| Asserts the order of internal calls                    | Implementation is leaking into the contract                       | Assert outcomes                                   |
| Setup differs per case in ways the name cannot express | The unit does more than one thing                                 | Split the unit                                    |
| Needs an elaborate fixture to reach one branch         | That branch may be unreachable, or the edge case should not exist | Delete the branch, or reject the input earlier    |

## Verify

Run the affected suites and the integrated gate required by the project. Verify mutation restoration and coverage across slices.

Then review your own diff, hunk by hunk:

| Ask                                                                                                      | Fail means                                              |
| -------------------------------------------------------------------------------------------------------- | ------------------------------------------------------- |
| Is every test this run added or changed proven falsifiable after the edit?                               | You did not re-prove it. Re-run its mutation.           |
| For each deletion: which test covers that behavior now, or why is it low-risk enough to leave uncovered? | You can answer neither. Restore it.                     |
| For each collapsed table: does each row still fail for its own reason?                                   | Mutate once and check every row you expect to die does. |
| Did any name stop matching what the test asserts?                                                        | The rename outran the assertion.                        |
| Is any hunk only a restyle?                                                                              | Restore the pre-edit working version for those lines.   |

## Report

- Case count and wall time by layer, before and after. Report retired ad hoc checks and changes to the gate itself separately.
- Every test deleted, with what it covered and what covers it now, or the coverage deliberately dropped. Group repetitive cuts.
- Every test that no mutation could kill, and what you did about it.
- Mutations run, which tests each one killed, and how many tests were left unproven.
- Design problems found in step 5, as suggestions, with the test that revealed each.
