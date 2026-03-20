output "cluster_arn" {
  description = "ECS cluster ARN"
  value       = data.aws_ecs_cluster.this.arn
}

output "service_name" {
  description = "ECS service name"
  value       = data.aws_ecs_service.this.service_name
}
