# transform/ (dbt)

dbt Core with the `dbt-databricks` adapter, run against a serverless SQL warehouse in
Unity Catalog catalog `pitch_<env>`.

- `models/bronze/_sources.yml` declares bronze external tables. dbt never writes bronze.
- `models/silver/<vendor>/stg_<vendor>__<entity>.sql`: clean and type one source.
- `models/silver/int_<entity>.sql`: join and deduplicate; may keep vendor ids.
- `models/gold/fct_*.sql`, `dim_*.sql`: vendor-neutral, project surrogate keys.
- Tag models needed on matchday with `matchday` (two refreshes per game).
- Every model has YAML docs and key tests. Use the `new-dbt-model` skill.
- Local runs: `--target dev` only. test/prod run from Databricks jobs deployed by CI.
