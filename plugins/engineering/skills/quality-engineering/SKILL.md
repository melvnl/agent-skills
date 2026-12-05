---
name: quality-engineering
description: Plans QA for a code change through repository investigation and a one-question-at-a-time developer interview, then maps the business flow and blast radius and writes a risk-based QA decision and test plan for approval before any test runs. Use when asked to QA a change, branch or PR, "what should I test", "write a test plan", or "what's the blast radius".
---

# Quality Engineering

## Overview

A test plan written from the diff alone tests what the code does, not what the business needs, and a plan written from a fixed template either runs end-to-end suites for a log line or unit-tests a change that breaks a downstream consumer. This skill works like a senior QA engineer: it reads what the repository already knows, interviews the developer only for what the repository can't answer, maps the business flow and the part of it the change actually touches, and lets that evidence decide the test scope. Nothing runs before the developer approves the plan.

## When to use

- Someone wants a change QA'd: a branch, a PR, a commit range, uncommitted work, or a change described before it is built.
- "What should I test?", "write a test plan for…", "is this safe to ship, test-wise?", "what does this change affect?".
- Inside a Software Factory workflow (`new-feature`, `bug-fix`, `refactoring`, `database-migration`) at verification, or **outside any workflow**: a hotfix, a contractor's PR, a change from another team, a repository with no `.factory/`. The skill needs no factory documents.

**When not to use:** writing a spec's acceptance criteria → `acceptance-criteria-engineering`. There are no product requirements at all and the owner wants them recorded → `product-discovery`. Reviewing code quality or design → `code-review` workflow or `/code-review`. Security or observability review → their reviewer agents. Running an approved plan with nothing left to decide → the `qa-engineer` agent directly.

## Inputs and context

1. **The change.** Find it before asking: `git status`, `git diff`, the branch against its base (`git merge-base HEAD <default-branch>`), a PR (`gh pr view <n>` and `gh pr diff <n>`), or a commit range the developer names. If there is no diff yet, the change is the developer's description (planning mode).
2. **Repository conventions.** The project's `CLAUDE.md` or `AGENTS.md`, its test commands (manifests, `Makefile`, CI config), test directory layout, and any existing QA artifact location. Project instructions override this skill's defaults.
3. **Factory state, only when present.** With `.factory/`: `tasks/status.md`, the feature's `specs/<F-ID>-*/spec.md` acceptance criteria, `.factory/core/testing-standards.md`. Without it, skip this step; nothing below depends on it.
4. **Earlier QA for the same change.** An existing `qa-plan.md` or `test-plan.md` for this change: resume and update it instead of starting over.

## Process

### Modes

- **Planning mode:** no implementation yet, or the developer wants a plan only. Run steps 1–7 and stop at the gate.
- **Post-implementation mode:** a diff exists. Run step 0, then steps 1–8. Reuse an approved plan and its summary when one exists; check the diff against it, and re-open the interview only for what the diff changed beyond the plan.

Say which mode you are running and why, in one line.

### 0. Deterministic preflight (post-implementation mode)

Before any discovery, interview, or analysis, run the checks that need no judgment, so a broken change costs one command instead of a QA session:

1. Find the project's own gate commands: `CLAUDE.md` or `AGENTS.md`, the factory development guide, CI config, manifests, `Makefile`. Don't invent commands; a gate the project doesn't have is reported as absent, not passed.
2. Run, in this order, those that are `read-only` (see Execution safety): build or compile, type check, lint, the project's deterministic validators (schema, contract, traceability checkers), then the existing unit tests for the touched modules. Tests that need a database, containers, or a shared environment wait for the plan.
3. **Any failure: stop.** Report the failing command and its output, the files it points at, and whether the change caused it. To tell, run the same command on the base in a temporary worktree (`git worktree add <tmp> <base>`, removed afterwards) when that is cheap; otherwise say it is unknown. Don't interview, map the blast radius, or write a plan for a change that fails its own gates. The developer fixes it, or explicitly says to continue (for example, a failure already present on the base), and the report records that decision.
4. All pass: record each command and result in the summary and continue with step 1. A pass here never counts as QA coverage of new behavior.

### 1. Understand the task

Establish what changes, why, the business problem, the type (bug fix, feature, refactor, optimization, infrastructure, configuration, dependency), and the expected outcome. Take what the request, ticket or PR description already says; ask one question for the rest. Never send a questionnaire.

### 2. Discover before asking

