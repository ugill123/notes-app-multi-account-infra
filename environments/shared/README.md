# Shared Environment

Provisions the shared ECR repository and GitHub Actions OIDC role in the central AWS account (099576492599). Dev, staging, and prod accounts pull container images from this repository via cross-account IAM policies.

## What Gets Deployed

- ECR repository (`notes-app-shared`) with vulnerability scanning
- Lifecycle policy (retains last 30 images)
- Cross-account pull policy for dev, staging, and prod accounts
- GitHub OIDC identity provider
- `GitHub-Actions-ECR-Push-Role` — allows GitHub Actions to push images without access keys

## Configuration

Update `terraform.tfvars` with your GitHub details before deploying:

```hcl
github_org  = "your-github-username"
github_repo = "your-app-repo-name"
```

## Deploy

```bash
./scripts/deploy.sh shared init    # First time only
./scripts/deploy.sh shared apply   # Apply changes
./scripts/deploy.sh shared output  # View outputs (ECR URL, role ARN)
```

## Push an Image Manually

```bash
aws ecr get-login-password --region us-east-1 --profile usman-personal-shared-account | \
  docker login --username AWS --password-stdin 099576492599.dkr.ecr.us-east-1.amazonaws.com

docker build -t 099576492599.dkr.ecr.us-east-1.amazonaws.com/notes-app-shared:latest .
docker push 099576492599.dkr.ecr.us-east-1.amazonaws.com/notes-app-shared:latest
```

After the CI/CD pipeline is set up in the app repo, GitHub Actions handles image pushes automatically.

## Important

This environment must be deployed before any other environment, since dev/staging/prod reference the shared ECR repository URL.
