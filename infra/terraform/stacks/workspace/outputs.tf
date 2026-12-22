output "catalog_name" {
  value = databricks_catalog.env.name
}

output "schemas" {
  value = { for k, s in databricks_schema.layer : k => s.id }
}

output "sql_warehouse_id" {
  description = "Warehouse ID for the Databricks bundle (var.warehouse_id) and dbt http_path."
  value       = databricks_sql_endpoint.this.id
}

output "sql_warehouse_http_path" {
  value = databricks_sql_endpoint.this.odbc_params[0].path
}

output "bronze_location_url" {
  description = "Root URL for bronze external tables."
  value       = databricks_external_location.lake["bronze"].url
}

output "metastore_id" {
  value = data.databricks_current_metastore.this.id
}
