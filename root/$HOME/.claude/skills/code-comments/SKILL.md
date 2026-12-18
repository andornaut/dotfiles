---
name: code-comments
description: Clean up or review source code comments when asked to trim noise, clarify subtle constraints, or audit comment quality. Use for comment-focused requests, not general code reviews.
---

# Code comments

A direct invocation edits comments and summarizes the result. A review-only request produces findings.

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

Split by source file, comment volume and shared context. Review every comment in each selected source file unless the user narrows the scope. Give edit workers disjoint files.

## Method

### Check accuracy and relevance

Check every comment in scope against the current code and any relevant
configuration, tests or tool behavior. Verify factual claims, including command
names, defaults, prerequisites and guarantees. Flag anything you cannot verify.

In edit mode, remove every stale, incorrect, outdated or unnecessary comment.
If it still serves a purpose, replace it with a concise, verified explanation.
In review-only mode, report each required removal or replacement.

Remove obvious descriptions, step-by-step narration, change history, routine
boilerplate, repetitive labels and commented-out dead code. Keep rationale for
subtle constraints, active workarounds and dependencies. Follow project rules
for exception markers, issue links and removal conditions.

Protect semantic directives, required legal and license notices, and comments required by tools or build output. Respect language syntax, including executable docstrings, token separators, line breaks and automatic semicolon insertion. Leave whitespace where removing a block comment would join tokens. Defer uncertain edits.

## Verify and report

Compare the integrated result with the starting working state, including
selected untracked files and the Git index. Include any committed worker changes
in the combined review. Preserve unrelated work and the initial staging state.
Use relevant project checks with the required isolation. Report scope, changes
or findings, verification and gaps. Explain any related work outside scope.

Leave the index untouched. Verify that only comments and necessary separators changed. Use language-aware checks where useful. Report significant retained exceptions and group repetitive changes.
