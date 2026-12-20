import boto3
from botocore.config import Config

BUCKET = "storage-design-assets-20261216233435294500000001"
KEY = "uploads/presigned-test.txt"
REGION = "ap-southeast-2"

s3 = boto3.client(
    "s3",
    region_name=REGION,
    config=Config(signature_version="s3v4")
)

url = s3.generate_presigned_url(
    ClientMethod="put_object",
    Params={
        "Bucket": BUCKET,
        "Key": KEY,
        "ContentType": "text/plain"
    },
    ExpiresIn=300
)

print("Fresh Signature V4 URL generated.")
print("Valid for 5 minutes. Keep it private.")
print(url)
