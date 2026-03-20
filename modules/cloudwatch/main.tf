resource "aws_cloudwatch_metric_alarm" "ecs_task_count" {
  alarm_name          = "${var.name_prefix}-ecs-task-count-low"
  alarm_description   = "Triggers when ECS RunningTaskCount drops below desired count for ${var.ecs_service_name}"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = var.alarm_evaluation_periods
  period              = var.alarm_period_seconds
  metric_name         = "RunningTaskCount"
  namespace           = "ECS/ContainerInsights"
  statistic           = "Average"
  threshold           = var.desired_task_count
  treat_missing_data  = "breaching"

  dimensions = {
    ClusterName = var.ecs_cluster_name
    ServiceName = var.ecs_service_name
  }

  tags = {
    Name = "${var.name_prefix}-ecs-task-count-low"
  }
}
