from aws_cdk import (
    Stack,
    aws_s3 as s3,
    RemovalPolicy,
    Tags,
)
from constructs import Construct

class CdkS3DeployStack(Stack):

    def __init__(self, scope: Construct, construct_id: str, **kwargs) -> None:
        super().__init__(scope, construct_id, **kwargs)

        # Create S3 bucket with configuration
        bucket = s3.Bucket(
            self,
            "S3Bucket",
            bucket_name="my-cdk-s3-bucket-" + self.account[-4:].lower(),
            versioned=True,
            block_public_access=s3.BlockPublicAccess(
                block_public_acls=True,
                block_public_policy=True,
                ignore_public_acls=True,
                restrict_public_buckets=True,
            ),
            encryption=s3.BucketEncryption.S3_MANAGED,
            enforce_ssl=True,
            removal_policy=RemovalPolicy.DESTROY,
            auto_delete_objects=True,
        )

        # Add tags to bucket
        Tags.of(bucket).add("Environment", "Production")
        Tags.of(bucket).add("ManagedBy", "CDK")
        Tags.of(bucket).add("Purpose", "Data Storage")
