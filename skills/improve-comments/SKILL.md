---
name: improve-comments
description: Clean up source code comments. Invoke whenever the user prompts with exactly "improve comments" or "code-comments", or asks to trim comment noise, clarify subtle constraints, or audit comment quality. Not for general code reviews, nor for documentation files; use improve-docs.
argument-hint: "[changes | project | PATH...]"
---

# Improve comments

Correct, clarify and trim source comments, apply the clear fixes and settle or ask the rest as `run.md` says.

## Run

Read `~/.agents/skills/improve-all/run.md` first and follow it. If it is missing, say so and stop.

- **Split** by source file, comment volume and shared context.
- **Decisions:** return any comment whose claim you cannot verify, and any edit that might affect a tool.

## Constraints

- Protect semantic directives, required legal and license notices, and comments required
  by tools or build output.
- Respect language syntax, including executable docstrings, token separators, line breaks
  and automatic semicolon insertion. Leave whitespace where removing a block comment would
  join tokens.
- Change only comments and necessary separators.

## Method

1. Check every comment in scope against the current code and any relevant configuration,
   tests or tool behavior, including command names, defaults, prerequisites and guarantees.
2. Remove every stale, incorrect or unnecessary comment. If it still serves a purpose,
   replace it with a concise, verified explanation.
3. Remove obvious descriptions, step-by-step narration, change history, routine
   boilerplate, repetitive labels and commented-out dead code.
4. Keep rationale for subtle constraints, active workarounds and dependencies. Follow
   project rules for exception markers, issue links and removal conditions.

## Verify

Confirm that only comments and necessary separators changed, with language-aware checks
where useful.

## Report

Significant comments kept on purpose, with repetitive changes grouped.
