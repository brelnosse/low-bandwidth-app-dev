# low-bandwidth-app-dev

A skill for AI coding agents that helps applications work on 2G, 3G and unstable networks.

It inspects your project, finds which requirements apply, audits the code, proposes a plan, and can implement changes after your approval. It covers offline use, data sync, retries, duplicate prevention, security and testing, and ends with a compliance report.

The skill itself is written in French.

## Install

Copy the `skills/low-bandwidth-app-dev` folder into `.claude/skills/` in your project.

Then ask your agent: "Apply low-bandwidth-app-dev in audit mode".

## Requirements

- An AI coding agent that supports skills and can read your project files.
- A terminal and your project's dependencies, so the agent can run tests.
- Optional: PowerShell to run the report checker (`pwsh` on Linux and macOS).

## Modes

| Mode | What the agent does |
|---|---|
| Advice | Answers design questions, without a repository |
| Audit | Inspects, profiles, audits and plans. No code changes |
| Apply | Also implements, tests and writes the compliance report |

Start with audit mode.

## How it works

1. **Inspect** the stack, data flows and existing tests.
2. **Profile** the project: payments, writes, offline use, accounts, media, background jobs. You validate the profile before the audit.
3. **Audit** the requirements that apply.
4. **Plan** the changes. You approve the plan before any implementation.
5. **Implement** in small batches.
6. **Test** network cuts, slow networks and regressions.
7. **Report** the status of each requirement, with evidence.

The deliverables are written to `docs/conformite/` in your project.

## Report checker

From the root of your project:

```bash
pwsh .claude/skills/low-bandwidth-app-dev/scripts/verifier-rapport.ps1 -Strict
```

On Windows PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -File .claude\skills\low-bandwidth-app-dev\scripts\verifier-rapport.ps1 -Strict
```

Exit codes: `0` means the report is well formed, `1` means errors were found, `2` means critical requirements are still open.

The checker validates structure, metadata and file paths. It cannot prove that a test was really run.

## Safety

The skill tells the agent to respect your project rules, never test against production, and never copy secrets into reports. These are instructions, not technical guarantees. Work on a separate branch and review the diff before merging.

## Project structure

```
skills/low-bandwidth-app-dev/
├── SKILL.md        Workflow and rules
├── references/     Technical requirements by topic
├── assets/         Report, profile and evidence templates
└── scripts/        Report checker
```

## Status

Experimental. The report checker was tested with PowerShell 7 on Linux. Not yet tested with Windows PowerShell 5.1, on macOS, or with an agent on a real project.

## License

MIT