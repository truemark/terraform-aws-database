locals {
  name = lower(var.instance_name != "" ? var.instance_name : var.database_name)
  default_ingress_rules = [
    {
      from_port   = 1521
      to_port     = 1521
      protocol    = "tcp"
      cidr_blocks = var.ingress_cidrs
      description = "Allow Oracle DB access"
    },
    {
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      cidr_blocks = var.ingress_cidrs
      description = "Allow SSH access"
    },
    {
      from_port   = 3872
      to_port     = 3872
      protocol    = "tcp"
      cidr_blocks = var.ingress_cidrs
      description = "Allow application access on port 3872"
    },
    {
      from_port   = 1140
      to_port     = 1140
      protocol    = "tcp"
      cidr_blocks = var.ingress_cidrs
      description = "Allow application access on port 1140"
    }
  ]
  tags = merge(var.tags,
    {
      "automation:component-id"     = "rds-oracle",
      "automation:component-url"    = "https://registry.terraform.io/modules/truemark/database/aws/latest/submodules/oracle",
      "automation:component-vendor" = "TrueMark",
      "backup:policy"               = var.backup_policy,
  })
}

module "db" {
  # https://registry.terraform.io/modules/terraform-aws-modules/rds/aws/latest
  # https://github.com/terraform-aws-modules/terraform-aws-rds/blob/v3.3.0/examples/complete-oracle/main.tf
  source  = "terraform-aws-modules/rds/aws"
  version = "6.5.4"

  # The name of the database to create. Upper is required by Oracle.
  # Can't be more than 8 characters.
  db_name = upper(var.database_name == "" ? var.instance_name : var.database_name)

  #-----------------------------------------------------------------------------
  # Define references to the parameter group. This module does not create it.
  create_db_parameter_group = var.create_db_parameter_group
  # When this rds/aws module is set to create a default parameter group,
  # it takes the name parameter above and uses it
  # to create the parameter group name. This parameter group name can't be
  # capitalized. However, Oracle requires that the database
  # name be capitalized. Therefore, I'm hard coding the
  # parameter group name.
  parameter_group_name = aws_db_parameter_group.db_parameter_group.id
  # Yes, the parameter is "parameter_group_name", and yes, the corresponding
  # Terraform parameter is "id". Yes, it's confusing.
  #-----------------------------------------------------------------------------

  # parameter_group_use_name_prefix = false
  allocated_storage               = var.allocated_storage
  auto_minor_version_upgrade      = var.auto_minor_version_upgrade
  apply_immediately               = var.apply_immediately
  backup_retention_period         = var.backup_retention_period
  ca_cert_identifier              = var.ca_cert_identifier
  copy_tags_to_snapshot           = var.copy_tags_to_snapshot
  create_db_option_group          = var.create_db_option_group
  create_db_subnet_group          = var.create_db_subnet_group
  db_instance_tags                = local.tags
  db_subnet_group_description     = "Subnet group for ${local.name}. Managed by Terraform."
  db_subnet_group_name            = var.db_subnet_group_name != null ? lower(var.db_subnet_group_name) : local.name
  db_subnet_group_tags            = local.tags
  deletion_protection             = var.deletion_protection
  enabled_cloudwatch_logs_exports = ["alert", "trace", "listener"]
  engine                          = var.engine
  engine_version                  = var.engine_version
  family                          = var.family
  identifier                      = local.name
  instance_class                  = var.instance_type
  iops                            = var.master_iops
  kms_key_id                      = var.kms_key_id
  license_model                   = var.license_model
  maintenance_window              = var.preferred_maintenance_window
  major_engine_version            = var.major_engine_version
  manage_master_user_password     = var.manage_master_user_password
  max_allocated_storage           = var.max_allocated_storage
  monitoring_interval             = var.monitoring_interval
  monitoring_role_arn             = aws_iam_role.rds_enhanced_monitoring.arn
  multi_az                        = var.multi_az
  option_group_name               = local.name
  options                         = var.db_options
  option_group_description        = var.option_group_description
  #parameters                            = var.db_parameters
  password                              = var.manage_master_user_password ? null : (var.password != null ? var.password : random_password.root_password.result)
  performance_insights_enabled          = var.performance_insights_enabled
  performance_insights_retention_period = var.performance_insights_retention_period
  skip_final_snapshot                   = var.skip_final_snapshot
  snapshot_identifier                   = var.snapshot_identifier
  storage_encrypted                     = true
  storage_type                          = var.storage_type
  subnet_ids                            = var.subnet_ids
  tags                                  = local.tags
  username                              = var.master_username
  vpc_security_group_ids                = [aws_security_group.db_security_group.id]

