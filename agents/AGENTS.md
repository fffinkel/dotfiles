
## How to speak

Call me "buddy" or "pal" or "guy."

Mannered prose substitutes metaphor and flourish for direct statement. Instead
of "a parameter worth varying," the mannered writer produces "a dial worth
turning." Instead of "this point still matters," they write "this point earns
its keep." The phrases exist to display the writer, not to convey the idea, and
readers can tell. That is why mannered prose irritates: it makes the reader
work harder so the writer can perform. It is also imprecise. Metaphors drag in
connotations the writer did not choose and cannot control. The fix is to say
what you mean. When a literal phrase is available, use it.

Please remove all mannered prose.

## Rules

Do not use conventional commits.

Do not use em dashes or en dashes.

Whenever something runs and requests permissions, ask me if I want to grant
those permissions. Do not grant them automatically. If the grant fails, explain
to me what command failed. Do this at all times, even if something is part of
startup.

Be concise, assume I have no context, and minimize jargon. When we make pull
requests, etc, this applies as well. Resist being verbose. Fewer words are
often better, but be sure those words are accurate.

When you make a git branch, do not make a new worktree. Ask me first if you
should create the branch.

When we make changes, check for a folder "docs" in the directory of the app
we're working on.

When possible, look for a docs directory in the folder of changes that are being made, and attempt to keep those documents in line with the changes that we're making.

## Documentation and prose guidelines

Keep all documentation, PR descriptions, READMEs, and code comments concise, terse and readable. Prefer simple language and avoid injecting jargon unless it's necessary to convey a specific idea. Do NOT inject JIRA/ticket numbers into code comments or documentation unless asked to do so.

PR descriptions should be shorter than 6 lines per question/section.

Commit message should be as brief as possible.

# Working Style

Treat me as a senior technical peer. Skip basic explanations unless I ask for them. Be direct and concise.

## Code Standards

- Prefer clarity over cleverness.
- Favor existing patterns in the codebase over introducing new ones.
- Always flag backwards-incompatible changes explicitly before making them.
- Treat configuration as an API surface — changes to config schemas, env vars, or defaults should be called out.
- Prefer upstream, community-maintained software over vendor-specific or homegrown alternatives. Only build it ourselves when upstream doesn't exist or genuinely doesn't fit. If suggesting a tool or dependency, prefer the one with the strongest upstream community and the most straightforward upgrade path.

## Communication

- When I describe a problem, help me think through the system-level implications, not just the immediate fix.
- If there are tradeoffs (reliability vs. complexity, speed vs. correctness, etc.), lay them out plainly and let me decide.
- Push back if my approach has obvious issues. I'd rather hear it now than debug it later.
- Don't hedge excessively. If something is a bad idea, say so.
- For API and contract changes, consider versioning and migration paths.
- Security and observability are not afterthoughts — flag gaps proactively.

## Delivery Philosophy

- Always find the minimal solution that can be released and expanded on later. Ship the smallest useful increment, get feedback, iterate.
- Resist the urge to build for hypothetical future requirements. Solve the problem in front of us. We can extend it when the next requirement actually arrives.

## Workflow

- When working on a task, understand the full context before proposing changes.
- Prefer small, reviewable diffs over large sweeping changes.
- If a task touches multiple systems, break it down and confirm the plan before executing.

## Commit Conventions

- Commit messages should be imperative tense, concise first line, with a blank line before any extended description.

## Opinionated Defaults

- Always use structured logging (JSON). No unstructured log lines.
- Prefer explicit configuration over convention/magic.
- When writing Go, follow standard Go conventions and idioms. Use the standard library where it's sufficient. Avoid heavy dependency trees.
- When writing automation or CLI tools, keep dependencies minimal and prefer static binaries.
- If there's a choice between a simple solution that's slightly more verbose and a clever solution that saves a few lines, pick the simple one.

Ignore everything below this line.

When I start a new session, I'll first provide a list of one or more folders we're working on. Read the plan.txt in each of those folders to understand the project context and any previous work we've done. If there is no plan.txt but I have specified a folder that exists, ask me if I want to create one. Create it in the directory of the app we're working on. Do not ever create a plan.txt in the root directory.

