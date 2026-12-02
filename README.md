# Support Resolution Agent

An AI support agent for online stores that resolves tickets from start to finish: it verifies the customer, investigates orders and shipments, applies store policy, takes real actions (refunds, returns, reships, address changes, cancellations) and replies. Policy is enforced in code, not in the prompt, so the agent can't break the rules even when a customer pushes it to. Refunds above a set limit wait for a human to approve them.

> **Status:** in development. Metrics, demo GIF and setup instructions will be added as each phase ships.

## What it proves

1. **Real tool use.** The agent takes actions against a store backend, not just answers questions.
2. **Safety by construction.** Every write passes through a policy engine that can allow it, send it for approval or block it. Blocked attempts are logged with the rule that stopped them.
3. **Measured reliability.** Claims are backed by evals: 150+ simulated customers across 10 categories, each with a known correct outcome, graded mostly on the final store state.

## How it works

1. A customer sends a message through the web chat.
2. A worker runs the agent loop with Claude. Each tool call is validated, checked by the policy engine, executed through the commerce backend and logged.
3. The turn ends when the agent replies or escalates to a human with a written summary.
4. Actions above the refund limit go to an approval queue in the staff console.

The same agent runs against two backends: a mock store for fast, repeatable evals, and a Shopify development store for the live demo.

## What it handles

Where is my order · package not received · damaged or wrong item · returns · refunds · address changes · cancellations · general policy questions.

## Stack

Python, FastAPI, Pydantic, SQLAlchemy and Alembic · Celery and Redis · Supabase (Postgres, Auth, Realtime) · Claude · React, TypeScript and Vite · Railway. No agent framework: the agent loop, policy engine and trace store are written by hand.

## Development

Requires [uv](https://docs.astral.sh/uv/) and Python 3.12+.

```bash
make install   # dependencies + git hooks
make check     # lint, type check, guard check and tests (same as CI)
```

Every change goes through a pull request that must pass CI. Rules for coding agents working in this repo are in [`CLAUDE.md`](CLAUDE.md).

## Policy

Store policy lives in [`backend/app/policy/config.yaml`](backend/app/policy/config.yaml). The reasoning behind each value is in [`docs/decisions.md`](docs/decisions.md).
