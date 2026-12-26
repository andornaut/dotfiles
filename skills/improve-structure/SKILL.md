---
name: improve-structure
description: Improve a project's structure without changing its behavior, covering directory and module layout, interfaces between modules, and ownership and dependency boundaries. Invoke whenever the user prompts with exactly "improve structure" or "refactor", or asks to reorganize the project, split or merge modules, narrow an API, or fix dependency direction. Not for the code inside a module, such as functions, classes, data structures and length limits; use improve-code.
argument-hint: "[changes | project | PATH...]"
---

# Improve structure

Improve project layout, interfaces and boundaries while preserving behavior, apply the clear fixes and settle or ask the rest as `run.md` says. Follow established language and ecosystem idioms. Leave the code inside a module, including unused options and the separation of computation from effects, to `improve-code` unless a structural change requires the edit.

## Run

Read `~/.agents/skills/improve-all/run.md` first and follow it. If it is missing, say so and stop.

- **Split** by ownership and contract. Give a shared contract and its immediate callers to one
  sub-agent, and check caller boundaries in the combined diff.
- **Decisions:** moving, splitting or merging internal modules and updating every caller is within
  this skill's purpose. Return any new top-level layout, any change to an interface used
  outside the project, and any choice between competing owners.

## Constraints

- Preserve behavior, external contracts, saved data and startup.
- Trace affected callers, tools, tests, dynamic imports and documented paths before
  editing. Defer a move that cannot preserve those contracts within the scope.

## Method

### 1. Map the structure

Before proposing a change, map the project's directories, modules, entry points and
dependency direction, including the parts outside the selected scope. For each
selected module, record what it owns, what it exposes and who calls it.

### 2. Review

#### Layout

- Prefer domain-first trees, with nesting that clarifies ownership or navigation. Use functional groups such as `views` where useful.
- Place each file with the responsibility it serves. Move code whose location contradicts its owner.
- Keep modules small to medium for the language, responsibilities and callers. Assess production size separately from co-located tests. `improve-code` measures the line limits. Split a module that does unrelated jobs, and merge modules that only make sense together.

#### Interfaces

- Expose narrow APIs at real caller boundaries and keep implementations private.
- Keep related APIs at the same abstraction level, with consistent names, types, units and results.
- Prefer context and dependencies before the subject, as in `resolveOffer(catalog, context, offer)`. Avoid wrappers solely for parameter order.
- Remove layers that only forward and exports that nothing uses. Keep a boundary that owns a responsibility, even with one caller.

#### Boundaries

- Give each rule and each piece of state one owner. Use one canonical path for rules that should change together across features. Allow small duplication where responsibilities evolve independently.
- Keep dependencies pointing one way. Remove cycles and reach-through into another module's internals.
- Convert representations at their owning boundary.
- Keep effects with their owner, and keep readers independent of effectful code when a shared entry would load extra dependencies.
- Compose authorization and logging around domain operations with idiomatic wrappers, decorators or middleware. Preserve authorization scope, effect order and failure behavior.

## Verify

Compare the affected contracts and behavior before and after. Use the cheapest test layer
that proves each contract, and exercise real effect boundaries when they carry the risk.
Remove temporary test interfaces. Add lasting tests only for concrete coverage gaps.

## Report

Each module moved, split or merged, with the reason, and each move deferred.
