# Load Balancer Module

Creates an internet-facing Application Load Balancer with optional HTTPS support.

## Resources Created

- ALB security group (HTTP + optional HTTPS ingress)
- Application Load Balancer
- HTTP listener (serves traffic or redirects to HTTPS)
- HTTPS listener with TLS 1.3 (optional, when `enable_https = true`)

## HTTPS Support

When `enable_https` is set to `true`:
- An HTTPS listener is created on port 443 with the provided ACM certificate
- The HTTP listener automatically redirects all traffic to HTTPS (301)
- TLS policy `ELBSecurityPolicy-TLS13-1-2-2021-06` is used (TLS 1.2+ only)

When `enable_https` is `false`:
- Only the HTTP listener on port 80 is active
- Returns a 404 fixed response until a compute service attaches

## Usage

```hcl
module "load_balancer" {
  source = "../../modules/load_balancer"

  project_name      = "notes-app"
  environment       = "prod"
  vpc_id            = module.networking.vpc_id
  public_subnet_ids = module.networking.public_subnet_ids
  enable_https      = true
  certificate_arn   = "arn:aws:acm:us-east-1:123456789012:certificate/abc-123"
}
```

## Inputs

| Name | Description | Type | Default |
|------|-------------|------|---------|
| project_name | Project name for tagging | string | — |
| environment | Environment name | string | — |
| vpc_id | VPC ID | string | — |
| public_subnet_ids | Public subnet IDs for ALB placement | list(string) | — |
| enable_https | Enable HTTPS listener | bool | false |
| certificate_arn | ACM certificate ARN for HTTPS | string | "" |

## Outputs

| Name | Description |
|------|-------------|
| alb_dns_name | Public DNS name of the ALB |
| alb_arn | ARN of the ALB |
| alb_listener_arn | ARN of the primary listener (HTTPS if enabled, else HTTP) |
| alb_security_group_id | Security group ID of the ALB |
