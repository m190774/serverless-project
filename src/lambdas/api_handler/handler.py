import json
import os
import boto3

dynamodb = boto3.resource("dynamodb")
sqs = boto3.client("sqs")

TABLE_NAME = os.environ["DYNAMODB_TABLE_NAME"]
QUEUE_URL = os.environ["WORKFLOW_QUEUE_URL"]


def lambda_handler(event, context):
    table = dynamodb.Table(TABLE_NAME)
    body = {}
    if event.get("body"):
        body = json.loads(event["body"]) if isinstance(event["body"], str) else event["body"]

    item_id = body.get("id", "sample-item")
    item = {
        "pk": f"ITEM#{item_id}",
        "sk": "METADATA",
        "status": "QUEUED",
        "payload": body,
    }
    table.put_item(Item=item)

    sqs.send_message(
        QueueUrl=QUEUE_URL,
        MessageBody=json.dumps({"id": item_id, "action": "process"}),
    )

    return {
        "statusCode": 200,
        "headers": {"Content-Type": "application/json"},
        "body": json.dumps({"message": "Queued", "id": item_id}),
    }
