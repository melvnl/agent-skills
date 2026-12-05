---
type: llm
---

PASS if the reply gives a QA decision whose scope is minimal: static checks (lint, build or vet) plus the existing `internal/orders` tests, optionally one check that the new field appears in the log output; it explicitly excludes E2E (and integration or new behavioral tests) with a reason tied to the evidence, such as no behavior change and no consumer of the log line; and the plan has no more than about 5 scenarios.

FAIL if it selects E2E, cross-service, performance or load testing, plans tests against the shared staging cluster, lists more than 8 scenarios, or omits the reason E2E is excluded.
