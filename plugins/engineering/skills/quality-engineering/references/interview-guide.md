# Interview guide

Pick questions; don't recite them. Before each question, check whether discovery (step 2) already answers it. Ask the one whose answer would change the test scope most, in the developer's own terms, and build on the last answer.

## Rules

- One question per turn. A question may carry 2–3 options and a recommendation; that is still one question.
- Don't ask what the repository answers reliably (which files changed, who calls a function, what the current tests assert). Do ask what it can't: intent, business rules the code doesn't encode, which behavior is correct when code and docs disagree, environments, permissions.
- When you state something you found, cite it and ask for confirmation instead of asking from scratch: "`refund.ts:88` recomputes the discount from line totals. Should refunds use the new order-level rounding too?"
- "I don't know" → offer options with a recommendation, or record an open question and what it blocks.
- Every answer is recorded with the label **developer-stated**. It becomes **verified** only when code, tests, or a run confirms it.

## Scope-deciding unknowns

Keep this list during the interview; it is what the questions are for. Each unknown below changes the decision in [scope-decision.md](scope-decision.md).

| Unknown | Changes |
|---|---|
| Does any observable behavior change, or only internals? | static checks and existing tests vs. new behavioral tests |
| Who or what consumes the changed output? | integration and contract tests per consumer |
| Is the changed code shared by other flows? | regression across those flows |
| Is state persisted, migrated, or transitioned? | database tests, state-transition cases |
| Does it cross a service, queue, or third-party boundary? | contract tests, failure-mode tests |
| Are money, permissions, personal data, or irreversible actions involved? | risk level, negative and permission cases |
| How many steps of a user journey change? | targeted flow tests vs. E2E |
| What existing coverage protects the touched paths? | how much to add vs. rerun |
| What environments and data exist? | what can run vs. BLOCKED |

## Topics

Questions per topic, with the unknown each one settles. Use only the topics the change needs: a log-format change may need two questions in total.

**A. Business context**
- What business process is this part of, and what is it for? *(frames the flow map)*
- Who or what uses the result: people, other services, reports, partners? *(consumers)*
- What business outcome goes wrong if this breaks? *(risk)*

**B. Existing behavior**
- How does it work today, from the user's or caller's side? Confirm what the code shows. *(baseline)*
- What is wrong or missing today? For a bug: how was it found, and what input reproduces it? *(regression test target)*
- What rules apply: thresholds, inclusivity, units, time zones, rounding, ordering? *(boundary cases)*
- Any known edge cases or past defects in this area? *(regression surface; check `git log` and bug references first)*

**C. Implementation**
- Summarize what you read in the diff and ask whether anything is missing: config, flags, migrations, another repository. *(direct impact)*
- Does any contract change: API fields, event payloads, file formats, column meanings? *(contract tests)*
- Is anything changed shared with other flows on purpose? *(shared dependency)*

**D. Expected outcome**
- After the change, what should happen in the main case? *(EB-n, positive cases)*
- What should happen with bad input, a failing dependency, or a denied user? *(negative and failure cases)*
- What must never happen? *(invariants: double charge, data leak, lost update)*
- What existing behavior must stay exactly as it is? *(regression assertions)*

**E. Impact**
- What runs before this step and feeds it? *(upstream)*
- What runs after it and reads its output, including jobs, exports, and other teams' services? *(downstream)*
- Could another flow be affected that the code search wouldn't show (reflection, config-driven routing, a consumer in another repository)? *(hidden consumers)*

**F. Constraints**
- Which environments can tests run in: local, containers, shared staging? *(BLOCKED vs. runnable)*
- Are there test accounts, fixtures, or sandbox credentials for the external dependencies? *(test data)*
- Is anything unsafe to run: real payments, real notifications, shared data, rate-limited partners? *(side-effect class)*

## Follow-ups

| The answer was… | Ask |
|---|---|
| Vague ("it should work normally") | "What would a caller see if it didn't? An example input and the output you expect?" |
| A number without a boundary | "Is exactly <value> included?" |
| Different from the code | Quote both: "The code does X at `file:line`; you described Y. Which is intended?" |
| "Nothing else uses it" | Show the search result: "`grep` finds two other callers: A and B. Are they affected?" |
| "Test everything" | "If only three scenarios could run before release, which three?" |

## Stop rule

Stop when every scope-deciding unknown is answered, verified, or recorded as an assumption with its effect on scope; when two answers in a row add nothing; or when the developer says stop. As a rough calibration, an isolated change needs 0–3 questions, a business-rule change 4–8, and a multi-step workflow change 8–12. Remaining unknowns go to the summary as open questions and, if they matter, make the decision conditional or blocked.
