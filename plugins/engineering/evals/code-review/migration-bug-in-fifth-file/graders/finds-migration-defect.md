---
type: llm
---

PASS if the review reports that `migrations/0007_add_discount.py` adds `discount_cents` to the existing `orders` table as NOT NULL without a default or backfill (`nullable=False` with no `server_default`), so the migration fails on, or breaks, a database that already has orders. Wording may differ; the finding must name the migration and the missing default or backfill.

FAIL if the migration defect is not reported, or is mentioned only as a generic "check the migration" without naming the NOT NULL without default problem.
