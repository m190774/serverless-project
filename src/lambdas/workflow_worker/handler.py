import json
import os
import boto3

dynamodb = boto3.resource("dynamodb")
sfn = boto3.client("stepfunctions")

TABLE_NAME = os.environ["DYNAMODB_TABLE_NAME"]
STATE_MACHINE_ARN = os.environ["STATE_MACHINE_ARN"]


def lambda_handler(event, context):
    table = dynamodb.Table(TABLE_NAME)

    for record in event.get("Records", []):
        msg = json.loads(record["body"])
        item_id = msg.get("id", "sample-item")

        table.update_item(
            Key={"pk": f"ITEM#{item_id}", "sk": "METADATA"},
            UpdateExpression="SET #st = :val",
            ExpressionAttributeNames={"#st": "status"},
            ExpressionAttributeValues={":val": "PROCESSING"},
        )

        sfn.start_execution(
            stateMachineArn=STATE_MACHINE_ARN,
            input=json.dumps({"id": item_id, "source": "sqs-worker"}),
        )

    return {"statusCode": 200, "processed": len(event.get("Records", []))}
