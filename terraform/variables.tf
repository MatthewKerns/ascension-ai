variable "aws_region" {
  description = "AWS region for deployment"
  type        = string
  default     = "us-east-1"
}

variable "aws_profile" {
  description = "AWS CLI profile to use for deployment"
  type        = string
  default     = "data-input-pipeline"
}

variable "app_name" {
  description = "Name of the Amplify app"
  type        = string
  default     = "ascension-ai"
}

variable "repository_url" {
  description = "GitHub repository URL"
  type        = string
  # Update with your actual repository URL
  default     = "https://github.com/YOUR_USERNAME/ascension-ai"
}

variable "github_token" {
  description = "GitHub personal access token for repository access"
  type        = string
  sensitive   = true
  # Set via environment variable: TF_VAR_github_token
}

variable "branch_name" {
  description = "Git branch to deploy"
  type        = string
  default     = "main"
}

variable "environment" {
  description = "Deployment environment (PRODUCTION, BETA, DEVELOPMENT)"
  type        = string
  default     = "PRODUCTION"
}

variable "custom_domain" {
  description = "Custom domain for the application (optional)"
  type        = string
  default     = "ascension-ai.net"
}

variable "app_root" {
  description = "Root directory of the app in the repository"
  type        = string
  default     = ""
}

variable "enable_pr_preview" {
  description = "Enable pull request previews"
  type        = bool
  default     = true
}

variable "enable_performance_mode" {
  description = "Enable Amplify performance mode for faster builds"
  type        = bool
  default     = true
}

variable "branch_environment_variables" {
  description = "Environment variables for the branch"
  type        = map(string)
  default = {
    NEXT_PUBLIC_API_URL = ""
    NODE_ENV           = "production"
  }
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default = {
    Project     = "Ascension AI"
    Environment = "Production"
    ManagedBy   = "Terraform"
    Owner       = "data-input-pipeline"
  }
}