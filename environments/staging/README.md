# Staging Environment

Pre-production environment that mirrors prod architecture at reduced scale. Deployed to account `716911968999`. Used for integration testing and validation before production deployments.

## What Gets Deployed

- VPC (10.20.0.0/16) with 2 AZs, single NAT Gateway
- ALB (HTTP only, HTTPS ready)
- ECS Fargate (1 task, 512 CPU / 1024 MiB, no auto-scaling)
- RDS PostgreSQL (db.t3.micro, single-AZ, 1-day backups)
- VPC Flow Logs (14-day retention)
- 7-day Secrets Manager recovery window
- GitHub OIDC identity provider + `GitHub-Actions-ECS-Deploy-Role`

## Deploy

```bash
./scripts/deploy.sh staging init    # First time only
./scripts/deploy.sh staging plan    # Preview changes
./scripts/deploy.sh staging apply   # Apply changes
./scripts/deploy.sh staging output  # View outputs
```

## CI/CD

Pushes to the `staging` branch in the app repo automatically build and deploy to this environment via GitHub Actions.

## Teardown

```bash
./scripts/deploy.sh staging destroy
```
