output "rule_name" {
  description = "EventBridge rule name"
  value       = aws_cloudwatch_event_rule.alarm_state_change.name
}

output "rule_arn" {
  description = "EventBridge rule ARN"
  value       = aws_cloudwatch_event_rule.alarm_state_change.arn
}
