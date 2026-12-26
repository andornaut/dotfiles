---
name: improve-docs
description: Audit and update documentation in a software repository so it is concise, accurate and well organized. Invoke whenever the user prompts with exactly "improve docs" or "docs", or asks to update, review, tidy, or fix the docs, README, AGENTS.md, or docs/ directory.
argument-hint: "[changes | project | PATH...]"
---

# Improve docs

Verify, trim and reorganize the written material maintained with the source checkout, apply the clear fixes and settle or ask the rest as `run.md` says.

## Run

Read `~/.agents/skills/improve-all/run.md` first and follow it. If it is missing, say so and stop.

- **Split** by topic or audience. Keep a claim and its canonical source with one sub-agent. The
  main agent coordinates moves and cross-links.
- **Decisions:** return any statement you can neither verify nor safely cut, and any disagreement
  that may be a defect in the code.

## Constraints

- **Never delete a link because its name did not resolve.** See step 2.
- **Do not change code to match the docs** unless the user asks. When they disagree,
  verify the current contract before correcting the documentation.
- **Edit agent instruction files only on an explicit request.**
- **Change only what is wrong.** A large diff buries the real corrections.

## Method

### Decide what to change

| Change a sentence when                        | Leave it alone when                         |
| --------------------------------------------- | ------------------------------------------- |
| It states something false or stale            | It is accurate and clear                    |
| It repeats what another sentence already said | You would simply have worded it differently |
| It buries a list or table in a paragraph      | Its style is not to your taste              |
| It is a war story, a history, or filler       | It is terse already                         |

Prefer targeted edits to regenerating the file. Rewrite a whole section only
when its structure is the problem, for example a wall of prose that has to
become a table.

### 1. Inventory

Inventory the selected documentation sources, including nonignored untracked docs. Typical sources are README files, guides and references. Consult local instruction files for project conventions. Treat code comments as a separate scope unless the user includes them. Keep incident and release logs in their designated workflow.

### 2. Verify every claim

This is the bulk of the work. A tidy document that lies is worse than a messy one.
Treat each factual statement as a claim to be traced to evidence.

| Claim                             | How to verify                                               |
| --------------------------------- | ----------------------------------------------------------- |
| Flags, options, defaults          | Run `<cmd> --help`; read the argument parser                |
| Commands in a code block          | Run them, or read the script that defines them              |
| File and directory paths          | `ls` / `test -e`                                            |
| Function, class, constant names   | Search the source with `rg`                                 |
| Ordering ("step 3 does X")        | Read the orchestrating function top to bottom               |
| Version numbers, minimum versions | Read the manifest or `__version__`; do not trust prose      |
| Environment variables             | Search for the lookup with `rg`                             |
| Behaviour claims                  | Run the application, ideally in a dry-run or read-only mode |
| External links                    | `curl -sS -o /dev/null -w '%{http_code}'`                   |

Record what a claim resolved to before rewriting it. A statement that cannot be
verified is either cut or marked as the uncertainty it is. Never invent a
plausible default.

**A link that fails to resolve is not a dead link.** Report it as unverified from this
host and leave it in place. Only a status code from a host that did resolve is evidence.

### 3. Cut

Keep active docs focused on the current product. Remove stale commands,
version-specific transition tables, obsolete upgrade steps and historical
explanations. Keep compatibility and recovery instructions when readers
still need them for supported data or deployments. Keep incident history in
the designated logs. Check links before removing a section and point active
references at the current procedure.

| Cut                                                                 | Keep                                                                      |
| ------------------------------------------------------------------- | ------------------------------------------------------------------------- |
| Restatement of the preceding sentence                               | The one statement that carries the fact                                   |
| A sentence that only announces the next section                     | Section headings                                                          |
| History, migrations, "previously this used to"                      | The current behaviour                                                     |
| War stories: how a bug was found, what went wrong, dates, incidents | The rule, and a one-line technical reason if the mechanism is not obvious |
| Rationale for a decision nobody is questioning                      | Rationale for a constraint that looks wrong until explained               |
| Marketing language, superlatives, "simply", "just", "powerful"      | Plain description                                                         |
| Examples that repeat an earlier example's shape                     | The one clearest example                                                  |
| Anything the code already states plainly                            | What the code cannot state: intent, constraints, gotchas                  |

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

| File        | Audience            | Contains                                                       |
| ----------- | ------------------- | -------------------------------------------------------------- |
| `README.md` | Users and operators | What it does, how to install, how to run, flags, safety        |
| `AGENTS.md` | Coding agents       | Architecture, conventions, invariants, non-obvious constraints |
| `docs/**`   | Deep dives          | Detail that would bloat the README                             |

Keep shared facts in the canonical committed doc. Remove in-scope duplication. Keep links between committed pages.

## Verify

Verify navigation, moved anchors and terminology across the combined docs. Use the project's pinned lint and link checks.

Go hunk by hunk. For each one:

| Ask                                                                        | Fail means                                                                                                |
| -------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------- |
| Which is it: a correction, a deletion, or a restructure?                   | You cannot name it. Revert it.                                                                            |
| If a correction: what evidence did step 2 record for the new value?        | You are going from memory. Re-verify or revert.                                                           |
| If a restructure: is every fact from the old text still present?           | List them both ways and diff the lists. A dropped fact is the classic cost of turning prose into a table. |
| If a deletion: was the cut text genuinely redundant, or only long?         | Long is not redundant. Put it back.                                                                       |
| Does the new text read correctly to someone who does not know the project? | Ambiguity you can only resolve because you just read the source.                                          |
| Did you add a claim the old text did not make?                             | New claims need the same evidence as corrections. Nothing invented to fill a table cell.                  |

## Report

Corrected claims with their evidence, and unresolved discrepancies.
