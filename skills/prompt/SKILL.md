---
name: prompt
description: Apply the uncontroversial findings from a code review, audit, or list of recommendations, and ask the user each decision that is theirs to make with the harness's question tool (ask, prompt or modal). Invoke whenever the user prompts with exactly "prompt", or asks to fix the non-controversial issues and be asked about the rest.
---

# Prompt

Apply the clear fixes from the current review, audit or recommendations without asking
for confirmation, and settle or ask the rest as `run.md` says.

## Run

Read `~/.agents/skills/improve-all/run.md` first and follow it. If it is missing, say so and stop.

The scope is the findings under discussion, not the checkout, so the Scope section and its
arguments do not apply.

- **List the findings** first, each with its location, evidence and any answer the user
  already gave. If there are none, say so and stop.
- **Tell the user** which findings are being handled, and how many.
- **Split** by independent finding. Give each sub-agent the full text of its findings, which
  it cannot see in the conversation. The main agent may apply a few mechanical edits itself.
- **Decisions:** reject a finding that the evidence shows is wrong. Settle the decisions that
  step 3 of `run.md` does not leave to the user. Ask every remaining one with the question tool,
  as `~/.agents/skills/asking-the-user.md` says. Listing the decisions in the reply does not
  ask them.

## Report

What was applied, one line per item, and what was rejected and why.
