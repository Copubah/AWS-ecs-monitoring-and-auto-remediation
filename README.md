# Self-Healing ECS Service with Slack Alerting
A Terraform project that monitors an ECS Fargate service and automatically
restarts it when tasks fall below the desired count, with Slack notifications for both
ALARM and recovery (OK) states.

## Slack Alert Preview

![ECS Service Down Slack Alert](docs/alert.png)

## Architecture

```
CloudWatch Alarm (RunningTaskCount < desired)
        │
        ▼
EventBridge Rule (state = ALARM | OK)
        │
        ▼
Lambda Function (Python 3.12)
   ├── SSM Parameter Store  ──► Slack Webhook
   └── ECS UpdateService (forceNewDeployment=True)
```

## Project Structure

```
.
├── main.tf
├── variables.tf
├── outputs.tf
├── provider.tf
├── terraform.tfvars.example
└── modules/
    ├── ecs/           # Data sources for existing ECS cluster/service
    ├── iam/           # Least-privilege Lambda IAM role
    ├── cloudwatch/    # RunningTaskCount alarm
    ├── ssm/           # Slack webhook URL (SecureString)
    ├── lambda/        # Self-healing Lambda + CloudWatch log group
    │   └── function/
    │       └── handler.py
    └── eventbridge/   # Rule + Lambda permission
```

## Prerequisites

- Terraform >= 1.5.0
- AWS CLI configured with sufficient permissions
- An existing ECS Fargate cluster and service
- ECS Container Insights enabled on the cluster (required for `RunningTaskCount` metric)
- A Slack Incoming Webhook URL

### Enable Container Insights (if not already enabled)

```bash
aws ecs update-cluster-settings \
  --cluster <your-cluster-name> \
  --settings name=containerInsights,value=enabled
```

## Deploy

1. Copy and fill in your variables:

```bash
cp terraform.tfvars.example terraform.tfvars
# edit terraform.tfvars with your values
```

2. Initialize and deploy:

```bash
terraform init
terraform plan
terraform apply
```

## Variables

| Name | Description | Default |
|------|-------------|---------|
| `aws_region` | AWS region | `us-east-1` |
| `project_name` | Used for resource naming | `self-healing-ecs` |
| `environment` | Deployment environment | `prod` |
| `ecs_cluster_name` | Existing ECS cluster name | required |
| `ecs_service_name` | Existing ECS service name | required |
| `slack_webhook_url` | Slack Incoming Webhook URL (sensitive) | required |
| `desired_task_count` | Alarm threshold | `2` |
| `alarm_evaluation_periods` | Periods before alarm fires | `2` |
| `alarm_period_seconds` | Seconds per evaluation period | `60` |

## How It Works

1. CloudWatch monitors `RunningTaskCount` via Container Insights
2. If the metric drops below `desired_task_count` for `evaluation_periods` consecutive periods, the alarm fires
3. EventBridge captures the state change and invokes Lambda
4. Lambda:
   - Fetches the Slack webhook URL from SSM Parameter Store (SecureString)
   - Calls `ecs:UpdateService` with `forceNewDeployment=True` to restart tasks
   - Posts a formatted Slack message with service name, cluster, region, timestamp, and action taken
5. When the alarm returns to OK, Lambda sends a recovery notification (no restart)

## Security Notes

- Slack webhook URL stored as SSM `SecureString` (KMS encrypted)
- Lambda IAM role scoped to the specific ECS cluster/service ARN
- No hardcoded credentials anywhere
- CloudWatch log group with 14-day retention
