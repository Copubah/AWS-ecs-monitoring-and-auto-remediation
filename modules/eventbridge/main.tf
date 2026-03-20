resource "aws_cloudwatch_event_rule" "alarm_state_change" {
  name        = "${var.name_prefix}-ecs-alarm-state-change"
  description = "Captures CloudWatch alarm state changes (ALARM and OK) for ECS task count"

  event_pattern = jsonencode({
    source      = ["aws.cloudwatch"]
    detail-type = ["CloudWatch Alarm State Change"]
    detail = {
      alarmName = [var.alarm_name]
      state = {
        value = ["ALARM", "OK"]
      }
    }
  })

  tags = {
    Name = "${var.name_prefix}-ecs-alarm-state-change"
  }
}

resource "aws_cloudwatch_event_target" "lambda" {
  rule      = aws_cloudwatch_event_rule.alarm_state_change.name
  target_id = "EcsSelfHealingLambda"
  arn       = var.lambda_function_arn
}

resource "aws_lambda_permission" "allow_eventbridge" {
  statement_id  = "AllowEventBridgeInvoke"
  action        = "lambda:InvokeFunction"
  function_name = var.lambda_function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.alarm_state_change.arn
}
