variable "name_prefix" {
  type = string
}

variable "ecs_cluster_name" {
  type = string
}

variable "ecs_service_name" {
  type = string
}

variable "desired_task_count" {
  type = number
}

variable "alarm_evaluation_periods" {
  type = number
}

variable "alarm_period_seconds" {
  type = number
}
