# Business flow and blast radius

The flow map says how the business process works end to end. The blast radius says which part of it this change can affect. Keep them separate: a change to step 4 of 10 puts step 4 and whatever reads its output in scope, not all ten steps.

## 1. List what changed

From the diff (`git diff --stat <base>...HEAD`, then the full diff), list:

- changed functions, methods, classes, and modules, with `file:line`;
- changed contracts: API schemas, routes, event or message payloads, file and export formats, public types;
- changed data: migrations, column meaning or format, defaults, indexes, seed data;
- changed configuration: environment variables, feature flags, limits, timeouts, dependency versions;
- deleted or renamed symbols.

Compare this list with what the developer described. Anything in the diff they didn't mention, or mentioned but not in the diff, is a finding to raise in the interview.

## 2. Map the relevant flow

Build the flow from docs, code, and the interview, and mark each fact's source. Format:

```markdown
| # | Step | Where | Reads | Writes / emits | Changed? |
|---|---|---|---|---|---|
| 1 | Customer submits order | POST /orders (api/orders.ts:20) | cart | order (pending) | no |
| 2 | Price and discount | pricing/discount.ts:41 | cart, promo rules | order.discount_total | **yes** |
| 3 | Payment capture | payments/capture.ts:12 | order.total | payment, order (paid) | no, reads step 2 output |
| 4 | Invoice PDF | invoices/render.ts:30 | order lines, discount_total | PDF | no, reads step 2 output |
```

Include state transitions (`pending → paid`), asynchronous hops (queue, job, webhook), and external systems. Stop at the flow's edges that the change can't reach.

## 3. Trace impact

For each changed item from § 1:

| Category | How to find it | Example evidence |
|---|---|---|
| **Direct** | the changed code itself | `pricing/discount.ts:41-77` |
| **Upstream** | callers and inputs: who calls it, what data and config it reads, which upstream change could feed it new values | `grep -rn "applyDiscount("`; config key read at `discount.ts:12` |
| **Downstream** | consumers of its output: callers that use the return value, readers of the columns or events it writes, exports, reports, other services | `grep -rn "discount_total"`; event consumer in `services/finance/` |
| **Shared dependency** | changed code imported by more than one flow or service | 3 importers outside the order flow |
| **Regression surface** | existing behavior on the reached paths and the tests that pin it | `tests/pricing/*` (14 tests), no test for refunds with promo |

Search techniques, independent of language: grep for the symbol, the column or field name, the event or route name, and the config key; check imports and dependency manifests; `git log -S <symbol>` for past changes and bugs; look for string-based dispatch (routing tables, reflection, config-driven handlers) that grep by symbol misses. Consumers in other repositories or owned by other teams can't be found locally: ask, and mark the answer developer-stated.

## 4. Evidence and confidence

Each impacted item gets:

- **evidence:** `file:line`, a command and its relevant output, a document path, or an interview answer;
- **confidence:** *high* (code path traced), *medium* (name match or document only), *low* (developer belief or inference).

An item with low confidence and high impact is a scope-deciding unknown: verify it or ask.

## 5. Regression surface

List the existing tests that exercise the reached paths (run or read them to confirm they do), and the reached paths with no test. The first become "existing tests to run"; the second become candidate "tests to add", weighed by risk in [scope-decision.md](scope-decision.md).

## 6. Risk per area

Rate each impacted area **high**, **medium**, or **low** from impact and likelihood:

- **Impact:** money, data integrity, security or permissions, personal data, irreversible actions, or many users → high; one feature degraded with a workaround → medium; cosmetic, internal, or logged-only → low.
- **Likelihood:** changed logic with branches, boundaries, or concurrency, or no existing tests on the path → raises it; a mechanical change fully pinned by existing tests → lowers it.

Write one line of reasoning per rating; the decision cites it.
