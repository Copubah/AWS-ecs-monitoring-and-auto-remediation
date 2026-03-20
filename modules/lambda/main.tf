data "archive_file" "lambda_zip" {
  type        = "zip"
  source_file = "${path.module}/function/handler.py"
  output_path = "${path.module}/function/handler.zip"
}

resource "aws_cloudwatch_log_group" "lambda" {
  name              = "/aws/lambda/${var.name_prefix}-healer"
  retention_in_days = 14

  tags = {
    Name = "${var.name_prefix}-healer-logs"
  }
}

resource "aws_lambda_function" "healer" {
  function_name    = "${var.name_prefix}-healer"
  description      = "Self-healing Lambda: restarts ECS service and sends Slack alerts"
  role             = var.lambda_role_arn
  handler          = "handler.lambda_handler"
  runtime          = "python3.12"
  filename         = data.archive_file.lambda_zip.output_path
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256
  timeout          = 30

  environment {
    variables = {
      ECS_CLUSTER_NAME       = var.ecs_cluster_name
      ECS_SERVICE_NAME       = var.ecs_service_name
      SLACK_WEBHOOK_SSM_NAME = var.slack_webhook_ssm_name
    }
  }

  depends_on = [aws_cloudwatch_log_group.lambda]

  tags = {
    Name = "${var.name_prefix}-healer"
  }
}
