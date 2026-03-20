variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project name used for resource naming and tagging"
  type        = string
  default     = "self-healing-ecs"
}

variable "environment" {
  description = "Deployment environment (e.g. dev, staging, prod)"
  type        = string
  default     = "prod"
}

variable "ecs_cluster_name" {
  description = "Name of the ECS cluster"
  type        = string
}

variable "ecs_service_name" {
  description = "Name of the ECS service to monitor and heal"
  type        = string
}

variable "slack_webhook_url" {
  description = "Slack Incoming Webhook URL (stored in SSM)"
  type        = string
  sensitive   = true
}

variable "desired_task_count" {
  description = "Desired number of running ECS tasks"
  type        = number
  default     = 2
}

variable "alarm_evaluation_periods" {
  description = "Number of evaluation periods before triggering alarm"
  type        = number
  default     = 2
}

variable "alarm_period_seconds" {
  description = "Period in seconds for each CloudWatch alarm evaluation"
  type        = number
  default     = 60
}