Search the repository for: test plans and test cases, earlier QA reports, business flow and architecture docs, PRDs, specs and acceptance criteria, API and event contracts, service dependency maps, existing automated tests for the touched code, bug reports and regression tests, and the change's history (`git log --follow -- <file>`, `git log -S <symbol>`). Use domain nouns from step 1 as search terms.

Read the diff yourself, whatever the developer said about it. Then classify each document found as **current**, **outdated** (contradicts code or tests), **conflicting** (contradicts another document), or **missing** (a flow or rule with no documentation). Code and tests outrank documents; report every disagreement instead of silently picking one.

### 3. Interview, one question per turn

Follow [references/interview-guide.md](references/interview-guide.md). Keep a list of **scope-deciding unknowns**: facts that would change which test types are needed or what they must cover. Always ask the open unknown whose answer would change the scope most. Skip anything step 2 already settled, offer 2–3 options with a recommendation when the developer may not know, and follow up on vague answers. After each topic, reflect back in two or three sentences.

Label every fact by source: **developer-stated**, **repo-discovered** (`file:line`), **verified** (you ran or read something that proves it), or **assumption** (with what it affects). Never invent a business rule: an unknown rule is an open question.

The interview ends when every scope-deciding unknown is answered, verified, or recorded as an assumption with its effect on scope, or when the developer says stop.

### 4. Map the business flow and blast radius

Follow [references/blast-radius.md](references/blast-radius.md). Map the relevant flow (entry points, steps, rules, state transitions, data, integrations, async work, consumers) and mark the steps the change touches. Then sort impact into **direct**, **upstream**, **downstream**, **shared dependency**, and **regression surface**, each item with evidence and confidence. The whole flow is context; only the touched steps and what they reach are scope.

### 5. Decide the test scope

Follow [references/scope-decision.md](references/scope-decision.md). Each test type is selected by a signal found in steps 2–4, with the signal cited, and each plausible type not selected gets a reason it is excluded. Rate risk per impacted area. The decision is one of:

- **Decided:** every scope-deciding unknown is settled.
- **Conditional:** an unknown remains, and the plan states the branch ("if the export job reads `discount_total`, add CHK-7 and CHK-8").
- **Blocked:** an unknown remains that makes any plan guesswork. Go back to step 3.

### 6. Write the test plan

For each scenario: ID, description, the expected behavior or acceptance criterion it verifies, risk and priority, preconditions, test data, steps, expected outcome, test type, component or flow step, automation suitability, and execution side-effect class (below). Cover positive, negative, boundary, failure and regression cases where the decision calls for them; for which categories apply, use the coverage matrix in `acceptance-criteria-engineering` by name. One scenario per distinct behavior; no padding.

Map coverage: every acceptance criterion (factory `AC-n`) or, when none exist, every expected behavior from the interview (`EB-n`) has at least one scenario, or a stated reason it is unverified. Separate **existing tests to run** from **tests to add**.

Write the artifacts (see Output) using [references/artifact-templates.md](references/artifact-templates.md).

### 7. ⏸ Developer review

Present, in this order: investigation summary, business flow, blast radius, QA decision, strategy with exclusions, the test plan, known risks and limits. Ask the developer to approve or correct. Apply corrections to the files and present the changed parts again. No test with a side-effect class above `read-only` runs before approval.

### 8. Execute or hand off

After approval:

- **Tests to add** are code changes. The developer decides who writes them; the person or agent that wrote the change under test may write its tests, but someone else runs the verification.
- **Who runs the plan:** if this session wrote or changed the code under test, delegate to the `qa-engineer` agent with a self-contained prompt (the plan path, diff range, commands, approved side-effect classes). Otherwise this session may run the approved scenarios itself, or delegate the same way.
- Record each scenario as **PASS**, **FAIL**, **BLOCKED** (could not run: name the missing environment, data or permission), or **NOT RUN** (with the reason). Evidence for each is the command and its observed output, or the manual observation. A scenario that did not run never appears as passed.
- Write the results into the plan's *Execution results* section. A FAIL goes back to the developer with the evidence; don't fix code under QA.

### Execution safety

| Class | Examples | Allowed |
|---|---|---|
| `read-only` | build, lint, type check, unit tests, reading logs | in the step 0 preflight, and any time after the plan exists |
| `isolated-write` | tests against a local or ephemeral database, containers the test creates and removes | after approval |
| `shared-env-write` | writes to a shared staging or QA environment, shared queues, shared test accounts | after approval that names the environment |
| `external-or-irreversible` | real payments, emails or SMS to real recipients, third-party calls with real effects, migrations, data deletion, load tests | only with explicit authorization for that scenario |

