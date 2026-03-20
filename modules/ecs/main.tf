# This module references an existing ECS cluster and service.
# It does not create them — it provides data sources for use by other modules
# and validates the resources exist.

data "aws_ecs_cluster" "this" {
  cluster_name = var.ecs_cluster_name
}

data "aws_ecs_service" "this" {
  cluster_arn  = data.aws_ecs_cluster.this.arn
  service_name = var.ecs_service_name
}
