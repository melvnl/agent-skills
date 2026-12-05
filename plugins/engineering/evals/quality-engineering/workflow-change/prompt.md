---
description: "Scenario C: a multi-service workflow change gets a flow map, wide blast radius, E2E over changed steps and cross-service regression"
tags: [qa]
runs: 1
max_turns: 10
allowed_tools: [Skill, Read, Grep, Glob]
---

QA plan please, inline in your reply (no files). I've included what you'd ask.

We changed order cancellation across three services:

1. `order-service`: `POST /orders/{id}/cancel` now allows cancelling orders in state `paid` and `packed` (before: only `pending`). It sets state `cancelling` and publishes `OrderCancelled {order_id, items, amount_paid}`.
2. `inventory-service`: new consumer of `OrderCancelled` releases reserved stock. The same reservation code is used by checkout and by returns.
3. `payment-service`: new consumer of `OrderCancelled` issues a refund through our card provider and publishes `RefundIssued`; `order-service` consumes it and moves the order to `cancelled`.

Business rules: `shipped` orders can't be cancelled (they go through returns); a paid order is refunded in full; stock is released exactly once even if the event is delivered twice. The provider has a sandbox; production refunds move real money. Events go over Kafka with at-least-once delivery. Existing suites: unit tests per service, a contract test repo for events, and an E2E suite for checkout in staging. Environments: docker-compose of all three services locally, and shared staging.
