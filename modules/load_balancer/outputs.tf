output "alb_dns_name" {
  description = "The public DNS name of the load balancer"
  value       = aws_lb.this.dns_name
}

output "alb_arn" {
  description = "The ARN of the load balancer"
  value       = aws_lb.this.arn
}

output "alb_listener_arn" {
  description = "The ARN of the primary listener (HTTPS if enabled, otherwise HTTP)"
  value       = var.enable_https ? aws_lb_listener.https[0].arn : aws_lb_listener.http.arn
}

output "alb_security_group_id" {
  description = "The ID of the ALB security group (so ECS can accept traffic from it)"
  value       = aws_security_group.alb_sg.id
}
