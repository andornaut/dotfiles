---
name: improve-docs
description: Audit and update the documentation in a software repository so it reads naturally and is accurate, concise and well organized. Invoke whenever the user prompts with exactly "improve docs" or "docs", or asks to update, review, tidy, or fix the docs, README, AGENTS.md, or docs/ directory. Not for comments in source code; use improve-comments.
argument-hint: "[changes | project | PATH...]"
---

# Improve docs

Read and follow `~/.agents/skills/improve-all/run.md` first. If it is missing, say so and stop.

- **Split** the work by topic or audience. Assign each claim and its canonical source to the same sub-agent. The main agent coordinates moves and cross-links.
- Under **Decisions**, return any statement you can neither verify nor safely remove and any discrepancy that may indicate a defect in the code.

## Method

### 1. Inventory the documentation

List the README files, guides, references and other documentation in scope, including untracked files that Git does not ignore. Leave code comments to `improve-comments` unless the user includes them, and incident and release logs to their designated workflows.

Read local instructions for project conventions. **Edit agent instruction files only if the user explicitly asks.**

### 2. Verify every claim

Expect to spend most of the review checking facts. For each claim, record what you verified and the supporting evidence before you rewrite it.

| Claim                                | How to verify it                                                          |
| ------------------------------------ | ------------------------------------------------------------------------- |
| Flags, options and defaults          | Run `<cmd> --help` and read the argument parser.                          |
| Commands in code blocks              | Run the commands or read the script that defines them.                    |
| File and directory paths             | Use `ls` or `test -e`.                                                    |
| Function, class and constant names   | Search the source with `rg`.                                              |
| Order of operations                  | Read the function that controls the sequence from start to finish.        |
| Version numbers and minimum versions | Check the manifest or `__version__` directly instead of relying on prose. |
| Environment variables                | Use `rg` to find where the code reads each variable.                      |
| Behavior                             | Run the application, preferably in dry-run or read-only mode.             |
| External links                       | Run `curl -sS -o /dev/null -w '%{http_code}'` for each URL.               |

Correct false or outdated claims. If you cannot verify a claim, remove it when safe or state what remains uncertain. Never guess a default.

**Never delete a link because its hostname failed to resolve.** Report it as unverified from this host. Only an HTTP status code from a host that resolved counts as evidence.

When the code and documentation disagree, confirm the current contract before correcting the documentation. **Never change code to match the documentation unless the user asks.**

### 3. Remove outdated and unnecessary material

Before removing a section, check links to and from it. Update active references to point to the current procedure.

- Remove stale commands, version-specific transition tables and obsolete upgrade steps. Keep compatibility and recovery instructions that readers still need for supported data or deployments.
- Describe the current behavior or rule. Omit historical explanations, including past migrations, incident dates and accounts of how someone found a bug or what went wrong.
- Give a one-line technical reason only when the mechanism is unclear or a constraint seems wrong without an explanation.
- Omit what the code already makes clear. Explain the intent, constraints and pitfalls readers cannot infer from it.
- Keep section headings and remove sentences that merely announce the next section.
- When several examples follow the same pattern, keep the clearest one.

### 4. Organize the material

Keep edits focused on the specific problem. Rewrite a whole section only to fix its structure.

Group related statements under one heading per concept. State the main fact first, then give any qualifications. Split a section if it needs "also" three times.

Turn paragraphs that enumerate three or more items into lists or tables. Use a table whenever entries share the same structure, as in comparisons of flags, statuses, file layouts or behavior across ecosystems.

### 5. Write for each audience

| File        | Readers                      | Content                                                           |
| ----------- | ---------------------------- | ----------------------------------------------------------------- |
| `README.md` | Users and operators          | Purpose, installation, usage, flags and safety                    |
| `AGENTS.md` | Coding agents                | Architecture, conventions, invariants and non-obvious constraints |
| `docs/**`   | Readers who need more detail | Topics that would make the README too long                        |

Keep shared facts in the canonical committed document. Remove duplicate explanations within scope and preserve links between committed pages.

### 6. Make the prose sound natural

Read each passage as a whole. For each sentence, ask what the reader learns for the first time.

| Compare           | With                           |
| ----------------- | ------------------------------ |
| Each heading      | The opening sentence           |
| Each paragraph    | The table or example beside it |
| Each introduction | The sections it describes      |

When a fact appears more than once, even in different words, keep the clearest statement and add any details found only in the others. Remove filler.

Reword only the sentences that sound mechanical or awkward, even if they are accurate. If you cannot identify a problem beyond personal preference, revert the edit.

Write as you would to a competent colleague. Use plain, complete sentences and precise technical terms. Vary sentence length and structure, and watch for too many qualifications in one sentence. Avoid flourishes, idioms and chatty asides.

| Trap                                           | Example                                                     | Better                                                   |
| ---------------------------------------------- | ----------------------------------------------------------- | -------------------------------------------------------- |
| Restating a fact                               | "Runs are idempotent. Running it again changes nothing."    | "Running it again changes nothing."                      |
| A conclusion that repeats the point            | "This keeps the configuration consistent."                  | Omit it.                                                 |
| An unnecessary contrast                        | "The cache is a file, not a database."                      | "The cache is a file."                                   |
| A denial for emphasis                          | "Nothing else is touched, ever."                            | "It changes only `config.json`."                         |
| Attributing intentions or feelings to software | "The parser refuses to guess."                              | "The parser reports an error."                           |
| Figurative language                            | "The token lives in the keyring."                           | "The token is stored in the keyring."                    |
| A dramatic announcement or slogan              | "The catch: order matters."                                 | "Run the migrations before starting the server."         |
| Clipped fragments                              | "No daemon. No config."                                     | "It needs no daemon or configuration."                   |
| Stacked nouns                                  | "session wake delivery failure state"                       | "the session's state if the wake signal fails to arrive" |
| A group of three used as filler                | "fast, simple and reliable"                                 | Name the property that matters or omit the phrase.       |
| Marketing language and superlatives            | "Simply run our most powerful tool with just one command."  | "Run the tool."                                          |
| Inflated words                                 | "leverage", "robust", "seamless", "comprehensive", "ensure" | Write "use" or describe the specific behavior.           |
| Announcements and hedges                       | "It is worth noting that", "Note that", "generally"         | State the fact and when it applies.                      |
| A clause added with a dash or colon            | "It retries: the server may be busy."                       | "It retries because the server may be busy."             |

Keep the original wording if a rewrite would lose information. Retain contrasts that prevent common misunderstandings. Repeat a safety warning wherever readers need it.

## Verify

Check navigation, moved anchors and terminology across the combined documentation. Run the project's pinned lint and link checks.

Review each diff hunk from the perspective of someone new to the project. Resolve any ambiguity that requires knowing the source code. Revert changes you cannot classify as one of the four types below.

| Change        | What to check                                                                                                                  |
| ------------- | ------------------------------------------------------------------------------------------------------------------------------ |
| Correction    | Check the new value against the evidence from step 2. If the evidence is missing, verify the value again or revert the change. |
| Deletion      | Check that the text was unnecessary. Restore anything removed solely because it was long.                                      |
| Restructuring | List the facts in the old and new versions. Compare the lists and restore missing facts.                                       |
| Rewording     | Restore any fact, condition, limit or technical term that changed or disappeared.                                              |

Check any new claim against the same standard of evidence as a correction. Never invent a value to fill a table cell.

## Report

List each corrected claim with its evidence and describe any unresolved discrepancies.
