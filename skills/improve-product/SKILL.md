---
name: improve-product
description: Simplify the product and its user experience, so that it is consistent, intuitive and as small as possible. Covers cutting and combining features, simplifying the command line or web interface, removing concepts, options and steps, and renaming domain concepts everywhere from the interface to the code. Changes what users meet, without backward compatibility: applies every non-controversial change, cuts and trade-offs included, returns the rest as decisions for the user, and points out gaps worth closing. Invoke whenever the user prompts with exactly "improve product" or "simplify product", or asks to simplify the product, its UX, UI or CLI, improve ergonomics, cut or combine features, or make names consistent across the product. Not for simplifying code while keeping behavior; use improve-code.
argument-hint: "[changes | project | PATH...]"
---

# Improve product

Make the product consistent, intuitive and as simple as possible to use. The goal is less: fewer features, concepts, names, options, screens and steps. Apply every non-controversial change, cuts and trade-offs included, and settle or ask the rest as `run.md` says.

## Run

Read `~/.agents/skills/improve-all/run.md` first and follow it. If it is missing, say so and stop.

- **Scope:** with `changes` or `PATH`, judge the parts of the product that those files add or change. Follow each change through the whole project, because a rename or cut that stops at the scope leaves two versions of the product.
- **Split** the review by area of the product. The best simplification often spans areas, so those sub-agents only review. One sub-agent then merges and ranks the findings and settles the names, and the changes go to sub-agents with disjoint files.
- **Decisions:** changing the product is this skill's purpose, so a cut, a trade-off, or a change to a public interface, schema, config default or data format is not a decision by itself. Apply it when it is non-controversial: the evidence is clear, one outcome is plainly best, and the user would not miss what is lost. The other rows of `run.md` still hold. Return everything else, each with what is gained and lost.

  | Apply                                                                                | Decision                                                              |
  | ------------------------------------------------------------------------------------ | --------------------------------------------------------------------- |
  | Cut what is unused, or whose job another part of the product already does            | Cut something that a main job relies on, or whose use is unknown      |
  | Combine features when only a trivial difference is lost                              | Combine features when someone loses an ability they use               |
  | Trade a rarely useful option or special case for one good behavior                   | Trade away something with a real cost, or with several good outcomes  |
  | Use the established or plainly clearer name                                          | Choose between names that are equally good, or redefine a concept     |
  | Make a command, flag, label, message or screen follow the pattern that the rest uses | Change the pattern itself, the navigation or the course of a main job |

## Constraints

- **No backward compatibility.** Change the product outright. Leave no aliases, deprecated flags, fallbacks, redirects, compatibility readers or notices about the old form.
- **No built-in migrations.** When saved data or configuration must change, write a one-time migration that runs outside the product, such as a command or a throwaway script. Keep it out of the product and its startup. It backs up what it changes. Running it on real data is a decision.
- Do not weaken security, lose user data, or drop a legal or accessibility requirement to make something simpler.
- A recorded decision may also be reopened when its cost now outweighs its reason, as a decision that says what changed.
- Missing evidence of use means unknown, not unused.

## Method

### 1. State the purpose

In one or two sentences, say who the product is for and the few jobs they use it for. If the sources disagree, return that decision before going on, because every other finding depends on it.

### 2. List what users meet

Build the list from the code, not the docs: features, screens, commands, subcommands, flags, settings, defaults, modes, messages, exit codes, setup steps, recurring chores and integrations. Read commands and flags from the parser, and compare `--help` against it. Add a glossary of the domain concepts, with every name each one has in the interface, the docs, the code and the saved data.

### 3. Walk the main jobs

Follow each main job from start to finish as a user would. Include the first run, by the documented install and getting-started path, literally and in the order written, and what an operator does day to day. Use `--help`, read-only and dry-run commands, or a disposable instance, and install nothing.

Note each step, choice, term and wait, and each point where the user must guess, remember or go back. Note also each step that needs knowledge not yet given, each concept introduced before it is needed, each command whose output does not say what to do next, each task with more than one way to do it, and each thing the user must remember that the product could tell them.

### 4. Find the evidence

Look for use of each item in the user's own configuration, scripts, scheduled jobs and other repositories, then in issues, docs and Git history. Never read secrets to find out. Mark each item as used, unused or unknown, with the source.

### 5. Simplify

| Look for                                                                                                    | Simplify by                                                                                                           |
| ----------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------- |
| A part that serves none of the main jobs                                                                    | Cutting it                                                                                                            |
| Features, commands or screens that overlap                                                                  | Combining them                                                                                                        |
| A concept that users need only because of how it is built                                                   | Removing it from the interface, and from the code if nothing needs it                                                 |
| An option that nearly everyone sets the same way                                                            | Making that the behavior                                                                                              |
| A question or step that the product could answer itself                                                     | Automating it                                                                                                         |
| Something another tool the user has already does better                                                     | Handing it over                                                                                                       |
| Similar actions, flags, subcommands or messages that look, read or behave differently                       | One pattern and one grammar: verb-first acting flags, state-named modifier flags, one message shape per failure class |
| Related flags that do not combine                                                                           | Making them compose                                                                                                   |
| Behavior that differs from the standard tool (`cp`, `mv`, `ls`, `ssh`, `sudo`, git) without a stated reason | Matching the convention, because surprise is a cost                                                                   |
| Several names for one thing, or one name for several things                                                 | One literal name for each concept                                                                                     |
| A rare case that complicates the common one                                                                 | Narrowing it or moving it out of the main path                                                                        |

Prefer one change that makes several items unnecessary over several small ones. Drop a finding that only moves the complexity elsewhere.

### 6. Carry each change through

A concept has the same name everywhere: interface text, commands, flags, settings, URLs, API fields, stored data, files, modules, types, functions, variables, tests and docs. Rename or remove it in all of them in the same change, following each language's conventions for case. Keep the names that an outside system dictates only where the product talks to that system.

### 7. Note the gaps

List what is missing where a small addition would close a gap in a main job, such as a missing undo, status, default or step. An addition is always a decision. Rank gaps below the simplifications, and prefer closing a gap by removing its cause.

## Verify

- Search the whole project, including text, tests, docs, examples and file names, for every old name and removed item in each case style. Explain each one that remains.
- Follow the affected jobs again from start to finish, and look at the changed screens where there is a UI.
- Confirm that no compatibility code or migration was added to the product.

## Report

1. The purpose, and how many features, commands, options, concepts and steps there were before and after.
2. Applied: each change, what the user no longer has to deal with, what was given up, and what breaks for current users.
3. Decisions, ranked by what users gain, with the answer or as open:

   | #   | Proposal | Gain for the user | Lost, and who uses it | Evidence | Answer |
   | --- | -------- | ----------------- | --------------------- | -------- | ------ |

4. Migrations to run once, with the exact command and what it changes.
5. Gaps worth closing, one line each.
6. Items whose use is unknown, and what would settle it.
