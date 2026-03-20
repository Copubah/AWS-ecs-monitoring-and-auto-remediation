output "ecs_cluster_name" {
  description = "ECS cluster name"
  value       = var.ecs_cluster_name
}

output "ecs_service_name" {
  description = "ECS service name"
  value       = var.ecs_service_name
}

output "cloudwatch_alarm_name" {
  description = "CloudWatch alarm monitoring ECS task count"
  value       = module.cloudwatch.alarm_name
}

output "lambda_function_name" {
  description = "Lambda function responsible for self-healing"
  value       = module.lambda.lambda_function_name
}

output "lambda_function_arn" {
  description = "Lambda function ARN"
  value       = module.lambda.lambda_function_arn
}

output "eventbridge_rule_name" {
  description = "EventBridge rule name"
  value       = module.eventbridge.rule_name
}

output "ssm_slack_webhook_name" {
  description = "SSM parameter name storing the Slack webhook URL"
  value       = module.ssm_slack.ssm_parameter_name
}
