# Notes App - AWS Infrastructure (Terraform)

Multi-environment AWS infrastructure for the [Notes App](https://github.com/ugill123/ecs-notes-app-cicd), built with Terraform using a modular architecture deployed across isolated AWS accounts.

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────────┐
│                        Shared Account                           │
│              ┌──────────────┐  ┌───────────────────┐            │
│              │  ECR (Shared)│  │ GitHub OIDC        │            │
│              │              │  │ ECR Push Role      │            │
│              └──────┬───────┘  └───────────────────┘            │
│                     │ Cross-account pull                        │
├─────────────────────┼───────────────────────────────────────────┤
│  Dev / Staging / Prod                                           │
│                     │                                           │
│  ┌──────────────────┼───────────────────────────────────────┐   │
│  │                  ▼        VPC                             │   │
│  │  ┌─────────────┐  ┌──────────────┐  ┌────────────────┐  │   │
│  │  │ Public      │  │ Private App  │  │ Private DB     │  │   │
│  │  │ Subnets     │  │ Subnets      │  │ Subnets        │  │   │
│  │  │             │  │              │  │                │  │   │
│  │  │  ┌───────┐  │  │  ┌────────┐  │  │  ┌──────────┐  │  │   │
│  │  │  │  ALB  │──┼──┼─▶│  ECS   │──┼──┼─▶│   RDS    │  │  │   │
│  │  │  └───────┘  │  │  │ Fargate│  │  │  │ Postgres │  │  │   │
│  │  │  ┌───────┐  │  │  └────────┘  │  │  └──────────┘  │  │   │
│  │  │  │  NAT  │  │  │              │  │                │  │   │
│  │  │  └───────┘  │  │              │  │                │  │   │
│  │  └─────────────┘  └──────────────┘  └────────────────┘  │   │
│  │                                                          │   │
│  │  ┌───────────────────┐                                   │   │
│  │  │ GitHub OIDC        │                                   │   │
│  │  │ ECS Deploy Role    │                                   │   │
│  │  └───────────────────┘                                   │   │
│  └──────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────┘
```

## Project Structure

```
.
├── environments/
│   ├── shared/          # Shared account (ECR + GitHub OIDC push role)
│   ├── dev/             # Development environment
│   ├── staging/         # Staging environment
│   └── prod/            # Production environment
├── modules/
│   ├── networking/      # VPC, subnets, NAT, route tables, flow logs
│   ├── database/        # RDS PostgreSQL, Secrets Manager
│   ├── load_balancer/   # ALB with HTTP/HTTPS support
│   ├── compute/         # ECS Fargate, auto-scaling, IAM roles
│   ├── ecr/             # ECR repository with cross-account access
│   └── github_oidc/     # GitHub Actions OIDC provider and IAM roles
├── scripts/
│   └── deploy.sh        # Deployment helper script
└── README.md
```

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/install) >= 1.5.0
- [AWS CLI v2](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html)
- AWS SSO configured with a profile for each account
- S3 backend bucket and DynamoDB lock table already provisioned
- `Terraform-Deploy-Role` IAM role in each target account (dev, staging, prod)

## AWS Accounts

| Environment | Account ID     | VPC CIDR        |
|-------------|----------------|-----------------|
| Shared      | 099576492599   | N/A (ECR only)  |
| Dev         | 723239944580   | 10.10.0.0/16    |
| Staging     | 716911968999   | 10.20.0.0/16    |
| Prod        | 288280712573   | 10.30.0.0/16    |

## Bootstrap — Cross-Account Roles

Before Terraform can manage resources in dev, staging, and prod accounts, each account needs a `Terraform-Deploy-Role` that the shared account can assume. Create this role in each target account (dev, staging, prod):

### 1. Create the IAM Role in each target account

Go to IAM → Roles → Create Role in each account (dev, staging, prod):

- Trusted entity type: **AWS Account**
- Account ID: `099576492599` (your shared account)
- Role name: `Terraform-Deploy-Role`
- Permissions: `AdministratorAccess` (or a scoped-down policy for production)

### 2. Trust Policy

Each role should have this trust policy allowing the shared account to assume it:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "AWS": "arn:aws:iam::099576492599:root"
      },
      "Action": "sts:AssumeRole",
      "Condition": {}
    }
  ]
}
```

### 3. Verify

| Account     | Account ID     | Role ARN                                                        |
|-------------|----------------|-----------------------------------------------------------------|
| Dev         | 723239944580   | `arn:aws:iam::723239944580:role/Terraform-Deploy-Role`          |
| Staging     | 716911968999   | `arn:aws:iam::716911968999:role/Terraform-Deploy-Role`          |
| Prod        | 288280712573   | `arn:aws:iam::288280712573:role/Terraform-Deploy-Role`          |

These roles are referenced in each environment's `providers.tf` via `assume_role`. The shared account's `providers.tf` does not use `assume_role` since you authenticate directly into it via SSO.

---

## Quick Start

### 1. Authenticate with AWS SSO

```bash
aws sso login --profile usman-personal-shared-account
```

### 2. Update GitHub details

Edit `github_org` and `github_repo` in all `terraform.tfvars` files to match your app repository.

### 3. Deploy the shared ECR repository first

```bash
./scripts/deploy.sh shared init
./scripts/deploy.sh shared apply
```

### 4. Push a container image to shared ECR

```bash
# Authenticate Docker to ECR
aws ecr get-login-password --region us-east-1 --profile usman-personal-shared-account | \
  docker login --username AWS --password-stdin 099576492599.dkr.ecr.us-east-1.amazonaws.com

# Build and push from your app repo directory
docker build -t 099576492599.dkr.ecr.us-east-1.amazonaws.com/notes-app-shared:latest .
docker push 099576492599.dkr.ecr.us-east-1.amazonaws.com/notes-app-shared:latest
```

### 5. Deploy environments

```bash
./scripts/deploy.sh dev init
./scripts/deploy.sh dev apply

./scripts/deploy.sh staging init
./scripts/deploy.sh staging apply

./scripts/deploy.sh prod init
./scripts/deploy.sh prod apply
```

## Deployment Order

1. `shared` — ECR repository + GitHub OIDC push role (must be first)
2. Push a container image to the shared ECR
3. `dev` / `staging` / `prod` — can be deployed independently (each creates its own OIDC deploy role)

## CI/CD Integration

This infrastructure is designed to work with a separate application repository. Terraform automatically creates all IAM roles needed for GitHub Actions using OIDC (no access keys).

### Roles Created by Terraform

| Account | Role | Purpose |
|---------|------|---------|
| Shared (099576492599) | `GitHub-Actions-ECR-Push-Role` | Push images to shared ECR |
| Dev (723239944580) | `GitHub-Actions-ECS-Deploy-Role` | Deploy to dev ECS |
| Staging (716911968999) | `GitHub-Actions-ECS-Deploy-Role` | Deploy to staging ECS |
| Prod (288280712573) | `GitHub-Actions-ECS-Deploy-Role` | Deploy to prod ECS |

### Branch → Environment Mapping (App Repo)

```
dev        branch → builds image → pushes to shared ECR → deploys to Dev
staging    branch → builds image → pushes to shared ECR → deploys to Staging
main       branch → builds image → pushes to shared ECR → deploys to Prod
```

### CI/CD Flow

```
Developer pushes to dev branch
        │
        ▼
GitHub Actions: Build & Push
        ├── Assumes GitHub-Actions-ECR-Push-Role in shared account
        ├── Builds Docker image
        └── Pushes to shared ECR
        │
        ▼
GitHub Actions: Deploy
        ├── Assumes GitHub-Actions-ECS-Deploy-Role in target account
        ├── Updates ECS task definition with new image
        └── ECS pulls image from shared ECR (cross-account policy)
```

### Promotion Workflow

```bash
# After verifying in dev
git checkout staging && git merge dev && git push     # → deploys to staging

# After verifying in staging
git checkout main && git merge staging && git push    # → deploys to prod
```

## Environment Differences

| Feature                  | Dev          | Staging      | Prod            |
|--------------------------|--------------|--------------|-----------------|
| NAT Gateways             | 1 (shared)   | 1 (shared)   | 2 (HA, per AZ)  |
| RDS Instance             | db.t3.micro  | db.t3.micro  | db.t3.large     |
| RDS Multi-AZ             | No           | No           | Yes             |
| Deletion Protection      | Off          | Off          | On              |
| Final Snapshot           | Skip         | Skip         | Required        |
| VPC Flow Logs            | Off          | On (14 days) | On (30 days)    |
| ECS Tasks                | 1            | 1            | 2 (autoscaled)  |
| ECS CPU / Memory         | 256 / 512    | 512 / 1024   | 1024 / 2048     |
| Auto-scaling             | Off          | Off          | On (2-10 tasks) |
| Secret Recovery Window   | 0 days       | 7 days       | 30 days         |
| Backup Retention         | 0 days       | 1 day        | 7 days          |

## Enabling HTTPS

To enable HTTPS on the ALB (requires a domain name and ACM certificate):

1. Request or import an ACM certificate in `us-east-1`
2. Update the environment's `terraform.tfvars`:
   ```hcl
   enable_https    = true
   certificate_arn = "arn:aws:acm:us-east-1:ACCOUNT_ID:certificate/CERT_ID"
   ```
3. Run `terraform apply` — HTTP will automatically redirect to HTTPS

## Rebuild After Destroy

If you destroy and rebuild the infrastructure, no changes are needed in the app repo. All resource names are deterministic. Just push a commit to trigger a new deployment after rebuilding.

## Teardown

```bash
# Destroy in reverse order
./scripts/deploy.sh prod destroy     # See prod README for safety guards
./scripts/deploy.sh staging destroy
./scripts/deploy.sh dev destroy
./scripts/deploy.sh shared destroy   # Last, after all envs are gone
```
