output "ssm_parameter_arn" {
  description = "ARN of the SSM parameter storing the Slack webhook URL"
  value       = aws_ssm_parameter.slack_webhook.arn
}

output "ssm_parameter_name" {
  description = "Name of the SSM parameter"
  value       = aws_ssm_parameter.slack_webhook.name
}
