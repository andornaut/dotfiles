# Asking the user

Shared by the skills in this directory that ask the user.

A decision is asked with a tool call, which opens a question (ask, prompt or modal) that the
user answers. A question written in a reply does not count. Call the tool of your harness:

| Harness      | Question tool                                     |
| ------------ | ------------------------------------------------- |
| Claude Code  | `AskUserQuestion`                                 |
| Codex        | `request_user_input`                              |
| Mistral Vibe | `ask_user_question`                               |
| Pi Roam      | `pi__things__workspace__ask`, called in code mode |

In Pi Roam the tool is not in the top-level tool list. Run this in `codemode`, one call per
decision:

```js
await tools.pi__things__workspace__ask({ question, choices, why });
```

It returns a receipt at once, and the answer arrives later as a message. The receipt is not an
answer: wait for the answer before acting on the decision.

Give two to four options with the recommendation first. Only when no question tool is available,
end the reply with the question under **Decision required**.

In a subagent, never ask the user. Finish independent work, then return each question to the
parent agent with your recommendation and options, and tell it to ask the user with its question tool.
