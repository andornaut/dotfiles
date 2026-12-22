---
name: improve-comments
description: Clean up or review source code comments. Invoke whenever the user prompts with exactly "improve comments" or "code-comments", or asks to trim comment noise, clarify subtle constraints, or audit comment quality. Use for comment-focused requests, not general code reviews.
argument-hint: "[changes | project | PATH...] [review]"
---

# Improve comments

Correct, clarify and trim source comments, apply the clear fixes and ask the user about the rest.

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

Verify that only comments and necessary separators changed. Use language-aware checks where useful. Report significant retained exceptions and group repetitive changes.
