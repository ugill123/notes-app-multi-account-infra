# Scripts

## deploy.sh

Wrapper script for running Terraform commands against any environment.

### Usage

```bash
./scripts/deploy.sh <environment> [action]
```

### Environments

- `shared` — Shared account (ECR repository)
- `dev` — Development
- `staging` — Staging
- `prod` — Production

### Actions

| Action    | Description                          | Default |
|-----------|--------------------------------------|---------|
| `init`    | Initialize Terraform with S3 backend | —       |
| `plan`    | Preview infrastructure changes       | Yes     |
| `apply`   | Apply changes (interactive confirm)  | —       |
| `destroy` | Tear down all resources              | —       |
| `output`  | Show Terraform outputs               | —       |

### Examples

```bash
./scripts/deploy.sh shared init      # Initialize shared account
./scripts/deploy.sh dev plan         # Preview dev changes
./scripts/deploy.sh staging apply    # Deploy to staging
./scripts/deploy.sh prod output      # View prod outputs
```