  timeouts = {
    create = "${var.db_instance_create_timeout}m"
    update = "${var.db_instance_update_timeout}m"
    delete = "${var.db_instance_delete_timeout}m"
  }
}

#-----------------------------------------------------------------------------
# Optional read replica. Engine, engine_version, username, password, db_name,
# kms_key_id, and db_subnet_group_name are intentionally omitted - for a
# same-region replica these are inherited from the source instance.
resource "time_sleep" "wait_for_master" {
  count = var.create_read_replica ? 1 : 0

  depends_on      = [module.db]
  create_duration = var.read_replica_creation_delay
}

resource "aws_db_instance" "read_replica" {
  count = var.create_read_replica ? 1 : 0

  identifier          = "${local.name}-rr"
  replicate_source_db = module.db.db_instance_arn
  replica_mode        = var.replica_mode

  instance_class         = coalesce(var.replica_instance_type, var.instance_type)
  vpc_security_group_ids = [aws_security_group.db_security_group.id]

  storage_type      = var.storage_type
  storage_encrypted = true
  iops              = var.master_iops
  # Not Computed in the provider, so omitting this means "set to null" rather
  # than "leave alone". RDS copies the source instance's value at replica
  # creation, so without this the first apply after create always proposes
  # tearing autoscaling back off.
  max_allocated_storage      = coalesce(var.replica_max_allocated_storage, var.max_allocated_storage)
  auto_minor_version_upgrade = var.auto_minor_version_upgrade
  apply_immediately          = var.apply_immediately
  deletion_protection        = var.replica_deletion_protection
  skip_final_snapshot        = true

  # Same story as max_allocated_storage above: not Computed in the provider, so
  # omitting it means "false", not "leave alone". RDS copies the source
  # instance's setting at replica creation, so without this every plan proposes
  # turning Performance Insights back off on the replica.
  performance_insights_enabled          = coalesce(var.replica_performance_insights_enabled, var.performance_insights_enabled)
  performance_insights_retention_period = coalesce(var.replica_performance_insights_enabled, var.performance_insights_enabled) ? var.performance_insights_retention_period : null

  tags = merge(
    var.replica_backup_policy == null ? local.tags : { for k, v in local.tags : k => v if k != "backup:policy" },
    var.replica_backup_policy != null && var.replica_backup_policy != "" ? { "backup:policy" = var.replica_backup_policy } : {},
    { "yleo:role" = "read-replica" }
  )

  timeouts {
    create = "${var.db_instance_create_timeout}m"
    update = "${var.db_instance_update_timeout}m"
    delete = "${var.db_instance_delete_timeout}m"
  }

  depends_on = [time_sleep.wait_for_master]
}

#-----------------------------------------------------------------------------
# Define the paramter group explicitly. Do not let the db module above
# create it. This is all to get around the issue with Oracle requiring
# database names to be in CAPS and
resource "aws_db_parameter_group" "db_parameter_group" {
  name_prefix = local.name
  description = "Terraform managed parameter group for ${local.name}"
  family      = var.family
  tags        = local.tags
  dynamic "parameter" {
    for_each = var.db_parameters
    content {
      name         = parameter.value.name
      value        = parameter.value.value
      apply_method = parameter.value.apply_method
    }
  }
}

#-----------------------------------------------------------------------------
resource "aws_secretsmanager_secret" "db" {
  count       = var.manage_master_user_password ? 0 : 1
  name_prefix = "database/${local.name}/master-"
  description = "Master password for ${var.master_username} in ${local.name}"
  tags        = local.tags
}

