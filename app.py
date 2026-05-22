#!/usr/bin/env python3
import os
import aws_cdk as cdk
from cdk_s3_deploy.cdk_s3_deploy_stack import CdkS3DeployStack

app = cdk.App()

# Get AWS account and region from environment or use defaults
account = os.getenv('CDK_DEFAULT_ACCOUNT')
region = os.getenv('CDK_DEFAULT_REGION', 'us-east-1')

CdkS3DeployStack(
    app,
    "CdkS3DeployStack",
    env=cdk.Environment(account=account, region=region),
    description="S3 Bucket Deployment Stack"
)

app.synth()
