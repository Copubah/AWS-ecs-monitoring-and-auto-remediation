"""
ECS Self-Healing Lambda
- Triggered by EventBridge on CloudWatch alarm state changes
- Sends Slack alert with context
- Forces a new ECS deployment to restart unhealthy tasks
"""

import json
import os
import urllib.request
import urllib.error
import boto3
import logging
from datetime import datetime, timezone

logger = logging.getLogger()
logger.setLevel(logging.INFO)

ssm = boto3.client("ssm")
ecs = boto3.client("ecs")


def get_slack_webhook_url() -> str:
    """Fetch Slack webhook URL from SSM Parameter Store."""
    param_name = os.environ["SLACK_WEBHOOK_SSM_NAME"]
    response = ssm.get_parameter(Name=param_name, WithDecryption=True)
    return response["Parameter"]["Value"]


def send_slack_message(webhook_url: str, payload: dict) -> None:
    """POST a message to Slack via Incoming Webhook."""
    data = json.dumps(payload).encode("utf-8")
    req = urllib.request.Request(
        webhook_url,
        data=data,
        headers={"Content-Type": "application/json"},
        method="POST",
    )
    try:
        with urllib.request.urlopen(req, timeout=5) as resp:
            logger.info("Slack response: %s", resp.status)
    except urllib.error.HTTPError as e:
        logger.error("Slack HTTP error: %s %s", e.code, e.reason)
    except urllib.error.URLError as e:
        logger.error("Slack URL error: %s", e.reason)


def restart_ecs_service(cluster: str, service: str) -> dict:
    """Force a new ECS deployment to restart tasks."""
    response = ecs.update_service(
        cluster=cluster,
        service=service,
        forceNewDeployment=True,
    )
    return response["service"]


def build_alarm_payload(
    cluster: str,
    service: str,
    region: str,
    timestamp: str,
    new_state: str,
    action_taken: str,
) -> dict:
    """
    Build a Slack Block Kit message payload.

    ALARM state  → red  | title: ':rotating_light: ECS Service Down'
    OK state     → green | title: ':white_check_mark: ECS Service Recovered'
    """
    is_alarm = new_state == "ALARM"

    title = (
        ":rotating_light: ECS Service Down"
        if is_alarm
        else ":white_check_mark: ECS Service Recovered"
    )
    color = "#FF0000" if is_alarm else "#36A64F"

    return {
        "attachments": [
            {
                "color": color,
                "blocks": [
                    {
                        "type": "header",
                        "text": {"type": "plain_text", "text": title, "emoji": True},
                    },
                    {
                        "type": "section",
                        "fields": [
                            {"type": "mrkdwn", "text": f"*Cluster:*\n{cluster}"},
                            {"type": "mrkdwn", "text": f"*Service:*\n{service}"},
                            {"type": "mrkdwn", "text": f"*Region:*\n{region}"},
                            {"type": "mrkdwn", "text": f"*Timestamp:*\n{timestamp}"},
                        ],
                    },
                    {
                        "type": "section",
                        "text": {
                            "type": "mrkdwn",
                            "text": f"*Action:* {action_taken}",
                        },
                    },
                ],
            }
        ]
    }


def lambda_handler(event, context):
    logger.info("Received event: %s", json.dumps(event))

    cluster = os.environ["ECS_CLUSTER_NAME"]
    service = os.environ["ECS_SERVICE_NAME"]
    region = os.environ["AWS_REGION"]
    timestamp = datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M:%S UTC")

    # Parse EventBridge event
    detail = event.get("detail", {})
    new_state = detail.get("state", {}).get("value", "UNKNOWN")

    action_taken = "Monitoring only — no action taken."

    if new_state == "ALARM":
        logger.info("ALARM state detected. Triggering ECS force deployment.")
        try:
            restart_ecs_service(cluster, service)
            action_taken = "Auto-restart triggered"
            logger.info("ECS restart initiated: %s / %s", cluster, service)
        except Exception as e:
            action_taken = f"Auto-restart failed: {str(e)}"
            logger.error("ECS restart error: %s", str(e))

    elif new_state == "OK":
        action_taken = "Service recovered — no restart needed."
        logger.info("Alarm returned to OK: %s / %s", cluster, service)

    # Send Slack notification
    try:
        webhook_url = get_slack_webhook_url()
        payload = build_alarm_payload(
            cluster=cluster,
            service=service,
            region=region,
            timestamp=timestamp,
            new_state=new_state,
            action_taken=action_taken,
        )
        send_slack_message(webhook_url, payload)
    except Exception as e:
        logger.error("Failed to send Slack notification: %s", str(e))

    return {"statusCode": 200, "body": "Done"}
