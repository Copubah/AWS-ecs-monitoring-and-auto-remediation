locals {
  name_prefix = "${var.project_name}-${var.environment}"
}

module "iam" {
  source = "./modules/iam"

  name_prefix      = local.name_prefix
  aws_region       = var.aws_region
  ecs_cluster_name = var.ecs_cluster_name
  ecs_service_name = var.ecs_service_name
}

module "ecs" {
  source = "./modules/ecs"

  name_prefix        = local.name_prefix
  ecs_cluster_name   = var.ecs_cluster_name
  ecs_service_name   = var.ecs_service_name
  desired_task_count = var.desired_task_count
}

module "cloudwatch" {
  source = "./modules/cloudwatch"

  name_prefix              = local.name_prefix
  ecs_cluster_name         = var.ecs_cluster_name
  ecs_service_name         = var.ecs_service_name
  desired_task_count       = var.desired_task_count
  alarm_evaluation_periods = var.alarm_evaluation_periods
  alarm_period_seconds     = var.alarm_period_seconds
}

module "lambda" {
  source = "./modules/lambda"

  name_prefix           = local.name_prefix
  aws_region            = var.aws_region
  ecs_cluster_name      = var.ecs_cluster_name
  ecs_service_name      = var.ecs_service_name
  lambda_role_arn       = module.iam.lambda_role_arn
  slack_webhook_ssm_arn = module.ssm_slack.ssm_parameter_arn
  slack_webhook_ssm_name = module.ssm_slack.ssm_parameter_name
}

module "ssm_slack" {
  source = "./modules/ssm"

  name_prefix       = local.name_prefix
  slack_webhook_url = var.slack_webhook_url
}

module "eventbridge" {
  source = "./modules/eventbridge"

  name_prefix          = local.name_prefix
  alarm_name           = module.cloudwatch.alarm_name
  lambda_function_arn  = module.lambda.lambda_function_arn
  lambda_function_name = module.lambda.lambda_function_name
}
