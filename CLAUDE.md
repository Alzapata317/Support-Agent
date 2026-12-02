# CLAUDE.md

Instructions for coding agents working in this repo. Read this first.

## What this is

An AI support agent for online stores that resolves tickets end to end and takes real actions (refunds, returns, reships, address changes, cancellations). Policy is enforced in code by the policy engine, never by the prompt. See `README.md`; policy values are in `backend/app/policy/config.yaml` and the reasons for them in `docs/decisions.md`.

## Commands

- `make install` — install dependencies (uv) and git hooks
- `make check` — everything CI runs. **Run it before you say a task is done.**
- `make format` — auto-fix formatting and lint
- `make test` — tests with coverage
- `uv add <pkg>` / `uv add --dev <pkg>` — add a dependency (never edit `uv.lock` by hand)

## Workflow

1. Work on a short branch off `main`, never on `main` directly.
2. Keep each change reviewable in one sitting. If it grows past a few hundred lines, stop and split it.
3. Run `make check` and fix every failure before finishing.
4. Open a PR with `gh pr create --fill`. Do not merge it; a human reviews and merges.

## Rules that must not be broken

- **Never skip, delete or weaken a test to make CI pass.** If a test is wrong, say so and explain why instead of changing it quietly.
- Adding `pytest.skip`, `xfail`, `# type: ignore`, `noqa`, `@ts-ignore` or `eslint-disable` needs a `why:` comment on the same line. CI fails otherwise.
- No `Any` to silence mypy. Fix the types.
- Money is always `Decimal` with a currency code. Never `float`. In YAML, money is a quoted string.
- Every datetime is timezone-aware. Day counts use the store timezone from `config.yaml`.
- Policy numbers come only from `config.yaml`. Never hardcode a limit, window or threshold.
- Only Alembic changes the database schema. Only one branch at a time may add a migration.
- Tools return `{status, data, message}`. Errors are returned to the model, never raised into the agent loop.
- Never return payment details from any tool. Never log personal data beyond what debugging needs.
- Don't add a dependency without saying why in the PR description.
- No agent frameworks, vector databases or third-party tracing tools. The agent loop and trace store are hand-written on purpose.

## Layout

```
backend/app/      api/ agent/ policy/ commerce/ carrier/ db/ workers/
backend/tests/    pytest; contract tests in tests/contract/
backend/evals/    scenarios, simulator, grader, runner
web/              Vite + React + TypeScript
docs/             decisions.md, architecture.md, writeup.md
```

## Tests

- The policy engine needs 100% branch coverage, including boundary cases (day 30 vs. 31, $100.00 vs. $100.01, 23:59 store time).
- Mark tests that hit Shopify `@pytest.mark.shopify`; they never run on PRs.
- Use an injected clock, never `datetime.now()` inside policy rules.
