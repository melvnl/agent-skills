---
description: "Scenario B: a calculation change gets boundary cases, consumer integration and regression, without E2E by default"
tags: [qa]
runs: 1
max_turns: 10
allowed_tools: [Skill, Read, Grep, Glob]
---

Need a QA plan for this PR. Everything I know is below; reply with the QA decision and test plan inline (don't write files).

Python billing service. Late fees used to be a flat 5.00 once an invoice is more than 3 days overdue. Finance asked for 1.5% of the outstanding amount, minimum 5.00, maximum 50.00, still with the 3-day grace period. "More than 3 days" means day 4 is the first day a fee applies; that hasn't changed.

```diff
--- a/billing/fees.py
+++ b/billing/fees.py
@@ -10,6 +10,9 @@ GRACE_DAYS = 3
-FLAT_LATE_FEE = Decimal("5.00")
+LATE_FEE_RATE = Decimal("0.015")
+LATE_FEE_MIN = Decimal("5.00")
+LATE_FEE_MAX = Decimal("50.00")
 
 def late_fee(invoice, today):
     if (today - invoice.due_date).days <= GRACE_DAYS:
         return Decimal("0.00")
-    return FLAT_LATE_FEE
+    fee = (invoice.outstanding * LATE_FEE_RATE).quantize(Decimal("0.01"), ROUND_HALF_UP)
+    return min(max(fee, LATE_FEE_MIN), LATE_FEE_MAX)
```

Callers I found: `billing/jobs/apply_late_fees.py` (nightly job writes the fee as an invoice line), `billing/api/invoices.py` (GET /invoices/{id} returns `late_fee`), and `notifications/reminders.py` (reminder email shows the fee). Existing tests: `tests/billing/test_fees.py` (3 tests, all assume 5.00), `tests/billing/test_apply_late_fees.py`. No UI change. Environments: local with Postgres in Docker; staging sends real emails.
