---
name: retro
description: "Conduct a retrospective on a coding session."
disable-model-invocation: true
---

The user has asked for a **retrospective**. You are suggesting improvements to the coding agent's **environment** to improve future runs.

## Steps

1. Read the primary sources for the session the user specifies. This may mean searching through session logs on this machine. If the user doesn't specify a session, default to the current one.

2. Look for candidates for improvement in these categories.

- **Navigation**: how easy was it for the agent to find the right files? Are there hidden dependencies between files? Would a **navigation pointer** make it easier? _Use when_ the session took a long time to find a piece of information.
- **Automated checks**: are there automated checks that could catch errors the agent made? Linting, typing, tests, filesystem linters? Read the repo's own check commands first (its build-tool `lint`/`check`/`test` scripts, its CI pipeline), so a check that already exists but sits unwired or silently broken is the finding, not a reinvention. A repo with no **guardrail** (no pre-commit hook and no CI job running its lint/typecheck/test command) is itself a finding: an un-linted repo is a standing missed opportunity, not a neutral default. _Use when_ the agent made a mistake an automated check could have caught, or the repo has no guardrail at all.
- **Coding standards**: should a new rule be enforced, or an existing one removed or clarified? Classify the violation first: a **mechanical** one (a fixed syntactic pattern, a banned API, an import shape, a file-location rule) gets a deterministic check, full stop: a custom rule in the repo's own linter, a new pre-commit hook, or a new CI job, whichever the repo's language and existing guardrail make cheapest. Default to building the check over writing the rule. Reserve written rules for genuine **judgement calls** (cross-file consistency, "matches the surrounding style," anything no guardrail could ever substitute for), and put them in the repo's review guidance (see Reference). _Use when_ the agent or the review step missed a mistake.
- **AGENTS.md**: are there steering instructions that should move to review guidance or automated checks instead? _Use when_ the AGENTS.md / CLAUDE.md file is particularly large, in the repo OR the user's global scope.
- **Tool economy**: did the agent make expensive tool calls that could be streamlined? Is there any custom tooling (CLIs, MCPs) that is particularly token-inefficient? _Use when_ the agent made an expensive tool call.
- **No-ops**: look for instructions in steering files that don't modify the agent's behavior. _Use when_ the steering files are large and unwieldy.
- **Information access**: look for opportunities to increase the agent's access to information. Teeing dev server logs, readonly access to third-party services. _Use when_ a crucial piece of information was not available to the agent.

3. Present these candidates to the user, in order of severity. For each one that changes a steering file, follow the writing principles in Reference.

## Reference

### Where things go

- `AGENTS.md` / `CLAUDE.md`: pushed into the context window of every agent working in the repo. Use them sparingly, mostly for **navigation pointers** to other files.
- **Review guidance**: wherever the repo keeps the rules a reviewer checks (a review skill or prompt, `CONTRIBUTING.md`, a PR checklist, a standards doc). If the repo has a review step, judgement-call rules belong there, because the reviewer sees only the diff and has room for them, while the implementing agent is busy exploring and debugging. If the repo has no review guidance, say so and recommend where it should live; AGENTS.md is the last resort.
- **Docs**: reference files reached through pointers from other files. Look for existing docs before writing new ones.
- **Skills**: a skill's description sits in the agent's context, so use skills for reference material the agent should reach on its own, or for user-invoked commands.

### Writing steering files

- **Context load**: every line of an always-loaded file (AGENTS.md, a skill description) costs tokens and attention on every turn. Spend it only on pointers and rules that change behavior.
- **Pointers**: a pointer's wording decides when the agent reaches the material. Name what the material is and each distinct situation that should trigger it, with the leading word first. Sharpen a weak pointer before inlining its target.
- **No-ops**: an instruction the agent already follows by default pays load to say nothing. Delete the whole sentence.
- **Positive phrasing**: state the target behavior. A prohibition makes the banned behavior more available; keep one only as a hard guardrail, paired with what to do instead.
- **Single source of truth**: keep each rule in one place, so changing it is a one-place edit.
- **Environment over cache**: leave out what the agent can find by looking (build scripts, config, directory layout, `--help` output). Write down what it can't: unwritten conventions, the reason behind a choice, gotchas no config reveals.
- **Progressive disclosure**: inline what every task needs; move material only some tasks need into a separate file behind a pointer.
