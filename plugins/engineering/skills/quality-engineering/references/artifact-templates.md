# Artifact templates

Fill only what applies; delete empty sections. Link existing project documents instead of copying them. Another engineer or agent must be able to run the plan from these files without repeating the interview.

For a minimal scope, write one `qa-plan.md` with the headings `Summary`, `Blast radius`, `Decision`, and `Test plan`, each using the matching template below in short form.

## qa-summary.md

```markdown
# QA summary: <change>
Mode: planning | post-implementation   Change: <branch / PR / range / description>   Date: <YYYY-MM-DD>
Type: bug fix | feature | refactor | optimization | infrastructure | configuration | dependency

## Business context
<process, purpose, consumers, outcome; 3–6 lines>

## Current behavior
<how it works today; what is wrong or missing>

## Intended behavior
| ID | Expected behavior | Source |
|---|---|---|
| EB-1 | an order discount is rounded once, at order level, half-up to 2 places | developer-stated (Q3) |
| EB-2 | refunds use the same rounding as the original charge | open question Q-2 |
Must not change: <behaviors that stay exactly as they are>
Must never happen: <invariants>

(In a factory repo, cite the spec's `AC-n` instead and add `EB-n` only for behavior the spec doesn't state.)

## Documentation found
| Document | Status | Note |
|---|---|---|
| docs/pricing.md | outdated | says line-level rounding; code is order-level after this change |
| — | missing | no doc for refund calculation |

## Facts
| Fact | Label | Evidence |
|---|---|---|
| finance export reads discount_total | repo-discovered | jobs/export.ts:54 |

## Open questions
- Q-2: should refunds use order-level rounding? Blocks CHK-8.
```

## blast-radius.md

```markdown
# Blast radius: <change>

## Flow
<flow table from blast-radius reference § 2, changed steps marked>

## Impact
| Category | Item | Evidence | Confidence | Risk |
|---|---|---|---|---|
| Direct | discount rounding | src/pricing/discount.ts:41-77 | high | high: money |
| Downstream | invoice PDF | invoices/render.ts:30 reads discount_total | high | medium |

## Regression surface
Existing tests: <paths and counts, confirmed to exercise the reached paths>
Uncovered reached paths: <list>

## Developer description vs diff
<mismatches found, or "none">
```

## qa-decision.md

```markdown
# QA decision: <change>
Classification: <type>, risk <high/medium/low>   Decision: decided | conditional | blocked

## Selected
| Test type | Signal | Evidence |
|---|---|---|
| Unit boundaries | rounding rule changed | discount.ts:58 |

## Excluded
| Test type | Reason |
|---|---|
| E2E | checkout UI and payment steps unchanged (flow rows 1, 3); discount observable at the pricing boundary |

## Risks and assumptions
- <risk or assumption, and what it affects>

## Recommendation
<one paragraph: what must pass before release, what remains unverified and who accepts it>
```

## test-plan.md

```markdown
# Test plan: <change>

## Scenarios
| ID | Scenario | Verifies | Priority | Type | Component / step | Side effects | Automation |
|---|---|---|---|---|---|---|---|
| CHK-1 | order total 10.005 rounds to 10.01 | EB-1 | high | unit | pricing (step 2) | read-only | automated, new |

### CHK-1: order total 10.005 rounds to 10.01
Preconditions: <state>   Data: <synthetic data, builders or fixtures>
Steps: <numbered steps or the test command>
Expected: <observable outcome>

## Coverage
| EB / AC | Scenarios |
|---|---|
| EB-1 | CHK-1, CHK-2, CHK-3 |
| EB-2 | unverified: open question Q-2 |

## Existing tests to run
<commands, e.g. `npm test -- tests/pricing`>

## Tests to add
<scenario ids and the test file each belongs in>

## Not tested
| Item | Why |
|---|---|

## Execution results
| ID | Result | Evidence | Run by, date |
|---|---|---|---|
| CHK-1 | PASS | `npm test -- discount.spec.ts` → 1 passed | qa-engineer, 2026-12-05 |
| CHK-9 | BLOCKED | no staging finance export fixture | |
```

Results are PASS, FAIL, BLOCKED, or NOT RUN, each with evidence or a reason.

## Hand-off prompt for the qa-engineer agent

```text
Run the approved QA plan at <path>/test-plan.md for <change>.
Diff: <base>...<head> in <repo path>.
Commands: <test, lint, type-check commands>.
Approved side-effect classes: read-only, isolated-write. Do not run <ids> (need authorization).
Report each scenario id as PASS, FAIL, BLOCKED or NOT RUN with the command and observed output.
```
