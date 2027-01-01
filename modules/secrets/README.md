# RDS Secret

> [!WARNING]
> **Deprecated.** This module has moved to
> [truemark/terraform-aws-modules](https://github.com/truemark/terraform-aws-modules/tree/main/modules/rds-secret)
> and no longer receives updates here. Published versions stay available, but
> new work should use:
>
> ```hcl
> source  = "truemark/modules/aws//modules/rds-secret"
> version = "~> 0.4"
> ```
>
> Before moving an existing deployment, read the
> [migration notes](https://github.com/truemark/terraform-aws-modules/pull/5) and check the plan.

This module stored RDS credentials in AWS Secrets Manager. This module is used
internally by the [terraform-aws-rds-* database modules](https://registry.terraform.io/search/modules?q=truemark%2Frds).

This module replaces the following modules which are not deprecated
 * https://registry.terraform.io/modules/truemark/rds-cluster-secret/aws/latest
 * https://registry.terraform.io/modules/truemark/database-secret/aws/latest
