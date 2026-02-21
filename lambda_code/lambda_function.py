import json
import boto3
import csv
import io
import os
import urllib.request
import base64

# AWS clients create karte
secrets_client = boto3.client("secretsmanager")   # Secrets Manager access
sns_client = boto3.client("sns")                  # SNS publish sathi

# Environment variables ghete
SECRET_NAME = os.environ["SECRET_NAME"]          # Secret cha nav
CSV_URL = os.environ["CSV_URL"]                  # CSV download URL
SNS_TOPIC_ARN = os.environ["SNS_TOPIC_ARN"]      # SNS topic ARN


# 🔐 Step 1: Secrets Manager madhun username/password ghete
def get_credentials():
    response = secrets_client.get_secret_value(SecretId=SECRET_NAME)
    secret = json.loads(response["SecretString"])
    return secret["username"], secret["password"]


# 🌐 Step 2: CSV file download karte (Basic Auth use karun)
def download_csv(username, password):
    credentials = f"{username}:{password}"
    encoded_credentials = base64.b64encode(credentials.encode()).decode()

    request = urllib.request.Request(CSV_URL)
    request.add_header("Authorization", f"Basic {encoded_credentials}")

    with urllib.request.urlopen(request) as response:
        return response.read().decode("utf-8")


# 🚀 Main Lambda Handler
def lambda_handler(event, context):

    # 1️⃣ Credentials ghete
    username, password = get_credentials()

    # 2️⃣ CSV download karte
    csv_data = download_csv(username, password)

    # ================================
    # 📌 3️⃣ CSV PARSING BLOCK (HA IMPORTANT PART)
    # ================================
    
    # CSV string la file-sarkha object banavte
    csv_reader = csv.DictReader(io.StringIO(csv_data))

    # CSV madhil pratek row la dictionary madhe convert karte
    # Example row:
    # {"name": "Yogesh", "age": "25"}
    for row in csv_reader:
        
        # 4️⃣ Pratek row SNS topic var publish karte
        sns_client.publish(
            TopicArn=SNS_TOPIC_ARN,
            Message=json.dumps(row)
        )

    # 5️⃣ Success response return karte
    return {
        "statusCode": 200,
        "body": "CSV processed successfully"
    }