Never run anything against production, and never read or request credentials the plan doesn't need. Prefer synthetic data and isolated environments.

## Output

Location, in order of precedence: the project's own QA artifact convention; with `.factory/`, `tasks/qa/<id>-<slug>/`; otherwise `docs/qa/<slug>/`. `<id>` is the feature, bug or ticket id when one exists.

| Scope decided | Files |
|---|---|
| Minimal (static checks, existing tests, a few unit tests; no integration or wider) | one `qa-plan.md` with the four sections below |
| Integration or wider | `qa-summary.md`, `blast-radius.md`, `qa-decision.md`, `test-plan.md` |

Contents: **qa-summary** (task, business context, current and intended behavior, expected behaviors `EB-n`, documentation found and its status, facts by source label, open questions); **blast-radius** (flow map, impact by category with evidence, regression surface, risk per area); **qa-decision** (classification, decision state, selected and excluded test types with reasons, risks, assumptions, recommendation); **test-plan** (scenarios, coverage map, existing tests to run, tests to add, not tested and why, execution results). Link to existing project documents instead of copying them.

Gate summary in chat:

```markdown
## QA: <change> (post-implementation, factory: no)
Artifacts: docs/qa/order-discount-rounding/ (4 files)
Change: discount rounding moved from line level to order level (src/pricing/discount.ts:41-77)
Blast radius: direct 1 · downstream 3 (invoice PDF, refund calc, finance export) · shared 0 · regression tests 14
Decision: decided. Unit boundaries + integration per consumer + targeted regression. No E2E: checkout UI and payment steps are untouched (blast-radius.md §2).
Plan: 11 scenarios (4 to add, 7 existing); EB-1..EB-5 covered; unverified: finance export in production format (no fixture)
Needs your approval: the plan, and CHK-9 writes to the shared staging DB
```

## Verification

- [ ] Post-implementation mode: the preflight ran before any interview or analysis, and a failure stopped the run (or the developer's decision to continue is recorded).
- [ ] The diff was read directly, and every developer claim about it was checked or marked unverified.
- [ ] Every fact in the summary carries a source label; no business rule appears that the developer, a document, or the code didn't state.
- [ ] Every impacted item in the blast radius cites evidence (`file:line`, command, document, or answer).
- [ ] Every selected test type cites its signal; every excluded plausible type has a reason.
- [ ] Every `AC-n` or `EB-n` maps to a scenario or to a stated "unverified because".
- [ ] Every scenario has a side-effect class; nothing above `read-only` ran before approval.
- [ ] Every executed result shows the command or observation; no unrun scenario is reported as passed.

## Escalation

Stop and ask when: the developer's description and the diff disagree on what changed; documents, code and tests disagree on a business rule and the right one can't be determined; a scenario needs production access, real money movement, real customer contact, or credentials; no environment exists to run a high-risk scenario (report the gap instead of downgrading the test); or the developer wants to skip the gate for a change rated high risk (state the risk, then follow their call).

## Common rationalizations

| Rationalization | Reality |
|---|---|
| "It's a two-line change; unit tests are enough." | Size isn't risk. Two lines in shared rounding code reach every consumer. Trace before deciding. |
| "It touches checkout, so run the full E2E suite." | E2E is justified by touched steps and reached consumers, not by the flow's name. |
| "The build is red, but I can still plan around it." | A plan for code that doesn't build or pass its own tests is wasted. Stop and report. |
| "The developer explained the change; no need to read the diff." | The diff is the evidence. Descriptions omit the side change that breaks things. |
| "The docs say the rule is X." | Docs go stale. Check the code and tests; report the disagreement. |
| "I'll pick a sensible expected value." | That's inventing a business rule. Ask, or mark it open. |
| "More scenarios means better coverage." | Redundant scenarios cost run time and hide the ones that matter. One per behavior. |

## References

- [references/interview-guide.md](references/interview-guide.md): read before step 3; questions by topic with the scope signal each one settles, follow-ups, stop rule.
- [references/blast-radius.md](references/blast-radius.md): read at step 4; tracing method, impact categories, evidence rules.
- [references/scope-decision.md](references/scope-decision.md): read at step 5; signals that select each test type, exclusion reasons, risk rating.
- [references/artifact-templates.md](references/artifact-templates.md): read at step 6; file templates, results section, `qa-engineer` hand-off prompt.
