output "load_balancer_arn" {
  description = "Application load balancer ARN"
  value       = aws_lb.app.arn
}

output "dns_name" {
  description = "Public DNS hostname of the application load balancer"
  value       = aws_lb.app.dns_name
}

output "url" {
  description = "Public application URL using HTTPS when an ACM certificate is configured"
  value       = "${var.certificate_arn == null ? "http" : "https"}://${aws_lb.app.dns_name}"
}

output "target_group_arn" {
  description = "Target group ARN to attach to the application Auto Scaling Group"
  value       = aws_lb_target_group.app.arn
}

output "target_group_name" {
  description = "Target group name"
  value       = aws_lb_target_group.app.name
}