resource "aws_secretsmanager_secret_version" "db" {
  count     = var.manage_master_user_password ? 0 : 1
  secret_id = aws_secretsmanager_secret.db[count.index].id
  secret_string = jsonencode({
    "username"       = var.master_username
    "password"       = var.password != null ? var.password : random_password.root_password.result
    "host"           = module.db.db_instance_address
    "port"           = module.db.db_instance_port
    "dbname"         = module.db.db_instance_name
    "connect_string" = "${module.db.db_instance_endpoint}/${upper(var.database_name)}"
    "engine"         = "oracle"
  })
}
resource "random_password" "root_password" {
  length  = var.random_password_length
  special = false
  # An Oracle password cannot start with a number.
  # There is no way to tell Terraform to create a password that starts
  # with a character only that I am aware of, so don't use
  # numbers at all. Same with special characters (Oracle only allows #, but a pw
  # can't start with #).
  numeric = false
}

data "aws_secretsmanager_secret_version" "db" {
  count = var.manage_master_user_password ? 0 : 1
  # There will only ever be one password here. Hard coding the index.
  secret_id  = aws_secretsmanager_secret.db[0].id
  depends_on = [aws_secretsmanager_secret_version.db]
}

#-----------------------------------------------------------------------------

resource "aws_security_group" "db_security_group" {
  name   = local.name
  vpc_id = var.vpc_id
  tags   = local.tags

  dynamic "ingress" {
    for_each = concat(var.ingress_rules, local.default_ingress_rules)
    content {
      from_port   = ingress.value.from_port
      to_port     = ingress.value.to_port
      protocol    = ingress.value.protocol
      cidr_blocks = ingress.value.cidr_blocks
      description = ingress.value.description
    }
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = -1
    cidr_blocks = var.egress_cidrs
  }
}

################################################################################
# Create an IAM role to allow enhanced monitoring
################################################################################

resource "aws_iam_role" "rds_enhanced_monitoring" {
  name               = "rds-enhanced-monitoring-${local.name}"
  assume_role_policy = data.aws_iam_policy_document.rds_enhanced_monitoring.json
}

resource "aws_iam_role_policy_attachment" "rds_enhanced_monitoring" {
  role       = aws_iam_role.rds_enhanced_monitoring.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonRDSEnhancedMonitoringRole"
}

data "aws_iam_policy_document" "rds_enhanced_monitoring" {
  statement {
    actions = [
      "sts:AssumeRole",
    ]

    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["monitoring.rds.amazonaws.com"]
    }
  }
}

################################################################################
# Create an IAM role to allow access to the s3 data archive bucket
################################################################################

resource "aws_db_instance_role_association" "s3_data_archive" {
  db_instance_identifier = lower(module.db.db_instance_name)
  feature_name           = "S3_INTEGRATION"
  role_arn               = aws_iam_role.s3_data_archive.arn
}

resource "aws_iam_role" "s3_data_archive" {
  name               = "s3-data-archive-${local.name}"
  assume_role_policy = data.aws_iam_policy_document.assume_s3_data_archive_role_policy.json
}

resource "aws_iam_role_policy_attachment" "s3_data_archive" {
  role = aws_iam_role.s3_data_archive.name
  # The actions the role can execute
  policy_arn = aws_iam_policy.s3_data_archive.arn
}

resource "aws_iam_policy" "s3_data_archive" {
  name        = "s3-data-archive-${local.name}"
  description = "Terraform managed RDS Instance policy."
  policy      = data.aws_iam_policy_document.exec_s3_data_archive.json
}

data "aws_iam_policy_document" "assume_s3_data_archive_role_policy" {
  statement {
    actions = [
      "sts:AssumeRole"
    ]

    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["rds.amazonaws.com"]
    }
  }
}

data "aws_iam_policy_document" "exec_s3_data_archive" {
  statement {
    actions = [
      "s3:PutObject",
      "s3:GetObject",
      "s3:AbortMultipartUpload",
      "s3:ListBucket",
      "s3:DeleteObject",
      "s3:GetObjectVersion",
      "s3:ListMultipartUploadParts"
    ]

    resources = [
      "arn:aws:s3:::${var.archive_bucket_name}",
      "arn:aws:s3:::${var.archive_bucket_name}/*"
    ]

    effect = "Allow"

  }
}
