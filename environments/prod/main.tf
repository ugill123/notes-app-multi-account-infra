# =============================================================================
# Production Environment
# =============================================================================

# --- Networking ---
module "networking" {
  source = "../../modules/networking"

  project_name               = var.project_name
  environment                = var.environment
  vpc_cidr                   = var.vpc_cidr
  single_nat_gateway         = var.single_nat_gateway
  azs                        = var.azs
  public_subnets             = var.public_subnets
  private_app_subnets        = var.private_app_subnets
  private_db_subnets         = var.private_db_subnets
  enable_vpc_flow_logs       = var.enable_vpc_flow_logs
  flow_log_retention_in_days = var.flow_log_retention_in_days
}

# --- Load Balancer ---
module "load_balancer" {
  source = "../../modules/load_balancer"

  project_name      = var.project_name
  environment       = var.environment
  vpc_id            = module.networking.vpc_id
  public_subnet_ids = module.networking.public_subnet_ids
  enable_https      = var.enable_https
  certificate_arn   = var.certificate_arn
}

# --- Database ---
module "database" {
  source = "../../modules/database"

  project_name                   = var.project_name
  environment                    = var.environment
  vpc_id                         = module.networking.vpc_id
  private_db_subnet_ids          = module.networking.private_db_subnet_ids
  private_app_subnet_cidrs       = module.networking.private_app_subnet_cidrs
  db_instance_class              = var.db_instance_class
  multi_az                       = var.multi_az
  allocated_storage              = var.allocated_storage
  backup_retention_period        = var.backup_retention_period
  deletion_protection            = var.deletion_protection
  skip_final_snapshot            = var.skip_final_snapshot
  final_snapshot_identifier      = var.final_snapshot_identifier
  secret_recovery_window_in_days = var.secret_recovery_window_in_days
}

# --- Compute (ECS Fargate) ---
module "compute" {
  source = "../../modules/compute"

  project_name           = var.project_name
  environment            = var.environment
  vpc_id                 = module.networking.vpc_id
  private_app_subnet_ids = module.networking.private_app_subnet_ids
  alb_security_group_id  = module.load_balancer.alb_security_group_id
  alb_listener_arn       = module.load_balancer.alb_listener_arn
  ecr_repository_url     = var.ecr_repository_url
  container_image_tag    = var.container_image_tag
  container_port         = var.container_port
  cpu                    = var.cpu
  memory                 = var.memory
  desired_count          = var.desired_count
  health_check_path      = var.health_check_path
  db_secret_arn          = module.database.db_secret_arn
  db_endpoint            = module.database.db_endpoint
  enable_autoscaling     = var.enable_autoscaling
  min_capacity           = var.min_capacity
  max_capacity           = var.max_capacity
}

# --- Wire ECS security group into DB (avoids circular dependency) ---
resource "aws_security_group_rule" "db_from_ecs" {
  type                     = "ingress"
  from_port                = 5432
  to_port                  = 5432
  protocol                 = "tcp"
  security_group_id        = module.database.db_security_group_id
  source_security_group_id = module.compute.ecs_security_group_id
  description              = "PostgreSQL access from ECS tasks"
}

# --- GitHub OIDC (ECS Deploy Role) ---
module "github_oidc" {
  source = "../../modules/github_oidc"

  project_name           = var.project_name
  environment            = var.environment
  github_org             = var.github_org
  github_repo            = var.github_repo
  role_type              = "ecs_deploy"
  ecs_execution_role_arn = module.compute.ecs_execution_role_arn
  ecs_task_role_arn      = module.compute.ecs_task_role_arn
}
