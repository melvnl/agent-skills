# spec-driven-engineering

Spec-driven engineering core: the Software Factory and the skills for turning requirements into verified, incremental changes.

## Skills

### Software Factory

- **[factory-init](skills/factory-init/SKILL.md)**: Bootstrap (or `--verify`) the `.factory/` software factory in a repository.
- **[factory-router](skills/factory-router/SKILL.md)**: Classify, size, and route each request in a factory repo to its workflow.

`skills/factory-init/assets/factory-router.SKILL.md` is a bundled copy of `skills/factory-router/SKILL.md`, installed into target repos. Edit the source and copy it over; `scripts/validate.py` fails on drift.

### Specification and planning

- **[product-discovery](skills/product-discovery/SKILL.md)**: Turns an idea or an undocumented request into an owner-approved brief, PRD and roadmap through a one-question-at-a-time interview, self-checked with prd-analysis.
- **[prd-analysis](skills/prd-analysis/SKILL.md)**: Analyze a large or AI-generated PRD: extract requirements with source references, surface contradictions, ambiguities, duplicates, and missing NFRs.
- **[specification-decomposition](skills/specification-decomposition/SKILL.md)**: Turns analyzed requirements into stable ids, domain groups, a feature catalog, and atomic feature specs with traceability.
- **[acceptance-criteria-engineering](skills/acceptance-criteria-engineering/SKILL.md)**: Writes and reviews atomic, testable Given/When/Then criteria covering boundaries, permissions, state, failures, idempotency, time, money, observability and audit.
- **[requirement-traceability](skills/requirement-traceability/SKILL.md)**: Keeps the requirement → feature → AC → task → code → test chain intact, with a deterministic checker for untraced or dangling ids.
- **[planning-and-task-breakdown](skills/planning-and-task-breakdown/SKILL.md)**: Breaks an approved spec into small, ordered, verifiable tasks with AC coverage, test and instrumentation requirements, and done-when conditions.

### Engineering execution

- **[loop-engineering](skills/loop-engineering/SKILL.md)**: Runs each task as a closed loop (implement, instrument, test, diagnose, fix, verify, checkpoint) with explicit stop conditions and persisted state.

### Quality engineering

- **[quality-engineering](skills/quality-engineering/SKILL.md)**: Plans QA for any change, inside or outside the Software Factory: repository discovery, a one-question-at-a-time developer interview, business flow and blast-radius mapping, and a risk-based QA decision and test plan approved before `qa-engineer` runs it.

## Agents

- **[engineering-orchestrator](agents/engineering-orchestrator.md)**: Sequences Software Factory stages and gates, assigns implementation and independent reviews to specialists, keeps STATUS current; edits state docs only.
- **[product-requirements-analyst](agents/product-requirements-analyst.md)**: Runs discovery when no PRD exists, analyzes PRDs that do, and drafts traceable specs with owner questions; writes requirement documents only.
- **[solution-architect](agents/solution-architect.md)**: Designs approved specs within the existing architecture: contracts, data, integration failure handling, observability plan, trade-offs, ADRs; writes designs only.
- **[qa-engineer](agents/qa-engineer.md)**: Independent, read-only verification: gates, regressions and approved QA plan scenarios run, every acceptance criterion checked against evidence, risk matrix, blast radius, traceability.
- **[code-reviewer](agents/code-reviewer.md)**: Read-only review of a diff against its spec and the factory checklist: correctness, conformance both ways, architecture, maintainability, tests, compatibility.
