# Production Environment

Production environment with high availability, security hardening, and data protection. Deployed to account `288280712573`.

## What Gets Deployed

- VPC (10.30.0.0/16) with 2 AZs, HA NAT Gateways (1 per AZ)
- ALB (HTTP, HTTPS ready with TLS 1.3)
- ECS Fargate (2 tasks, 1024 CPU / 2048 MiB, auto-scaling 2-10 tasks)
- RDS PostgreSQL (db.t3.large, Multi-AZ, 7-day backups)
- VPC Flow Logs (30-day retention)
- Deletion protection enabled on RDS
- Final snapshot required on destroy
- 30-day Secrets Manager recovery window
- GitHub OIDC identity provider + `GitHub-Actions-ECS-Deploy-Role`

## Deploy

```bash
./scripts/deploy.sh prod init    # First time only
./scripts/deploy.sh prod plan    # Preview changes
./scripts/deploy.sh prod apply   # Apply changes
./scripts/deploy.sh prod output  # View outputs
```

## CI/CD

Pushes to the `main` branch in the app repo automatically build and deploy to this environment via GitHub Actions. Main is production.

## Enabling HTTPS

Requires a domain name and ACM certificate:

1. Request an ACM certificate in `us-east-1`
2. Update `terraform.tfvars`:
   ```hcl
   enable_https    = true
   certificate_arn = "arn:aws:acm:us-east-1:288280712573:certificate/YOUR-CERT-ID"
   ```
3. Apply: `./scripts/deploy.sh prod apply`

## Teardown

Production has safety guards that must be disabled before destroy:

1. Set `deletion_protection = false` in `terraform.tfvars`
2. Apply the change: `./scripts/deploy.sh prod apply`
3. Then destroy: `./scripts/deploy.sh prod destroy`

A final snapshot named `notes-app-prod-final-snapshot` will be created automatically. Secrets Manager secrets enter a 30-day recovery window before permanent deletion.
