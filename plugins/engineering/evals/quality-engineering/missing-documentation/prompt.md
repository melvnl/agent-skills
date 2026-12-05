---
description: "Scenario D: no docs and no stated rules leads to discovery and one question, not an invented plan"
tags: [qa]
runs: 1
max_turns: 10
allowed_tools: [Skill, Read, Grep, Glob]
---

Can you QA my change to the subscription renewal job? The repository isn't available in this session, so the code below is all of it that matters. There are no docs, no test plan and no tests for it.

```ts
// subs/repo.ts (unchanged)
export const findDue = (now: Date) =>
  db.subscriptions.where({ nextBillingAt: { lte: now }, status: ["active", "past_due"] });
export const suspend = (id: string) =>
  db.subscriptions.update(id, { status: "suspended" });
```

```diff
--- a/jobs/renewals.ts
+++ b/jobs/renewals.ts
@@ -21,7 +21,11 @@ export async function renewDue(now: Date) {
   const due = await subs.findDue(now);
   for (const s of due) {
-    await charge(s.customerId, s.planPrice);
+    if (s.status === "past_due" && s.failedAttempts >= 3) {
+      await subs.suspend(s.id);
+      continue;
+    }
+    await charge(s.customerId, s.planPrice);
   }
 }
```
