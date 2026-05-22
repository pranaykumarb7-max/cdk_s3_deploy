# AWS CDK S3 Deployment Pipeline

A production-ready GitHub Actions pipeline to deploy an S3 bucket in your AWS account using AWS CDK and Python.

## 📋 Features

- ✅ **Automated Deployment** - Push to main to deploy automatically
- ✅ **Pull Request Preview** - See CDK diff before merging
- ✅ **Environment Support** - dev, staging, and prod environments
- ✅ **Security Best Practices** - S3 bucket with encryption, versioning, and public access blocked
- ✅ **OIDC Authentication** - Secure AWS credential handling
- ✅ **Lifecycle Management** - Automatic transition to Glacier after 90 days

## 🏗️ Architecture

```
GitHub Repository
    ↓
GitHub Actions Workflow
    ↓
CDK Synthesis
    ↓
CDK Bootstrap (if needed)
    ↓
AWS Deployment (S3 Bucket)
```

## 🚀 Quick Start

### Prerequisites

- AWS Account with appropriate permissions
- GitHub repository with Actions enabled
- Python 3.11 or higher (for local development)

### Setup Steps

#### 1. Create IAM Role for GitHub Actions

Run this command in your AWS account (via AWS CLI or CloudShell):

```bash
AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
GITHUB_REPO="pranaykumarb7-max/cdk_s3_deploy"

# Create the trust relationship JSON
cat > trust-policy.json << EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Federated": "arn:aws:iam::${AWS_ACCOUNT_ID}:oidc-provider/token.actions.githubusercontent.com"
      },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringLike": {
          "token.actions.githubusercontent.com:sub": "repo:${GITHUB_REPO}:*"
        }
      }
    }
  ]
}
EOF

# Create the IAM role
aws iam create-role \
  --role-name github-actions-cdk-role \
  --assume-role-policy-document file://trust-policy.json

# Attach AdministratorAccess (or use a more restrictive policy)
aws iam attach-role-policy \
  --role-name github-actions-cdk-role \
  --policy-arn arn:aws:iam::aws:policy/AdministratorAccess
```

#### 2. Add GitHub Secrets

Go to your repository settings → **Secrets and variables** → **Actions** and add:

| Secret Name | Value |
|-------------|-------|
| `AWS_ACCOUNT_ID` | Your 12-digit AWS Account ID |
| `AWS_ROLE_ARN` | `arn:aws:iam::ACCOUNT_ID:role/github-actions-cdk-role` |

#### 3. Trigger Deployment

- **Automatic**: Push to `main` branch
- **Manual**: Go to **Actions** tab → **Deploy S3 Bucket with CDK** → **Run workflow** → Select environment

## 📁 Project Structure

```
cdk_s3_deploy/
├── .github/
│   └── workflows/
│       └── deploy-s3-bucket.yml    # GitHub Actions workflow
├── cdk_s3_deploy/
│   ├── __init__.py                 # Python package init
│   └── cdk_s3_deploy_stack.py      # CDK stack definition
├── app.py                          # CDK app entry point
├── cdk.json                        # CDK configuration
├── requirements.txt                # Python dependencies
└── README.md                       # This file
```

## 🔧 Local Development

### Setup

```bash
# Create virtual environment
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt

# Install AWS CDK CLI
npm install -g aws-cdk
```

### Commands

```bash
# List stacks
cdk list

# Synthesize CloudFormation template
cdk synth

# Show what will be deployed
cdk diff

# Deploy stack
cdk deploy

# Deploy to specific environment
cdk deploy -c environment=staging

# Destroy stack
cdk destroy
```

## 📊 S3 Bucket Configuration

The CDK stack creates an S3 bucket with:

- **Versioning**: Enabled
- **Encryption**: SSE-S3 (Server-Side Encryption)
- **Public Access**: Completely blocked
- **SSL/TLS**: Required for all connections
- **Lifecycle**: Objects moved to Glacier after 90 days
- **Tags**: Environment, ManagedBy, Application
- **Retention**: Bucket retained on stack deletion

