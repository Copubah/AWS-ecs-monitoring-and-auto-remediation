variable "name_prefix" {
  type = string
}

variable "aws_region" {
  type = string
}

variable "ecs_cluster_name" {
  type = string
}

variable "ecs_service_name" {
  type = string
}

variable "lambda_role_arn" {
  type = string
}

variable "slack_webhook_ssm_arn" {
  type = string
}

variable "slack_webhook_ssm_name" {
  type = string
}
