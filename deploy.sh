#!/bin/bash

# CDK S3 Deployment Script
# This script automates the deployment of S3 bucket using AWS CDK

set -e

echo "=========================================="
echo "CDK S3 Bucket Deployment Script"
echo "=========================================="
echo ""

# Check if AWS CLI is installed
if ! command -v aws &> /dev/null; then
    echo "❌ AWS CLI is not installed. Please install it first."
    exit 1
fi

# Check if CDK is installed
if ! command -v cdk &> /dev/null; then
    echo "❌ AWS CDK is not installed. Please install it first."
    exit 1
fi

# Step 1: Activate virtual environment
echo "Step 1: Activating Python virtual environment..."
if [ -d ".venv" ]; then
    source .venv/bin/activate
    echo "✅ Virtual environment activated"
else
    echo "Creating virtual environment..."
    python3 -m venv .venv
    source .venv/bin/activate
    echo "✅ Virtual environment created and activated"
fi

# Step 2: Install dependencies
echo ""
echo "Step 2: Installing Python dependencies..."
pip install -q --upgrade pip
pip install -q -r requirements.txt
echo "✅ Dependencies installed"

# Step 3: Verify AWS credentials
echo ""
echo "Step 3: Verifying AWS credentials..."
if aws sts get-caller-identity &> /dev/null; then
    ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
    REGION=$(aws configure get region)
    echo "✅ AWS credentials verified"
    echo "   Account ID: $ACCOUNT_ID"
    echo "   Region: $REGION"
else
    echo "❌ AWS credentials not configured. Please run 'aws configure'"
    exit 1
fi

# Step 4: CDK Bootstrap
echo ""
echo "Step 4: Running CDK Bootstrap (one-time setup)..."
if ! cdk bootstrap &> /dev/null; then
    echo "⚠️  CDK bootstrap skipped (may already be bootstrapped)"
else
    echo "✅ CDK Bootstrap completed"
fi

# Step 5: CDK List
echo ""
echo "Step 5: Listing available stacks..."
cdk ls
echo "✅ Stacks listed"

# Step 6: CDK Synthesis
echo ""
echo "Step 6: Synthesizing CloudFormation template..."
cdk synth > /dev/null 2>&1
echo "✅ CloudFormation template generated"

# Step 7: CDK Diff
echo ""
echo "Step 7: Showing differences (cdk diff)..."
cdk diff || true

# Step 8: Ask for confirmation
echo ""
echo "=========================================="
echo "Ready to deploy S3 bucket?"
echo "=========================================="
read -p "Do you want to proceed with deployment? (yes/no): " confirm

if [ "$confirm" != "yes" ]; then
    echo "❌ Deployment cancelled"
    exit 0
fi

# Step 9: CDK Deploy
echo ""
echo "Step 9: Deploying S3 bucket stack..."
cdk deploy --require-approval never

# Step 10: Success message
echo ""
echo "=========================================="
echo "✅ S3 Bucket Deployment Completed!"
echo "=========================================="
echo ""
echo "Next steps:"
echo "1. Verify the bucket in AWS Console"
echo "2. Use: aws s3 ls"
echo "3. To delete the stack: cdk destroy"
echo ""