## 🔐 Security Features

- OIDC authentication (no long-lived credentials)
- Encrypted S3 bucket with SSE-S3
- Public access completely blocked
- Versioning enabled for recovery
- SSL/TLS enforcement
- IAM role with minimal required permissions

## 🛠️ Customization

### Change Environment

Edit the environment configuration in `app.py`:

```python
env_configs = {
    "dev": {
        "account": "123456789012",
        "region": "us-east-1",
    },
    # Add more environments as needed
}
```

### Modify S3 Bucket Settings

Edit `cdk_s3_deploy/cdk_s3_deploy_stack.py`:

```python
bucket = s3.Bucket(
    self,
    "S3Bucket",
    bucket_name="your-custom-name",
    versioned=True,  # Change to False to disable versioning
    encryption=s3.BucketEncryption.S3_MANAGED,  # Or use KMS
    # ... other properties
)
```

### Add More Resources

Add more AWS resources in the stack class:

```python
# Example: Add Lambda function
from aws_cdk import aws_lambda as lambda_

def __init__(self, ...):
    # ... existing code ...
    
    lambda_fn = lambda_.Function(
        self,
        "MyLambda",
        runtime=lambda_.Runtime.PYTHON_3_11,
        handler="index.handler",
        code=lambda_.Code.from_asset("lambda_code"),
    )
```

## 📝 Workflow Triggers

| Trigger | Action |
|---------|--------|
| Push to `main` | Synthesize, Diff (PR only), Deploy |
| Pull Request | Synthesize, Show CDK Diff |
| Manual (workflow_dispatch) | Deploy with selected environment |

## 🐛 Troubleshooting

### 1. "AssumeRole" Error

**Problem**: `Error: OIDC provider token.actions.githubusercontent.com not found`

**Solution**: The OIDC provider doesn't exist in your account yet. Run:

```bash
aws iam create-open-id-connect-provider \
  --url https://token.actions.githubusercontent.com \
  --client-id-list sts.amazonaws.com \
  --thumbprint-list 6938fd4d98bab03faadb97b34396831e3780aea1
```

### 2. "Permission Denied" Error

**Problem**: CDK deployment fails with permission errors

**Solution**: 
- Ensure `AWS_ROLE_ARN` secret is set correctly
- Verify the IAM role has `AdministratorAccess` or appropriate permissions
- Check that GitHub repository name matches the role's trust policy

### 3. Bucket Already Exists

**Problem**: Deployment fails because bucket name already exists

**Solution**: S3 bucket names must be globally unique. Modify the bucket name in `app.py`:

```python
bucket_name=f"cdk-s3-deploy-{environment}-{self.account}-{random_suffix}"
```

### 4. Stack Deletion Protection

**Problem**: Can't delete stack due to bucket retention policy

**Solution**: Either:
- Change `removal_policy=RemovalPolicy.DESTROY` in stack (deletes bucket on destroy)
- Manually delete bucket from AWS Console before stack deletion

## 📚 Documentation

- [AWS CDK Documentation](https://docs.aws.amazon.com/cdk/latest/guide/)
- [AWS S3 Bucket Properties](https://docs.aws.amazon.com/cdk/api/latest/python/aws_cdk.aws_s3/Bucket.html)
- [GitHub Actions Documentation](https://docs.github.com/en/actions)

## 🤝 Contributing

To improve this pipeline:

1. Create a feature branch
2. Make changes
3. Test locally with `cdk synth` and `cdk diff`
4. Create a pull request
5. Review CDK diff in PR comment
6. Merge to main to deploy

## 📄 License

MIT License - Feel free to use and modify

## 🎯 Next Steps

- [ ] Set up IAM role and GitHub secrets
- [ ] Customize bucket name and configuration
- [ ] Test deployment in dev environment
- [ ] Add monitoring and alarms
- [ ] Implement backup strategy
- [ ] Add additional resources (Lambda, DynamoDB, etc.)

---

**Last Updated**: May 22, 2026
