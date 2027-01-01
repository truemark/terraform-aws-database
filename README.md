# TrueMark AWS Database Module

A set of terraform modules to create databases and related resources in AWS.

> [!WARNING]
> **Deprecated.** These modules have moved to
> [truemark/terraform-aws-modules](https://github.com/truemark/terraform-aws-modules)
> and no longer receive updates here. Published versions stay available, but new
> work should use the new sources below with `version = "~> 0.4"`.
>
> Before moving an existing deployment, read the
> [migration notes](https://github.com/truemark/terraform-aws-modules/pull/5) and check the plan.

| Old source | New source |
|------------|------------|
| `truemark/database/aws//modules/alarms` | [`truemark/modules/aws//modules/database-prometheus-alerts`](https://github.com/truemark/terraform-aws-modules/tree/main/modules/database-prometheus-alerts) |
| `truemark/database/aws//modules/aurora-alarms` | [`truemark/modules/aws//modules/rds-aurora-alarms`](https://github.com/truemark/terraform-aws-modules/tree/main/modules/rds-aurora-alarms) |
| `truemark/database/aws//modules/mssql` | [`truemark/modules/aws//modules/rds-mssql`](https://github.com/truemark/terraform-aws-modules/tree/main/modules/rds-mssql) |
| `truemark/database/aws//modules/mssql-alarms` | [`truemark/modules/aws//modules/rds-mssql-alarms`](https://github.com/truemark/terraform-aws-modules/tree/main/modules/rds-mssql-alarms) |
| `truemark/database/aws//modules/mssql-custom` | [`truemark/modules/aws//modules/rds-custom-mssql`](https://github.com/truemark/terraform-aws-modules/tree/main/modules/rds-custom-mssql) |
| `truemark/database/aws//modules/mysql` | [`truemark/modules/aws//modules/rds-mysql`](https://github.com/truemark/terraform-aws-modules/tree/main/modules/rds-mysql) |
| `truemark/database/aws//modules/mysql-aurora` | [`truemark/modules/aws//modules/rds-aurora-mysql`](https://github.com/truemark/terraform-aws-modules/tree/main/modules/rds-aurora-mysql) |
| `truemark/database/aws//modules/mysql-aurora-serverless-v2` | [`truemark/modules/aws//modules/rds-aurora-mysql-serverless-v2`](https://github.com/truemark/terraform-aws-modules/tree/main/modules/rds-aurora-mysql-serverless-v2) |
| `truemark/database/aws//modules/oracle` | [`truemark/modules/aws//modules/rds-oracle`](https://github.com/truemark/terraform-aws-modules/tree/main/modules/rds-oracle) |
| `truemark/database/aws//modules/oracle-alarms` | [`truemark/modules/aws//modules/rds-oracle-alarms`](https://github.com/truemark/terraform-aws-modules/tree/main/modules/rds-oracle-alarms) |
| `truemark/database/aws//modules/oracle-custom` | [`truemark/modules/aws//modules/rds-custom-oracle`](https://github.com/truemark/terraform-aws-modules/tree/main/modules/rds-custom-oracle) |
| `truemark/database/aws//modules/postgres` | [`truemark/modules/aws//modules/rds-postgres`](https://github.com/truemark/terraform-aws-modules/tree/main/modules/rds-postgres) |
| `truemark/database/aws//modules/postgres-alarms` | [`truemark/modules/aws//modules/rds-postgres-alarms`](https://github.com/truemark/terraform-aws-modules/tree/main/modules/rds-postgres-alarms) |
| `truemark/database/aws//modules/postgres-aurora` | [`truemark/modules/aws//modules/rds-aurora-postgres`](https://github.com/truemark/terraform-aws-modules/tree/main/modules/rds-aurora-postgres) |
| `truemark/database/aws//modules/postgres-aurora-serverless` | None. AWS has retired Aurora Serverless v1. |
| `truemark/database/aws//modules/postgres-aurora-serverless-v2` | [`truemark/modules/aws//modules/rds-aurora-postgres-serverless-v2`](https://github.com/truemark/terraform-aws-modules/tree/main/modules/rds-aurora-postgres-serverless-v2) |
| `truemark/database/aws//modules/proxy` | [`truemark/modules/aws//modules/rds-proxy`](https://github.com/truemark/terraform-aws-modules/tree/main/modules/rds-proxy) |
| `truemark/database/aws//modules/redshift` | [`truemark/modules/aws//modules/redshift-cluster`](https://github.com/truemark/terraform-aws-modules/tree/main/modules/redshift-cluster) |
| `truemark/database/aws//modules/redshift-serverless` | [`truemark/modules/aws//modules/redshift-serverless`](https://github.com/truemark/terraform-aws-modules/tree/main/modules/redshift-serverless) |
| `truemark/database/aws//modules/secrets` | [`truemark/modules/aws//modules/rds-secret`](https://github.com/truemark/terraform-aws-modules/tree/main/modules/rds-secret) |

## Related Links
 - [TrueMark](https://truemark.io)
