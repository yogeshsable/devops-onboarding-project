import json

def lambda_handler(event, context):
    for record in event["Records"]:
        print("Received message:", record["body"])

    return {
        "statusCode": 200,
        "body": "Messages processed successfully"
    }
