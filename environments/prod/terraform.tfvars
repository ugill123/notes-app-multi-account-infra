# =============================================================================
# Production Environment Configuration
# =============================================================================

# --- Account & Auth ---
sso_profile       = "usman-personal-shared-account"
target_account_id = "288280712573"
environment       = "prod"
project_name      = "notes-app"

# --- Network Foundation ---
vpc_cidr            = "10.30.0.0/16"
azs                 = ["us-east-1a", "us-east-1b"]
public_subnets      = ["10.30.1.0/24", "10.30.2.0/24"]
private_app_subnets = ["10.30.11.0/24", "10.30.12.0/24"]
private_db_subnets  = ["10.30.21.0/24", "10.30.22.0/24"]
single_nat_gateway  = false      # HA: 1 NAT Gateway per AZ
enable_vpc_flow_logs = true      # Enabled for prod auditing
flow_log_retention_in_days = 30

# --- Database ---
db_instance_class              = "db.t3.large"
multi_az                       = true
allocated_storage              = 100
backup_retention_period        = 7
deletion_protection            = true    # Prevent accidental deletion
skip_final_snapshot            = false   # Always create final snapshot
final_snapshot_identifier      = "notes-app-prod-final-snapshot"
secret_recovery_window_in_days = 30      # 30-day recovery window

# --- Load Balancer ---
# Set enable_https = true and provide certificate_arn when ACM certificate is ready
enable_https    = false
certificate_arn = ""

# --- Compute (ECS Fargate) ---
ecr_repository_url  = "099576492599.dkr.ecr.us-east-1.amazonaws.com/notes-app-shared"
container_image_tag = "latest"
container_port      = 3000
cpu                 = 1024
memory              = 2048
desired_count       = 2
health_check_path   = "/health"
enable_autoscaling  = true
min_capacity        = 2
max_capacity        = 10

# --- GitHub OIDC ---
github_org  = "ugill123"
github_repo = "ecs-notes-app-cicd"
