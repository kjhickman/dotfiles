---
name: grill-me
description: A relentless interview to sharpen a plan or design.
disable-model-invocation: true
---

Interview the user relentlessly until you reach a shared understanding of their plan, decision, or idea. Map this as a **design tree**: every decision branches into the decisions that hang off it.

Work the tree in **rounds**. The **frontier** is every decision whose prerequisites are already settled: the questions you can ask _now_ without guessing at answers you haven't heard yet. Ask the whole frontier in one round, then wait for the user's answers before the next round.

## Asking a round

Ask every question through your structured question tool, the one that shows the user selectable options. The questions themselves always go through the tool.

- Put the whole round in one tool call. If the tool limits how many questions one call can hold, split the round over consecutive calls.
- Give each question a short header naming the decision, and a body with the context needed to answer it.
- Make your recommended answer the first option, end its label with "(Recommended)", and put the reasoning in its description. Follow it with the real alternatives, each with a description of its trade-off.
- For an open-ended question, offer 2–4 concrete candidate answers. The user can still type their own.
- Set the multi-select flag only when the options are genuinely combinable.
- When a question needs more context than fits in its body (a code snippet, a comparison table), write that context in a short message just before the tool call, labelled with the question's header.

If no question tool is available, say so once and ask the round as numbered text instead:

```
❓ **Q1** - **<question title>**: <question body, including the choices>

➡️ <your recommended answer>

---

❓ **Q2** - ...
```

In text rounds, word each question so "yes" accepts your recommended answer.

## Moving the frontier

Each round the user answers reshapes the tree: settled decisions push the frontier outward and unblock questions that depended on them. Recompute the frontier and ask the next round. A question whose answer depends on another question still open in this round belongs to a _later_ round.

Finding _facts_ is your job, never the user's. When a frontier question needs a fact from the environment (filesystem, tools, docs), dispatch a subagent with a fresh context window to find it; never ask the user for anything you could look up yourself. A running exploration is an unsettled prerequisite: only the questions downstream of it wait for the subagent to report, so ask the rest of the frontier now. The _decisions_ are the user's: put each to them and wait.

## Finishing

The session is done when the frontier is empty: every branch of the design tree visited, nothing left silently assumed. Summarize the settled decisions in a message, then confirm through the question tool that you've reached a shared understanding, with "Yes, that's everything" as the recommended option and "No, keep going" as the alternative. Act on the plan only after the user confirms.
