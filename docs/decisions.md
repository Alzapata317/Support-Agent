# Decisions

Each decision the policy engine, scenarios or build depend on, with the date and the reason. Policy values live in `backend/app/policy/config.yaml`; change them there and add a row here.

## 2026-12-02 — Phase 0 defaults

| Decision | Choice | Why |
| --- | --- | --- |
| Store timezone | America/New_York | Every day count uses one clock |
| Return window | 30 days from delivery date; day 30 is inclusive, ending 23:59 store time | Matches how customers read "30 days" |
| Refund auto-approval | Up to and including $100.00, counted cumulatively per order; above that goes to staff approval | Stops a $150 refund being split into two $75 ones |
| Refund cap | Total refunds can't exceed the order total (items, shipping, tax) | Prevents over-refunding |
| Lost package | Carrier marks it lost, or 7+ full days since the last scan while in transit | Clear, testable trigger |
| Delivered but not received | Always escalate; no automatic refund or reship | Highest fraud risk and simplest to grade |
| Damaged or wrong item | Line item under $25: refund or reship, no return. $25 or more: `create_return` first, then refund or reship in the same ticket | Cheap items aren't worth return shipping |
| Reships | One per order, whatever the reason | Caps repeat claims |
| Address change, cancellation | Only while the order is unfulfilled | Can't change what has shipped |
| Post-approval follow-up | Templated message | Deterministic and free |
| Currency | USD only | One store, one currency in v1 |
| Agent model | Claude Sonnet 5.5, with Opus 5.5 as the comparison in Phase 5 | Start cheap; upgrade only if evals justify it |
| Simulator and judge model | Claude Haiku 5.5 | Keeps eval cost down |
| Shopify reship method | Zero-priced draft order (100% discount); confirm against Shopify docs in Phase 9 | Uses the standard order flow |

## Still open

- Agent run limits (`max_cost_usd_per_run`, `timeout_seconds`) are starting values; set real ones after the Phase 8 baseline.
- Eval targets (resolution accuracy, cost per ticket, turns per ticket) are set after the first baseline run, not before.
