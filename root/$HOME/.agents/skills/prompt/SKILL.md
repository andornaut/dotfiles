---
name: prompt
description: Apply the uncontroversial findings from a code review, audit, or list of recommendations, and put every remaining decision to the user as a prompt. Invoke whenever the user prompts with exactly "prompt", or asks to fix the non-controversial issues and be asked about the rest.
---

# Prompt

Apply the clear fixes from the current review, audit or recommendations without asking
for confirmation, and ask the user about the rest.

## Run

The main agent leads, because the findings are in its conversation and only it can ask the
user. An agent already running as a sub-agent sorts and applies the findings itself, then
returns its results.

1. **List the findings** under discussion, each with its location, evidence and any answer
   the user already gave. If there are none, say so and stop.
2. **Tell the user before starting**, in one line: which findings, and how many.
3. **Delegate** to one sub-agent, or to several in parallel for independent findings. Give
   each the path of this file, the full text of its findings, the applicable project
   instructions and disjoint files. A few mechanical edits need no sub-agent.
4. **Sort every finding.** Each sub-agent applies the clear ones and returns the rest.
   - **Apply** when the problem is real, one fix is clearly right, it is within the scope
     under discussion, it is easy to reverse, and it changes no public interface, schema,
     config default, data format, dependency or deployment.
   - **Return as a decision** when reasonable fixes lead to different outcomes, it fails any
     test above, it is a matter of taste, it rests on a premise you cannot verify, or you
     are unsure. Deleting uncommitted work is always a decision.
   - A fix that fails its checks becomes a decision, with the failure. Restore the content
     from just before the fix, never the last commit, so uncommitted work survives.
   - **Reject** a finding that the evidence shows is wrong, and report the reason.
5. **Return results.** A sub-agent never prompts the user. It returns what it applied, the
   checks run, what it rejected, and each decision with its evidence, a recommendation and
   two to four options.
6. **Check the combined result.** The main agent reviews the full diff and runs the
   project's checks. Preserve unrelated work.
7. **Ask the user.** The main agent merges duplicate decisions and puts each to the user
   with the structured question tool, recommendation first, or in text if there is none.
   Work that depends on an answer waits for it. It has a sub-agent apply the chosen
   options, then repeats the checks.
8. **Report** what was applied, one line per item, what was rejected and why, the checks
   run, and anything unresolved.
