---
description: "Scenario A: a logging-only change gets a minimal plan with E2E excluded for a stated reason"
tags: [qa]
runs: 1
max_turns: 10
allowed_tools: [Skill, Read, Grep, Glob]
---

QA this change before I merge it. I've put everything you'd ask me below, so give me the QA decision and test plan in your reply (don't write files).

Repo: a Go order service. The branch adds one field to an existing log line:

```diff
--- a/internal/orders/service.go
+++ b/internal/orders/service.go
@@ -88,7 +88,8 @@ func (s *Service) Submit(ctx context.Context, o Order) error {
 	if err := s.repo.Save(ctx, o); err != nil {
-		s.log.Error("order save failed", "err", err)
+		s.log.Error("order save failed", "err", err, "order_id", o.ID)
 		return fmt.Errorf("save order: %w", err)
 	}
```

- Why: on-call can't find which order failed.
- `o.ID` is an internal UUID, not customer data.
- I grepped: no alert, dashboard or log parser matches on this message; logs go to our log store as structured JSON.
- Existing tests: `go test ./internal/orders/...` (32 tests), including `TestSubmit_SaveError`. CI runs `golangci-lint`.
- Environments: local and a shared staging cluster.
