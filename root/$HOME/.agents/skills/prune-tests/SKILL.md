---
name: prune-tests
description: >-
  Significantly reduce a project's routinely executed tests. Use when asked to
  cut test count, retire one-off browser checks, or make an existing suite leaner.
---

# Prune tests

Aim for 50% fewer routinely executed test cases unless the user sets another
target. Accept and explain a shortfall when further cuts would remove meaningful
coverage. Keep the cheapest test that reliably catches each important failure.

## Measure the suite

- Identify the normal gate commands and count the cases they execute, including
  each executed parameterized row. Record the count and comparable wall time by
  layer. List ad hoc browser checks and already-skipped cases separately.
- Compare before and after using the same commands, environment and concurrency.
  Follow the project's isolation and verification rules. Combining cases into
  one test body or moving them to another routinely run job is not a reduction
  when the same checks still run. Report any change in the gate itself separately.
- Before editing a broad suite, group candidate cuts by subsystem and failure
  mode. Use disjoint batches so each batch has a clear baseline and result.

## Decide what earns a permanent test

- **Keep** essential flows, boundaries, distinct failure paths and regressions
  with serious consequences or a history of recurrence. Examples include lost
  data, double charges, authorization errors and blocked startup. A simple,
  stable rule can still deserve a test when a mistake would be costly.
- **Cut first** mock expectations that only repeat setup, checks already enforced
  by types or a library, overlapping cases that catch the same failure, brittle
  implementation assertions, and routine checks of low-risk paths. When variants
  have the same failure mode, keep a representative and any distinct boundaries.
  Simple or low-churn behavior can rely on direct verification when the cost of
  a regression is low and the loss of coverage is intentional.
- **Prefer fast unit tests** of observable behavior at a public interface. Keep
  a small integration test where the risk lies in real collaborators or wiring.
  Retain a browser check when real input, layout, storage or browser lifecycle
  can fail independently and the consequence justifies a recurring gate.
- **Retire one-off browser verification** after recording its confirmed
  outcome against the work ID. Remove raw captures and generated test output
  once their consumers finish. Keep recurring browser smoke checks for
  critical paths that need a real browser. Check for callers before removing
  a harness or shared fixture.
- **Skip runtime tests for ordinary docs and copy-only edits** when application
  behavior is unaffected. Keep inexpensive lint and link checks. Test a
  machine-consumed document, executable example, or consequential parity
  contract at the cheapest layer that verifies the actual dependency.

Apply the same bar to replacement tests. Add a permanent case only when it
covers a meaningful failure that the retained suite cannot already catch.

## Execute and verify

1. For each batch, name the surviving coverage or the low-risk behavior you
   deliberately leave without a dedicated test. Use targeted failure probes
   for consequential or unclear overlaps. An exhaustive mutation audit is
   unnecessary for routine pruning.
2. Remove redundant cases and obsolete fixtures. Keep production behavior and
   unrelated gate settings intact. Diagnose any failing test before considering
   its removal. Never delete or weaken a failure to make a gate pass.
3. Run the relevant checks after each batch and the project's required gate on
   the final changes. Confirm the suite still reaches its critical paths.
4. Report before and after case counts and wall time, the main cuts, the coverage
   kept or deliberately dropped, and any shortfall against the target. Count
   retired ad hoc checks separately from the routine suite reduction.
