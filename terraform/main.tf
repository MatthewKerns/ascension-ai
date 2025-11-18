terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Optional: Configure S3 backend for state management
  # backend "s3" {
  #   bucket = "your-terraform-state-bucket"
  #   key    = "ascension-ai/terraform.tfstate"
  #   region = "us-east-1"
  #   profile = "data-input-pipeline"
  # }
}

# Configure AWS Provider with your profile
provider "aws" {
  region  = var.aws_region
  profile = var.aws_profile
}

# Create Amplify App
resource "aws_amplify_app" "ascension_ai" {
  name         = var.app_name
  repository   = var.repository_url

  # GitHub access token (store in environment variable for security)
  access_token = var.github_token

  # Build specification from amplify.yml
  build_spec = file("${path.module}/../amplify.yml")

  # Custom domain configuration
  enable_branch_auto_deletion = true
  enable_branch_auto_build    = true

  # Environment variables for the build
  environment_variables = {
    AMPLIFY_DIFF_DEPLOY       = "false"
    AMPLIFY_MONOREPO_APP_ROOT = var.app_root
    _LIVE_UPDATES              = "[{\"pkg\":\"next\",\"type\":\"framework\",\"version\":\"latest\"}]"
  }

  # Custom rules for routing
  custom_rule {
    source = "/<*>"
    status = "404"
    target = "/404.html"
  }

  custom_rule {
    source = "</^[^.]+$|\\.(?!(css|gif|ico|jpg|js|png|txt|svg|woff|woff2|ttf|map|json|webp)$)([^.]+$)/>"
    status = "200"
    target = "/index.html"
  }

  # IAM service role for Amplify
  iam_service_role_arn = aws_iam_role.amplify_role.arn

  tags = var.tags
}

# Create main branch
resource "aws_amplify_branch" "main" {
  app_id      = aws_amplify_app.ascension_ai.id
  branch_name = var.branch_name

  enable_pull_request_preview = var.enable_pr_preview
  enable_auto_build          = true
  enable_performance_mode    = var.enable_performance_mode

  framework = "Next.js - SSR"
  stage     = var.environment

  environment_variables = var.branch_environment_variables
}

# Custom domain association (optional)
resource "aws_amplify_domain_association" "domain" {
  count = var.custom_domain != "" ? 1 : 0

  app_id      = aws_amplify_app.ascension_ai.id
  domain_name = var.custom_domain

  # Map branch to domain
  sub_domain {
    branch_name = aws_amplify_branch.main.branch_name
    prefix      = ""
  }

  # WWW subdomain redirect
  sub_domain {
    branch_name = aws_amplify_branch.main.branch_name
    prefix      = "www"
  }

  wait_for_verification = true
}

# IAM Role for Amplify
resource "aws_iam_role" "amplify_role" {
  name = "${var.app_name}-amplify-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "amplify.amazonaws.com"
        }
      }
    ]
  })

  tags = var.tags
}

# Attach AdministratorAccess-Amplify policy to the role
resource "aws_iam_role_policy_attachment" "amplify_role_policy" {
  role       = aws_iam_role.amplify_role.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess-Amplify"
}

# Create webhook for automatic deployments
resource "aws_amplify_webhook" "main" {
  app_id      = aws_amplify_app.ascension_ai.id
  branch_name = aws_amplify_branch.main.branch_name
  description = "Webhook for automatic deployments"
}

# Outputs
output "amplify_app_id" {
  value       = aws_amplify_app.ascension_ai.id
  description = "Amplify App ID"
}

output "amplify_app_url" {
  value       = "https://main.${aws_amplify_app.ascension_ai.id}.amplifyapp.com"
  description = "Default Amplify App URL"
}

output "custom_domain_url" {
  value       = var.custom_domain != "" ? "https://${var.custom_domain}" : "Domain not configured"
  description = "Custom domain URL"
}

output "webhook_url" {
  value       = aws_amplify_webhook.main.url
  sensitive   = true
  description = "Webhook URL for GitHub"
}