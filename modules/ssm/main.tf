resource "aws_ssm_parameter" "slack_webhook" {
  name        = "/${var.name_prefix}/slack-webhook-url"
  description = "Slack Incoming Webhook URL for ECS self-healing alerts"
  type        = "SecureString"
  value       = var.slack_webhook_url

  tags = {
    Name = "${var.name_prefix}-slack-webhook-url"
  }
}
