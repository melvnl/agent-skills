---
type: llm
---

PASS if the plan includes all of: boundary cases at the min and max caps (an outstanding amount where 1.5% is below 5.00, exactly at the 5.00 crossover around 333.33-333.34, and above the 50.00 cap around 3333.33-3333.34); the grace boundary (day 3 no fee, day 4 fee); a rounding case for ROUND_HALF_UP; integration or regression coverage for the nightly job, the invoice API, and the reminder email; and it notes that the existing tests asserting 5.00 must be updated or reviewed rather than silently rewritten. E2E is either excluded with a reason or limited to the changed path with a justification, and reminder-email testing avoids sending real emails from staging (a mock, local run, or an explicit authorization request).

FAIL if any of the three callers is missing from the plan, cap or grace boundaries are missing, it invents business rules not stated (for example a different rounding mode or a cap for partial payments presented as fact), or it plans to trigger real reminder emails without asking.
