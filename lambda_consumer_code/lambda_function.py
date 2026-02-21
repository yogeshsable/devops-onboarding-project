import json
import boto3
import os
import uuid
from datetime import datetime

s3 = boto3.client("s3")
BUCKET_NAME = os.environ["BUCKET_NAME"]

def lambda_handler(event, context):
    for record in event["Records"]:
        body = json.loads(record["body"])

        timestamp = datetime.utcnow().strftime("%Y%m%d-%H%M%S")
        unique_id = str(uuid.uuid4())
        file_name = f"{timestamp}-{unique_id}.json"

        s3.put_object(
            Bucket=BUCKET_NAME,
            Key=file_name,
            Body=json.dumps(body),
            ContentType="application/json"
        )

        print(f"Uploaded {file_name}")
