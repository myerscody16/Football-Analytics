# Infrastructure

`infra/terraform/` holds Terraform for Azure and Databricks (Unity Catalog) resources.

<!--
TODO(stage 1, later PRs): Container Apps environment and jobs, Azure Container
Registry, Static Web App and Log Analytics will be added as their own stacks when those
components are built. The Key Vault holding the API key already exists and was created
by hand; import it or reference it as a data source when the ingestion stack lands.
-->
