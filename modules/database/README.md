# Database Module

Provisions an RDS PostgreSQL instance with credentials stored in AWS Secrets Manager.

## Resources Created

- Random password generation
- Secrets Manager secret with DB credentials
- DB subnet group
- Security group (SG-reference or CIDR-based ingress)
- RDS PostgreSQL instance (gp3 storage)

## Security

The module creates a CIDR-based ingress rule as a baseline. For tighter security, an `aws_security_group_rule` is added at the environment level to allow traffic only from the ECS security group. This pattern avoids circular module dependencies (compute needs DB outputs, DB would need compute SG).

## Usage

```hcl
module "database" {
  source = "../../modules/database"

  project_name             = "notes-app"
  environment              = "dev"
  vpc_id                   = module.networking.vpc_id
  private_db_subnet_ids    = module.networking.private_db_subnet_ids
  private_app_subnet_cidrs = module.networking.private_app_subnet_cidrs

  db_instance_class              = "db.t3.micro"
  multi_az                       = false
  allocated_storage              = 20
  backup_retention_period        = 0
  deletion_protection            = false
  skip_final_snapshot            = true
  secret_recovery_window_in_days = 0
}

# Add SG-to-SG rule at environment level to avoid circular dependency
resource "aws_security_group_rule" "db_from_ecs" {
  type                     = "ingress"
  from_port                = 5432
  to_port                  = 5432
  protocol                 = "tcp"
  security_group_id        = module.database.db_security_group_id
  source_security_group_id = module.compute.ecs_security_group_id
  description              = "PostgreSQL access from ECS tasks"
}
```

## Inputs

| Name | Description | Type | Default |
|------|-------------|------|---------|
| project_name | Project name for resource naming | string | — |
| environment | Environment name | string | — |
| vpc_id | VPC ID for the security group | string | — |
| private_db_subnet_ids | Subnet IDs for DB placement | list(string) | — |
| private_app_subnet_cidrs | App subnet CIDRs (fallback access) | list(string) | — |
| db_instance_class | RDS instance class | string | — |
| multi_az | Enable Multi-AZ deployment | bool | — |
| allocated_storage | Storage in GB | number | — |
| backup_retention_period | Backup retention in days | number | — |
| engine_version | PostgreSQL major version | string | "15" |
| deletion_protection | Prevent accidental deletion | bool | false |
| skip_final_snapshot | Skip final snapshot on delete | bool | true |
| final_snapshot_identifier | Name for final snapshot | string | null |
| secret_recovery_window_in_days | Secret recovery window | number | 0 |

## Outputs

| Name | Description |
|------|-------------|
| db_endpoint | RDS connection endpoint |
| db_secret_arn | Secrets Manager secret ARN |
| db_security_group_id | Database security group ID |
