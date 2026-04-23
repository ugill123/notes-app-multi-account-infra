# =============================================================================
# Dev Environment Configuration
# =============================================================================

# --- Account & Auth ---
sso_profile       = "usman-personal-shared-account"
target_account_id = "723239944580"
environment       = "dev"
project_name      = "notes-app"

# --- Network Foundation ---
vpc_cidr            = "10.10.0.0/16"
azs                 = ["us-east-1a", "us-east-1b"]
public_subnets      = ["10.10.1.0/24", "10.10.2.0/24"]
private_app_subnets = ["10.10.11.0/24", "10.10.12.0/24"]
private_db_subnets  = ["10.10.21.0/24", "10.10.22.0/24"]
single_nat_gateway  = true       # Cost optimization: 1 NAT Gateway
enable_vpc_flow_logs = false     # Disabled in dev to save costs

# --- Database ---
db_instance_class              = "db.t3.micro"
multi_az                       = false
allocated_storage              = 20
backup_retention_period        = 0
deletion_protection            = false
skip_final_snapshot            = true
secret_recovery_window_in_days = 0   # Immediate deletion in dev

# --- Load Balancer ---
enable_https    = false
certificate_arn = ""

# --- Compute (ECS Fargate) ---
ecr_repository_url  = "099576492599.dkr.ecr.us-east-1.amazonaws.com/notes-app-shared"
container_image_tag = "latest"
container_port      = 3000
cpu                 = 256
memory              = 512
desired_count       = 1
health_check_path   = "/health"
enable_autoscaling  = false

# --- GitHub OIDC ---
github_org  = "ugill123"
github_repo = "ecs-notes-app-cicd"
