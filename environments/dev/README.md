# Dev Environment

Development environment optimized for cost and fast iteration. Deployed to account `723239944580`.

## What Gets Deployed

- VPC (10.10.0.0/16) with 2 AZs, single NAT Gateway
- ALB (HTTP only)
- ECS Fargate (1 task, 256 CPU / 512 MiB, no auto-scaling)
- RDS PostgreSQL (db.t3.micro, single-AZ, no backups)
- GitHub OIDC identity provider + `GitHub-Actions-ECS-Deploy-Role`
- No VPC Flow Logs, no deletion protection, no final snapshot

## Deploy

```bash
./scripts/deploy.sh dev init    # First time only
./scripts/deploy.sh dev plan    # Preview changes
./scripts/deploy.sh dev apply   # Apply changes
./scripts/deploy.sh dev output  # View outputs
```

## CI/CD

Pushes to the `dev` branch in the app repo automatically build and deploy to this environment via GitHub Actions.

## Teardown

```bash
./scripts/deploy.sh dev destroy
```

No final snapshot is created and deletion protection is off, so teardown is clean and fast.
