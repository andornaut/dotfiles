---
name: improve-docs
description: Audit and update documentation in a software repository so it is concise, accurate and well organized. Invoke whenever the user prompts with exactly "improve docs" or "docs", or asks to update, review, tidy, or fix the docs, README, AGENTS.md, or docs/ directory.
argument-hint: "[changes | project | PATH...] [review]"
---

# Improve docs

Verify, trim and reorganize the written material maintained with the source checkout, apply the clear fixes and ask the user about the rest.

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

Split by topic or audience. Keep a claim and its canonical source with one worker. The lead coordinates moves and cross-links.

## Method

### Hard constraints

- Use commas, parentheses or separate sentences in place of em dashes.
- **No emojis** in authored prose, code comments, READMEs, or commit messages.
- Keep local instruction files outside commits. Keep committed materials free of
  references to local instructions, except functional filename uses permitted by
  the project.
- **Never delete a link because its name did not resolve.** See step 2.
- **Do not change code to match the docs** unless the user asks. When a doc and the implementation disagree, verify the
  current contract before correcting the documentation. Report discrepancies
  that may be implementation defects.

### Change only what is wrong

Do not churn prose. Rewriting a file wholesale to impose your own voice is not
an improvement, and it is expensive: a large diff buries the handful of real
corrections, makes review impossible, and rewrites history that was fine.

| Change a sentence when | Leave it alone when |
| --- | --- |
| It states something false or stale | It is accurate and clear |
| It repeats what another sentence already said | You would simply have worded it differently |
| It buries a list or table in a paragraph | Its style is not to your taste |
| It is a war story, a history, or filler | It is terse already |

Prefer targeted edits to regenerating the file. Rewrite a whole section only
when its structure is the problem, for example a wall of prose that has to
become a table. Review the integrated diff before reporting.

### 1. Inventory

Inventory the selected documentation sources, including nonignored untracked docs. Typical sources are README files, guides and references. Consult local instruction files for project conventions. Edit them only on an explicit request and follow the repository’s instruction-file rules. Treat code comments as a separate scope unless the user includes them. Keep incident and release logs in their designated workflow.

### 2. Verify every claim

This is the bulk of the work. A tidy document that lies is worse than a messy one.
Treat each factual statement as a claim to be traced to evidence.

| Claim | How to verify |
| --- | --- |
| Flags, options, defaults | Run `<cmd> --help`; read the argument parser |
| Commands in a code block | Run them, or read the script that defines them |
| File and directory paths | `ls` / `test -e` |
| Function, class, constant names | Search the source with `rg` |
| Ordering ("step 3 does X") | Read the orchestrating function top to bottom |
| Version numbers, minimum versions | Read the manifest or `__version__`; do not trust prose |
| Environment variables | Search for the lookup with `rg` |
| Behaviour claims | Run the application, ideally in a dry-run or read-only mode |
| External links | `curl -sS -o /dev/null -w '%{http_code}'` |

Record what a claim resolved to before rewriting it. A statement that cannot be
verified is either cut or marked as the uncertainty it is. Never invent a
plausible default.

**Links that fail to resolve are not dead links.** A filtering DNS resolver
answers `NXDOMAIN` or `0.0.0.0` for whole categories of domain, and DNS over
HTTPS may be blocked, so a second opinion is unavailable. Report such a link as
unverified from this host and leave it in place. Only a status code from a host
that did resolve is evidence.

### 3. Cut

Keep active docs focused on the current product. Remove stale commands,
version-specific transition tables, obsolete upgrade steps and historical
explanations. Keep compatibility and recovery instructions when readers
still need them for supported data or deployments. Keep incident history in
the designated logs. Check links before removing a section and point active
references at the current procedure.

| Cut | Keep |
| --- | --- |
| Restatement of the preceding sentence | The one statement that carries the fact |
| A sentence that only announces the next section | Section headings |
| History, migrations, "previously this used to" | The current behaviour |
| War stories: how a bug was found, what went wrong, dates, incidents | The rule, and a one-line technical reason if the mechanism is not obvious |
| Rationale for a decision nobody is questioning | Rationale for a constraint that looks wrong until explained |
| Marketing language, superlatives, "simply", "just", "powerful" | Plain description |
| Examples that repeat an earlier example's shape | The one clearest example |
| Anything the code already states plainly | What the code cannot state: intent, constraints, gotchas |

Prefer the precise technical term to a figurative stand-in. Write "the current
working directory", not "where you are standing".

### 4. Reorganize

- Group related statements under a heading. A document with no headings past
  the title is a document nobody can scan.
- Convert any paragraph enumerating three or more things into a table or list.
- Tables for anything with parallel structure: flags, statuses, file layouts,
  comparisons, per-ecosystem behaviour.
- Lead each section with the fact, then the qualification. Not the reverse.
- One concept per section. If a section needs "also" three times, split it.

### 5. Divide by audience

| File | Audience | Contains |
| --- | --- | --- |
| `README.md` | Users and operators | What it does, how to install, how to run, flags, safety |
| `AGENTS.md` | Coding agents | Architecture, conventions, invariants, non-obvious constraints |
| `docs/**` | Deep dives | Detail that would bloat the README |

Keep shared facts in the canonical committed doc. Remove in-scope duplication. Keep links between committed pages.

## Verify and report

Verify navigation, moved anchors and terminology across the integrated docs. Use the project’s pinned lint and link checks. Report corrected claims and unresolved discrepancies.

Go hunk by hunk. For each one:

| Ask | Fail means |
| --- | --- |
| Which is it: a correction, a deletion, or a restructure? | You cannot name it. Revert it. |
| If a correction: what evidence did step 2 record for the new value? | You are going from memory. Re-verify or revert. |
| If a restructure: is every fact from the old text still present? | List them both ways and diff the lists. A dropped fact is the classic cost of turning prose into a table. |
| If a deletion: was the cut text genuinely redundant, or only long? | Long is not redundant. Put it back. |
| Does the new text read correctly to someone who does not know the project? | Ambiguity you can only resolve because you just read the source. |
| Did you add a claim the old text did not make? | New claims need the same evidence as corrections. Nothing invented to fill a table cell. |
