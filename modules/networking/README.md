# Networking Module

Creates the foundational VPC network with a 3-tier subnet architecture.

## Resources Created

- VPC with DNS support and hostnames enabled
- Public subnets (ALB, NAT Gateway)
- Private app subnets (ECS Fargate tasks)
- Private DB subnets (RDS, fully isolated)
- Internet Gateway
- NAT Gateway(s) — single or per-AZ for HA
- Route tables and associations
- VPC Flow Logs to CloudWatch (optional)

## Usage

```hcl
module "networking" {
  source = "../../modules/networking"

  project_name        = "notes-app"
  environment         = "dev"
  vpc_cidr            = "10.10.0.0/16"
  azs                 = ["us-east-1a", "us-east-1b"]
  public_subnets      = ["10.10.1.0/24", "10.10.2.0/24"]
  private_app_subnets = ["10.10.11.0/24", "10.10.12.0/24"]
  private_db_subnets  = ["10.10.21.0/24", "10.10.22.0/24"]
  single_nat_gateway  = true
  enable_vpc_flow_logs = false
}
```

## Inputs

| Name | Description | Type | Default |
|------|-------------|------|---------|
| project_name | Project name for resource naming | string | — |
| environment | Environment name (dev, staging, prod) | string | — |
| vpc_cidr | CIDR block for the VPC | string | — |
| azs | List of Availability Zones | list(string) | — |
| public_subnets | Public subnet CIDRs | list(string) | — |
| private_app_subnets | Private app subnet CIDRs | list(string) | — |
| private_db_subnets | Private DB subnet CIDRs | list(string) | — |
| single_nat_gateway | Use a single NAT Gateway to save costs | bool | true |
| enable_vpc_flow_logs | Enable VPC Flow Logs to CloudWatch | bool | false |
| flow_log_retention_in_days | Flow log retention period | number | 14 |

## Outputs

| Name | Description |
|------|-------------|
| vpc_id | The ID of the VPC |
| public_subnet_ids | List of public subnet IDs |
| private_app_subnet_ids | List of private app subnet IDs |
| private_db_subnet_ids | List of private DB subnet IDs |
| private_app_subnet_cidrs | List of private app subnet CIDRs |
