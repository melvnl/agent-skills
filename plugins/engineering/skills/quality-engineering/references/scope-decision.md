# Scope decision

The test scope comes from signals found in discovery, the interview, and the blast radius. It never comes from the size of the diff, the name of the flow, or a default template. Start from nothing selected; each signal adds what it justifies.

## Signals and what they add

| Signal (with evidence) | Adds |
|---|---|
| Any change | static checks the project already runs (lint, type check, build) and the existing tests on the regression surface |
| No observable behavior change (logging text, internal rename, comments, refactor pinned by tests) | nothing more; confirm "no behavior change" by reading the diff, not by trusting the label |
| Log or metric content changes, and something parses it (alert, dashboard, log pipeline) | a check that the parser or alert still matches |
| New or changed rule, calculation, validation, or decision branch | unit tests per rule branch and boundary (at, just below, just above; empty, zero, max) |
| The changed function's output is consumed by other code | integration test per consumer that depends on the changed behavior |
| Contract change (API, event, file format, public type) | contract or API tests for each producer and consumer; backward compatibility case for old clients and in-flight messages |
| Persisted data changes (schema, column meaning, defaults, migration) | database tests on the real engine: migration up (and down if supported), existing-row behavior, constraints |
| State transitions change | a case per allowed and disallowed transition |
| Shared dependency reached by other flows | targeted regression for each other flow that reaches the changed behavior |
| Crosses a service, queue, or third-party boundary | failure-mode cases: timeout, error response, malformed response, retry and duplicate delivery |
| Permissions, tenancy, or personal data involved | negative cases per actor who must be denied; cross-tenant or other-user access |
| Money, counts, or irreversible actions | invariant checks: no double effect, exact amounts and rounding, idempotent retry |
| Several steps of one user journey change, or the change only shows through the assembled journey (UI wiring, cross-service orchestration) | E2E over the changed steps, from the nearest entry point to the last reached consumer |
| Several services' behavior changes together | cross-service regression on the flows that pass through all of them |
| Concurrency, ordering, or locking changes | concurrency cases: two actors on one record, out-of-order delivery |
| A stated performance, load, or latency target is affected | a measurement against that target in a non-shared environment (needs authorization) |
| Bug fix | a regression test that fails before the fix and passes after |

## Exclusion reasons

Name a reason for each plausible type you don't select. Acceptable reasons cite evidence:

- **E2E excluded:** the touched step's behavior is fully observable at its own boundary, and no other journey step changes (`blast-radius.md` flow rows 1, 3–6 unchanged).
- **Integration excluded:** no consumer depends on the changed behavior (callers listed, none read the changed field).
- **Contract excluded:** no schema, payload, or format changed (diff shows no change under `api/`, `events/`, `schemas/`).
- **Performance excluded:** no stated target exists and the change adds no loop, query, or call on a hot path.
- **Security excluded:** no permission, input-handling, or data-exposure change.

"Not needed" or "out of scope" without evidence is not a reason.

## Decision states

- **Decided:** every selected and excluded type rests on evidence or an accepted assumption.
- **Conditional:** an open unknown would add a type; the plan includes those scenarios marked "only if <condition>".
- **Blocked:** the open unknown decides between a minimal and a wide plan, or the expected behavior itself is unknown. Return to the interview.

## Calibration

These show how signals combine, not templates to copy.

**Isolated change.** A log message gains an `order_id` field. Signals: any change; log content changes; the log pipeline parses JSON fields (repo-discovered `observability/parsers.yaml`). Decision: lint and type check, existing tests on the module, one check that the parser accepts the new field, and that no personal data is added. Excluded: unit tests for behavior (none changed), integration and E2E (no consumer reads the log). One `qa-plan.md`, 2–4 scenarios.

**Business rule change.** An eligibility threshold moves from `score > 600` to `score >= 620`, and a rejection reason code is added. Signals: changed decision branch; output consumed by the notification service and the reporting export; contract adds an enum value. Decision: unit boundaries at 619, 620, 621 and the reason code; integration with each consumer; contract test that consumers accept the new enum value; regression on existing decisions. Excluded: E2E (the application form and approval steps don't change, and the decision is observable at the service boundary). Four files.

**Workflow change.** Order cancellation now releases inventory asynchronously and triggers a partial refund through the payment provider. Signals: state transitions change; queue boundary; third-party money movement; three services change together; the behavior only shows through the assembled flow. Decision: unit tests for refund calculation boundaries; contract tests for the new event; failure modes (provider timeout, duplicate event); E2E from cancellation request to refund recorded and stock restored, in an isolated environment with the provider sandbox; cross-service regression on checkout and returns, which share the inventory service. External-or-irreversible scenarios need authorization. Four files.

**No documentation.** Same signals apply; the expected behaviors come from the interview and carry the developer-stated label. If the developer can't state an expected outcome, it is an open question and its scenarios are BLOCKED, not guessed.
