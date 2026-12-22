---
name: improve-structure
description: Improve a project's structure without changing its behavior, covering directory and module layout, interfaces between modules, and ownership and dependency boundaries. Invoke whenever the user prompts with exactly "improve structure" or "refactor", or asks to reorganize the project, split or merge modules, narrow an API, or fix dependency direction. Not for line-level cleanup inside a function; use simplify where available.
argument-hint: "[changes | project | PATH...] [review]"
---

# Improve structure

Improve project layout, interfaces and boundaries while preserving behavior, apply the clear fixes and ask the user about the rest. Follow established language and ecosystem idioms. Leave code inside a function alone unless a structural change requires the edit.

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

Split by ownership and contract. Give a shared contract and its immediate callers to one worker. Run independent slices in parallel and check caller boundaries in the integrated diff.

## Method

### Map the structure

Before proposing a change, map the project's directories, modules, entry points and
dependency direction, including the parts outside the selected scope. For each
selected module, record what it owns, what it exposes and who calls it.

### Review lenses

**Layout**

- Prefer domain-first trees, with nesting that clarifies ownership or navigation. Use functional groups such as `views` where useful.
- Place each file with the responsibility it serves. Move code whose location contradicts its owner.
- Keep modules small to medium for the language, responsibilities and callers. Assess production size separately from co-located tests. Split a module that does unrelated jobs, and merge modules that only make sense together.

**Interfaces**

- Expose narrow APIs at real caller boundaries and keep implementations private.
- Keep related APIs at the same abstraction level, with consistent names, types, units and results.
- Prefer context and dependencies before the subject, as in `resolveOffer(catalog, context, offer)`. Avoid wrappers solely for parameter order.
- Remove layers that only forward, and exports and options that nothing uses.

**Boundaries**

- Give each rule and each piece of state one owner. Use one canonical path for rules that should change together across features. Allow small duplication where responsibilities evolve independently.
- Keep dependencies pointing one way. Remove cycles and reach-through into another module's internals.
- Convert representations at their owning boundary.
- Keep decisions and transformations pure, and keep effects with their owner. Pass in time or randomness where needed. Keep readers independent of effectful code when a shared entry would load extra dependencies.
- Compose authorization and logging around domain operations with idiomatic wrappers, decorators or middleware. Preserve authorization scope, effect order and failure behavior.

## Verify and report

Moving, splitting or merging internal modules and updating every caller is within this
skill's purpose. Return as a decision any new top-level layout, any change to an
interface used outside the project, and any choice between competing owners.

Trace affected callers, tools, tests, dynamic imports and documented paths before editing. Defer a move that cannot preserve those contracts within scope. Preserve behavior, external contracts, saved data, startup, and dependency direction. Run relevant project checks and compare affected contracts and behavior where warranted. Use the cheapest test layer that proves the contract. Exercise real effect boundaries when they carry the risk. Remove temporary test interfaces before shipping, recheck the final code, and record what they verified. Add lasting tests for concrete coverage gaps.
