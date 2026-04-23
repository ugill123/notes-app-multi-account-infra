# Compute Module

Deploys the application on ECS Fargate with ALB integration, IAM roles, logging, and optional auto-scaling.

## Resources Created

- ECS Cluster with Container Insights
- CloudWatch Log Group (30-day retention)
- IAM Execution Role (ECR pull, CloudWatch logs, Secrets Manager read)
- IAM Task Role (application-level permissions)
- ECS Security Group (accepts traffic only from ALB)
- ALB Target Group (IP-based, for Fargate)
- ALB Listener Rule (forwards `/*` to ECS)
- ECS Task Definition (Fargate, awsvpc networking)
- ECS Service
- Auto-scaling target and CPU-based scaling policy (optional)

## How It Works

1. The ALB receives traffic and forwards it to the ECS target group
2. ECS tasks run in private app subnets with no public IP
3. Tasks pull images from the shared ECR via NAT Gateway
4. DB credentials (`DB_USER`, `DB_PASSWORD`) are injected from Secrets Manager as individual container secrets
5. DB connection info (`DB_HOST`, `DB_PORT`, `DB_NAME`) is passed as plain environment variables
6. Application logs stream to CloudWatch

## Container Environment Variables

| Variable | Source | Description |
|----------|--------|-------------|
| `NODE_ENV` | Plain env | Environment name (dev, staging, prod) |
| `PORT` | Plain env | Container listening port |
| `DB_HOST` | Plain env | RDS hostname (extracted from endpoint, without port) |
| `DB_PORT` | Plain env | Database port (5432) |
| `DB_NAME` | Plain env | Database name (notesdb) |
| `DB_USER` | Secrets Manager | Database username |
| `DB_PASSWORD` | Secrets Manager | Database password |

## Usage

```hcl
module "compute" {
  source = "../../modules/compute"

  project_name           = "notes-app"
  environment            = "dev"
  vpc_id                 = module.networking.vpc_id
  private_app_subnet_ids = module.networking.private_app_subnet_ids
  alb_security_group_id  = module.load_balancer.alb_security_group_id
  alb_listener_arn       = module.load_balancer.alb_listener_arn
  ecr_repository_url     = "099576492599.dkr.ecr.us-east-1.amazonaws.com/notes-app-shared"
  container_image_tag    = "latest"
  container_port         = 3000
  cpu                    = 256
  memory                 = 512
  desired_count          = 1
  health_check_path      = "/health"
  db_secret_arn          = module.database.db_secret_arn
  db_endpoint            = module.database.db_endpoint
  enable_autoscaling     = false
}
```

## Inputs

| Name | Description | Type | Default |
|------|-------------|------|---------|
| project_name | Project name | string | — |
| environment | Environment name | string | — |
| vpc_id | VPC ID | string | — |
| private_app_subnet_ids | Subnets for ECS tasks | list(string) | — |
| alb_security_group_id | ALB security group ID | string | — |
| alb_listener_arn | ALB listener ARN | string | — |
| ecr_repository_url | ECR repository URL | string | — |
| container_image_tag | Image tag to deploy | string | "latest" |
| container_port | Container listening port | number | 3000 |
| cpu | Fargate CPU units | number | 256 |
| memory | Fargate memory (MiB) | number | 512 |
| desired_count | Number of ECS tasks | number | 1 |
| health_check_path | ALB health check path | string | "/health" |
| db_secret_arn | Secrets Manager ARN for DB creds | string | — |
| db_endpoint | RDS endpoint (host:port format) | string | — |
| enable_autoscaling | Enable auto-scaling | bool | false |
| min_capacity | Min tasks (autoscaling) | number | 1 |
| max_capacity | Max tasks (autoscaling) | number | 4 |
| cpu_target_value | Target CPU % for scaling | number | 70 |

## Outputs

| Name | Description |
|------|-------------|
| ecs_cluster_name | ECS cluster name |
| ecs_cluster_arn | ECS cluster ARN |
| ecs_service_name | ECS service name |
| ecs_security_group_id | ECS tasks security group ID |
| ecs_task_role_arn | Task role ARN |
| ecs_execution_role_arn | Execution role ARN |
| cloudwatch_log_group_name | CloudWatch log group name |
