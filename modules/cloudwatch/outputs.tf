output "alarm_name" {
  description = "CloudWatch alarm name"
  value       = aws_cloudwatch_metric_alarm.ecs_task_count.alarm_name
}

output "alarm_arn" {
  description = "CloudWatch alarm ARN"
  value       = aws_cloudwatch_metric_alarm.ecs_task_count.arn
}
