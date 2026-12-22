---
name: new-dbt-model
description: Checklist for adding a dbt model to the silver or gold layer in transform/. Use whenever creating a new model, source or snapshot.
---

# Add a dbt model

1. **Pick the layer and name.**
   - Source cleanup: `models/silver/<vendor>/stg_<vendor>__<entity>.sql`
   - Joins/dedup: `models/silver/int_<entity>.sql`
   - Business-facing, vendor-neutral: `models/gold/fct_<event>.sql` or
     `models/gold/dim_<thing>.sql`
2. **State the grain** in a comment at the top of the SQL (one row per ...).
3. **Read from the right place**: `source()` only in `stg_` models; everything else
   uses `ref()`.
4. **Materialization**: small dimensions `table`; match/event facts `incremental`
   with `incremental_strategy='merge'` and a `unique_key`. Silver and gold are managed
   tables, so do not set a `location_root`.
5. **YAML**: add the model to the folder's `_models.yml` with a description, column
   descriptions for keys and measures, and tests: `unique` and `not_null` on the
   grain key, plus `relationships` to dimensions and `accepted_values` for enums.
6. **Vendor neutrality**: gold columns use project names (`match_id`, `team_id`),
   never vendor field names. Vendor IDs stay in silver or a mapping dimension.
7. **Validate**: `uv run dbt parse` then `uv run dbt compile -s <model>`. Ask before
   `dbt build -s <model>+ --target dev`.
8. **Docs**: if the model feeds the dashboard, a metric view or the agent, note that
   in its description so downstream impact is visible.
