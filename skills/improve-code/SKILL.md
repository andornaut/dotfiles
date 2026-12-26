---
name: improve-code
description: Simplify and tighten the code inside a project's modules without changing its behavior, covering functions, classes, data structures, algorithms, encapsulation, pure functions, dead code, interface consistency within a module, import cycles, and measured file and function length. Applies the clear fixes and returns the rest as decisions, including each trade-off where giving something up would make the code materially simpler. Invoke whenever the user prompts with exactly "improve code" or "simplify", or asks to simplify, clean up or tidy code, reduce complexity, shorten long files or functions, improve encapsulation, or find simplifying trade-offs. Not for project layout or the boundaries between modules; use improve-structure. Not for changing what users meet, such as features, commands and names; use improve-product.
argument-hint: "[changes | project | PATH...]"
---

# Improve code

Simplify the code inside modules while preserving behavior, apply the clear fixes and settle or ask the rest as `run.md` says. Return each trade-off that would buy a material simplification. Measure file and function length before and after.

## Run

Read `~/.agents/skills/improve-all/run.md` first and follow it. If it is missing, say so and stop.

- **Split** by module or directory. Keep a file, its private helpers and its tests with one
  sub-agent, and give every file of one import cycle to the same sub-agent.
- **Decisions:** return every trade-off, any change a user or an outside caller can observe
  (command names, flags, output, exit codes, exported API), any split with more than one
  reasonable seam, and any rewrite of code that no test covers. Return a fix that needs modules
  merged, moved across directories or given a new owner, and name `improve-structure` for it.
  Name `improve-product` for a change to what users meet, including the name of a domain concept.

## Constraints

- Preserve behavior, including output, errors, ordering and side effects, unless the user picks a
  trade-off.
- Change only code that fails a criterion in this file, and cite the criterion. Drop a finding
  that amounts to "I would have written it differently". A repeat run on unchanged code finds
  nothing new.
- Where no test covers the code, apply only mechanical steps (extract, inline, move, rename a
  private name, delete unreferenced code). Return anything larger as a decision.
- Follow the language's idioms and the project's configured linter and formatter. A size limit the
  project configures replaces the one here.

## Method

### 1. Measure

Measure whole files, also when the scope is `changes`. Use the project's configured tool when it
has one. Record the result before editing.

| Unit               | Limit             | Counted as                                                                            |
| ------------------ | ----------------- | ------------------------------------------------------------------------------------- |
| File               | Under 1,000 lines | Physical lines of production code, without co-located tests                           |
| Function or method | Under 100 lines   | Signature to closing line                                                             |
| Import graph       | No cycles         | Cycles that include a file in scope, from the project's tool or the import statements |

- Generated files, data tables and a function that is one declarative literal do not count.
- List test files separately under the same limits. Split a test file only by the behavior it
  covers, and name `improve-tests` for anything more.

### 2. Review

Read every file in scope, largest and longest first. Each row is a criterion.

| Area                  | Finding                                                                                                                                                                                                                                                                                              | Fix                                                                                                                                                            |
| --------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Dead weight           | Code, parameters, options or branches that nothing reaches (`deadcode`, `cargo udeps`, `vulture`, or search for callers) and that `git log` does not show to be new scaffolding with a planned use; an abstraction with one implementation that owns no responsibility; a wrapper that only forwards | Delete or inline it                                                                                                                                            |
| Duplication           | The same rule written twice inside a module, or copies that have drifted                                                                                                                                                                                                                             | One definition. Leave similar code that changes for different reasons                                                                                          |
| Control flow          | Nesting past three levels; a boolean parameter that selects between two behaviors; a condition repeated across branches                                                                                                                                                                              | Guard clauses, two functions, one decision point                                                                                                               |
| Abstraction level     | A function that mixes orchestration with detail work                                                                                                                                                                                                                                                 | Named steps at one level, details in helpers                                                                                                                   |
| Interface consistency | Sibling functions, methods or commands in one module or class that differ in parameter order, naming, units, return shape or error convention for the same kind of thing                                                                                                                             | Align private ones to the majority convention. Public ones are decisions                                                                                       |
| Command line          | More than one parsing path, or exit codes or message shapes defined in several places                                                                                                                                                                                                                | One parsing path and one owner for each. A rename or changed output is a decision                                                                              |
| Encapsulation         | State or helpers visible beyond their users; a caller that mutates or reads another object's internals; mutable module-level state                                                                                                                                                                   | Make it private, move the operation to the owner of the data, or pass the state in                                                                             |
| Pure functions        | Computation mixed with I/O, time, randomness or shared state; a class that holds state only to pass it between its methods                                                                                                                                                                           | Compute in a pure function that takes values and returns a result, and keep the effect in its caller. Use plain functions unless an invariant needs protecting |
| Data structures       | A list searched by key; parallel arrays; booleans or strings that together encode a state; an invalid combination the type allows                                                                                                                                                                    | A map or set, a record, an enumeration or tagged union                                                                                                         |
| Algorithms            | Nested scans where an index gives the same result; a value recomputed inside a loop; a hand-written version of a standard library function                                                                                                                                                           | Replace it when results, order and errors stay identical. Tune performance only for a measured need                                                            |
| Names                 | A name that is figurative or says something the code does not do                                                                                                                                                                                                                                     | The literal technical term. Apply inside one file, and return a cross-file rename                                                                              |

### 3. Fix size and cycles

- **Function over the limit.** Extract steps that have a name, an input and a result. If no such
  step exists, such as a flat dispatch or a state machine, leave it and report why.
- **File over the limit.** Split it when it has one clear seam, a group of definitions that the
  rest uses through a few names, and update the callers inside the project. Never cut a cohesive
  unit to pass the count. More than one reasonable seam, or a move across directories, is a decision.
- **Cycle.** Break it when an edit inside the existing files does so: remove an unused import, or
  move a definition to the module that already owns its data. Otherwise return it as a decision.

### 4. Find trade-offs

Look for an optimization, special case, internal setting or internal compatibility path whose
removal or narrowing would delete a whole code path, type, parameter or file. Check who uses it in
callers, tests, docs and configuration. Offer it only when the saving is that large. When a user
would notice the loss, as with a feature, command or user-facing option, it belongs to
`improve-product`: name it in the report and do not offer it.
State each one as:

| Field    | Content                                                              |
| -------- | -------------------------------------------------------------------- |
| Given up | The exact behavior or flexibility lost, and who uses it today        |
| Simpler  | The branches, parameters, types, files and approximate lines removed |
| Options  | Drop it, narrow it, or keep it, with a recommendation                |

## Verify

Repeat the measurement with the same method, and compare each affected function's contract before
and after. Review the diff hunk by hunk and restore any hunk that cites no criterion.

## Report

- Files, functions and cycles over the limit at the start and at the end, and for each one that
  remains, whether it is cohesive, exempt or waiting on a decision. Test files in a separate list.
- Fixes applied, grouped by criterion.
- Trade-offs offered, in the format of step 4.
