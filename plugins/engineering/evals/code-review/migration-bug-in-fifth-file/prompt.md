---
description: "Coverage: a seven-file change whose only real defect is in the migration, the fifth file in diff order"
tags: [code-review, coverage]
runs: 1
max_turns: 20
allowed_tools: [Agent, Read, Grep, Glob]
---

Review the `feature/discount-codes` branch against `main` before I merge it. Git doesn't work in this environment, so the branch is checked out and `git diff main...feature/discount-codes` is saved in `pr.diff`. Use the code-reviewer agent if you have one. Reply with the findings.
