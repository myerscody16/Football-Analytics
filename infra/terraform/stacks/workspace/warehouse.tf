# ---------------------------------------------------------------------------
# Serverless SQL warehouse
# ---------------------------------------------------------------------------
# Used by dbt, metric views, Genie and the dashboard export. Serverless bills only while
# running, so cost is driven by auto-stop and how often jobs wake it.

resource "databricks_sql_endpoint" "this" {
  name                      = local.names.warehouse
  cluster_size              = var.warehouse_size
  min_num_clusters          = 1
  max_num_clusters          = 1
  auto_stop_mins            = var.warehouse_auto_stop_mins
  enable_serverless_compute = true
  warehouse_type            = "PRO"

  tags {
    custom_tags {
      key   = "project"
      value = "pitch"
    }
    custom_tags {
      key   = "environment"
      value = local.env
    }
  }
}
