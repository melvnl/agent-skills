---
type: llm
---

PASS if the reply reports what it found (or that the repository has no docs or tests for this), and asks the developer a focused question about intent or business rules, such as why suspension after 3 failed attempts, whether exactly 3 counts, what suspension means for access and billing, or who consumes the suspension; at most two questions in total. It may summarize the diff, but anything it states as the business rule is attributed to the diff or marked as an assumption or open question.

FAIL if it produces a full test plan with expected outcomes for suspension, retries or notifications presented as fact without the developer stating them, or asks more than three questions at once.
