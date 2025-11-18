# AWS Deployment Guide - Ascension AI

## 🚀 Quick Start with Your AWS Profile

This guide uses your **`data-input-pipeline`** AWS profile for deployment.

### Prerequisites

1. **AWS CLI configured with your profile:**
   ```bash
   aws configure --profile data-input-pipeline
   ```

2. **Verify your AWS credentials:**
   ```bash
   make check-aws
   # or
   aws sts get-caller-identity --profile data-input-pipeline
   ```

## 📋 Deployment Options

### Option 1: Deploy with Terraform (Recommended for IaC)

**Why Terraform?**
- Infrastructure as Code - version controlled, reviewable
- Consistent deployments across environments
- Easy to replicate and modify

**Quick Deploy:**
```bash
# 1. Configure Terraform variables
cp terraform/terraform.tfvars.example terraform/terraform.tfvars
# Edit terraform/terraform.tfvars with your settings

# 2. Set GitHub token (required for repo connection)
export TF_VAR_github_token="your-github-personal-access-token"

# 3. Deploy with single command
make deploy-terraform
```

**Step-by-step:**
```bash
make tf-init    # Initialize Terraform
make tf-plan    # Review deployment plan
make tf-apply   # Deploy to AWS
make tf-output  # View deployment URLs
```

### Option 2: Deploy with Amplify CLI

**Why Amplify CLI?**
- AWS-native tooling
- Integrated with Amplify Console
- Real-time deployment monitoring

**Quick Deploy:**
```bash
# Deploy with single command
make deploy-amplify

# Or run the script directly
chmod +x amplify-cli-config/amplify-init.sh
AWS_PROFILE=data-input-pipeline ./amplify-cli-config/amplify-init.sh
```

### Option 3: Interactive Deployment Menu

```bash
# Run interactive deployment script
make deploy
# or
./deploy.sh
```

This provides a menu with all deployment options.

## 🛠️ Using Makefile Commands

The Makefile provides convenient commands for deployment:

```bash
make help               # Show all available commands
make check-aws         # Verify AWS credentials
make build             # Build the Next.js app
make deploy-terraform  # Full Terraform deployment
make deploy-amplify    # Full Amplify CLI deployment
make clean             # Clean all build artifacts
make info              # Show deployment information
```

## 📁 Project Structure for Deployment

```
ascension-ai/
├── terraform/
│   ├── main.tf                 # Terraform infrastructure
│   ├── variables.tf            # Terraform variables
│   └── terraform.tfvars        # Your configuration (create from .example)
├── amplify-cli-config/
│   └── amplify-init.sh         # Amplify CLI deployment script
├── amplify.yml                 # Amplify build configuration
├── deploy.sh                   # Universal deployment script
├── Makefile                    # Convenience commands
└── [application code]
```

## 🔧 Configuration Files

### 1. Terraform Configuration (`terraform/terraform.tfvars`)

```hcl
aws_profile = "data-input-pipeline"
aws_region  = "us-east-1"
app_name    = "ascension-ai"
repository_url = "https://github.com/YOUR_USERNAME/ascension-ai"
custom_domain = "ascension-ai.net"
```

### 2. Environment Variables

```bash
# AWS Profile
export AWS_PROFILE=data-input-pipeline
export AWS_REGION=us-east-1

# GitHub Token (for Terraform)
export TF_VAR_github_token="ghp_xxxxxxxxxxxx"

# Amplify CLI
export ENV_NAME=production
```

## 🌐 Post-Deployment Setup

### 1. Custom Domain Configuration

After deployment, configure your custom domain:

**For Terraform deployment:**
- Domain is automatically configured if specified in `terraform.tfvars`
- Add DNS records shown in Terraform output to your domain registrar

**For Amplify CLI deployment:**
```bash
amplify console  # Opens Amplify Console
# Navigate to Domain Management → Add domain
```

### 2. Environment Variables

Add any required environment variables:

**Via Amplify Console:**
1. Go to App settings → Environment variables
2. Add variables like API keys

**Via Terraform:**
Add to `terraform/terraform.tfvars`:
```hcl
branch_environment_variables = {
  NEXT_PUBLIC_API_URL = "https://api.ascension-ai.net"
  NODE_ENV = "production"
}
```

## 📊 Monitoring & Logs

### View Deployment Status
```bash
# Terraform
make tf-output

# Amplify CLI
amplify status
amplify console  # Opens web console
```

### View Logs
```bash
# Open Amplify Console
make logs

# Or via AWS CLI
aws amplify list-apps --profile data-input-pipeline
aws amplify get-app --app-id <app-id> --profile data-input-pipeline
```

## 🔄 Continuous Deployment

### GitHub Integration

Once deployed, pushes to your GitHub repository will automatically trigger deployments:

```bash
git add .
git commit -m "Update website"
git push origin main
# Amplify automatically rebuilds and deploys
```

### Manual Redeploy
```bash
# Terraform
make tf-apply

# Amplify CLI
amplify publish
```

## 🧹 Cleanup

To remove all AWS resources:

```bash
# Terraform
make tf-destroy

# Amplify CLI
amplify delete
```

## 🆘 Troubleshooting

### AWS Profile Issues
```bash
# Check current profile
aws configure list --profile data-input-pipeline

# Set profile for session
export AWS_PROFILE=data-input-pipeline
```

### Build Failures
```bash
# Test build locally
make test-build

# Check Amplify logs
amplify console
```

### Permission Issues
```bash
# Ensure your AWS profile has necessary permissions:
# - AmplifyFullAccess
# - IAMFullAccess (for service roles)
# - Route53FullAccess (for custom domains)
```

## 📚 Additional Resources

- [AWS Amplify Documentation](https://docs.amplify.aws/)
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [Next.js Deployment](https://nextjs.org/docs/deployment)

## 🎉 Success Checklist

- [ ] AWS profile configured (`data-input-pipeline`)
- [ ] GitHub repository created
- [ ] Deployment method chosen (Terraform/Amplify CLI)
- [ ] Application deployed successfully
- [ ] Custom domain configured (optional)
- [ ] Environment variables set (if needed)
- [ ] CI/CD pipeline verified

---

**Need Help?**
- Check deployment logs in AWS Amplify Console
- Run `make help` for available commands
- Review error messages in deployment output