---
name: refactor
description: Refactor source without changing behavior. Use for source layout, module boundaries, encapsulation, dependency structure, and API consistency. Keep review-only requests read-only.
---

# Refactor

A direct invocation refactors source while preserving behavior. A review-only request produces findings. Follow established language and ecosystem idioms.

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

Split by ownership and contract. Give a shared contract and its immediate callers to one worker. Run independent slices in parallel and check caller boundaries in the integrated diff.

## Method

### Review lenses

- **Structure and ownership.** Keep modules and class interfaces small to medium for the language, responsibilities, and callers. Assess production size separately from co-located tests. Prefer domain-first trees with nesting that clarifies ownership or navigation. Use functional groups such as `views` where useful. Expose narrow APIs at real caller boundaries, keep implementations private, and keep readers independent of effectful code when a shared entry would load extra dependencies.
- **Interfaces and domain logic.** Keep related APIs at the same abstraction level with consistent types, units, and results. Convert representations at their owning boundary. Prefer context and dependencies before the subject, as in `resolveOffer(catalog, context, offer)`. Avoid wrappers solely for parameter order. Prefer pure decisions and transformations. Pass in time or randomness where needed. Use one canonical path for equivalent behavior and for rules that should change together across features. Preserve distinct idiomatic boundaries and allow small duplication where responsibilities evolve independently.
- **Effects and policy.** Keep effects with their owner. Compose authorization and logging around domain operations with idiomatic wrappers, decorators, or middleware. Keep domain policy explicit and preserve authorization scope, effect order, and failure behavior.

## Verify and report

Compare the integrated result with the starting working state, including
selected untracked files and the Git index. Include any committed worker changes
in the combined review. Preserve unrelated work and the initial staging state.
Use relevant project checks with the required isolation. Report scope, changes
or findings, verification and gaps. Explain any related work outside scope.

Trace affected callers, tools, tests, dynamic imports and documented paths before editing. Defer a move that cannot preserve those contracts within scope. Preserve behavior, external contracts, saved data, startup, and dependency direction. Run relevant project checks and compare affected contracts and behavior where warranted. Use the cheapest test layer that proves the contract. Exercise real effect boundaries when they carry the risk. Remove temporary test interfaces before shipping, recheck the final code, and record what they verified. Add lasting tests for concrete coverage gaps.
