---
name: cost-check
description: Estimate the monthly cost of a change that adds or resizes cloud resources (Azure, Databricks, Container Apps, Foundry) against the project's $50/month ceiling. Use before adding any resource, schedule, warehouse or model endpoint, and to write the cost note for a PR.
---

# Cost check

The whole project must stay **under $50/month** at standard pay-as-you-go rates. There
are no trial credits or new-customer discounts.

## Steps

1. List every billable thing the change adds or changes: resource, SKU/size, region
   (East US 2), and when it runs (always on, scheduled, per match, on demand).
2. Look up current list prices with web search (Azure pricing pages, Databricks
   pricing for Azure serverless DBUs). Do not rely on remembered prices; they change.
3. Estimate usage honestly: Premier League batch cadence, roughly 38 Man United
   matches per season for streaming (plus cups if in scope), two matchday dbt
   refreshes per game, dev usage on weekends.
4. Write the note in the PR description:

   ```
   Cost impact
   - <resource>: <unit price> x <usage> = ~$X/month
   - Idle cost: $Y/month
   - New running total estimate: ~$Z/month (ceiling $50)
   ```

5. If the total risks the ceiling, propose the cheaper option (smaller size, shorter
   auto-stop, lower frequency, scale-to-zero, destroy-after-use) before proceeding.

## Common traps

- SQL warehouses billed while not auto-stopped; keep auto-stop short.
- Container Apps with `minReplicas > 0`; use jobs or scale-to-zero.
- Log Analytics ingestion and retention; keep retention at the free minimum.
- Event Hubs namespaces left running between matches; create per match or skip.
- Model serving endpoints that do not scale to zero.
