# Makefile for Ascension AI Deployment
# Usage: make [target]

# Variables
AWS_PROFILE ?= data-input-pipeline
AWS_REGION ?= us-east-1
APP_NAME = ascension-ai
ENV ?= production

# Colors for output
RED := \033[0;31m
GREEN := \033[0;32m
YELLOW := \033[1;33m
BLUE := \033[0;34m
NC := \033[0m # No Color

.PHONY: help
help: ## Show this help message
	@echo "$(BLUE)Ascension AI - Deployment Commands$(NC)"
	@echo ""
	@echo "Available targets:"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "  $(GREEN)%-20s$(NC) %s\n", $$1, $$2}'
	@echo ""
	@echo "AWS Profile: $(AWS_PROFILE)"
	@echo "AWS Region: $(AWS_REGION)"

.PHONY: check-aws
check-aws: ## Check AWS credentials and configuration
	@echo "$(BLUE)Checking AWS configuration...$(NC)"
	@aws sts get-caller-identity --profile $(AWS_PROFILE) --output table || (echo "$(RED)AWS profile not configured$(NC)" && exit 1)
	@echo "$(GREEN)✓ AWS credentials valid$(NC)"

.PHONY: install
install: ## Install dependencies
	@echo "$(BLUE)Installing dependencies...$(NC)"
	npm ci
	@echo "$(GREEN)✓ Dependencies installed$(NC)"

.PHONY: build
build: ## Build the Next.js application
	@echo "$(BLUE)Building application...$(NC)"
	npm run build
	@echo "$(GREEN)✓ Build complete$(NC)"

.PHONY: dev
dev: ## Start development server
	npm run dev

.PHONY: test-build
test-build: install build ## Test the build process
	@echo "$(GREEN)✓ Build test successful$(NC)"

# Terraform targets
.PHONY: tf-init
tf-init: check-aws ## Initialize Terraform
	@echo "$(BLUE)Initializing Terraform...$(NC)"
	cd terraform && terraform init
	@echo "$(GREEN)✓ Terraform initialized$(NC)"

.PHONY: tf-plan
tf-plan: tf-init ## Plan Terraform deployment
	@echo "$(BLUE)Planning Terraform deployment...$(NC)"
	cd terraform && terraform plan -var="aws_profile=$(AWS_PROFILE)" -var="aws_region=$(AWS_REGION)" -out=tfplan
	@echo "$(GREEN)✓ Plan created$(NC)"

.PHONY: tf-apply
tf-apply: tf-plan ## Apply Terraform deployment
	@echo "$(YELLOW)⚠ This will create AWS resources$(NC)"
	@read -p "Continue? (yes/no): " confirm; \
	if [ "$$confirm" = "yes" ]; then \
		cd terraform && terraform apply tfplan; \
		echo "$(GREEN)✓ Terraform deployment complete$(NC)"; \
	else \
		echo "$(YELLOW)Deployment cancelled$(NC)"; \
	fi

.PHONY: tf-destroy
tf-destroy: check-aws ## Destroy Terraform resources
	@echo "$(RED)⚠ WARNING: This will destroy all AWS resources$(NC)"
	@read -p "Are you sure? Type 'destroy' to confirm: " confirm; \
	if [ "$$confirm" = "destroy" ]; then \
		cd terraform && terraform destroy -var="aws_profile=$(AWS_PROFILE)" -var="aws_region=$(AWS_REGION)" -auto-approve; \
		echo "$(GREEN)✓ Resources destroyed$(NC)"; \
	else \
		echo "$(YELLOW)Destruction cancelled$(NC)"; \
	fi

.PHONY: tf-output
tf-output: ## Show Terraform outputs
	@cd terraform && terraform output

# Amplify CLI targets
.PHONY: amplify-init
amplify-init: check-aws ## Initialize Amplify project
	@echo "$(BLUE)Initializing Amplify...$(NC)"
	chmod +x amplify-cli-config/amplify-init.sh
	AWS_PROFILE=$(AWS_PROFILE) AWS_REGION=$(AWS_REGION) ./amplify-cli-config/amplify-init.sh
	@echo "$(GREEN)✓ Amplify initialized$(NC)"

.PHONY: amplify-publish
amplify-publish: check-aws build ## Build and publish to Amplify
	@echo "$(BLUE)Publishing to Amplify...$(NC)"
	amplify publish --yes
	@echo "$(GREEN)✓ Published to Amplify$(NC)"

.PHONY: amplify-status
amplify-status: ## Check Amplify status
	amplify status

# Git targets
.PHONY: git-setup
git-setup: ## Setup Git repository
	@echo "$(BLUE)Setting up Git...$(NC)"
	@if [ ! -d .git ]; then git init; fi
	@git add -A
	@git commit -m "Deployment configuration update" || echo "Nothing to commit"
	@echo "$(GREEN)✓ Git repository ready$(NC)"

.PHONY: git-push
git-push: ## Push to GitHub
	@echo "$(BLUE)Pushing to GitHub...$(NC)"
	git push -u origin main
	@echo "$(GREEN)✓ Pushed to GitHub$(NC)"

# Combined deployment targets
.PHONY: deploy-terraform
deploy-terraform: check-aws test-build tf-apply ## Full deployment with Terraform
	@echo "$(GREEN)✓ Deployment complete with Terraform$(NC)"

.PHONY: deploy-amplify
deploy-amplify: check-aws test-build amplify-init amplify-publish ## Full deployment with Amplify CLI
	@echo "$(GREEN)✓ Deployment complete with Amplify CLI$(NC)"

.PHONY: deploy
deploy: ## Interactive deployment (choose method)
	@chmod +x deploy.sh
	@./deploy.sh

# Utility targets
.PHONY: clean
clean: ## Clean build artifacts
	@echo "$(BLUE)Cleaning build artifacts...$(NC)"
	rm -rf .next node_modules .amplify terraform/.terraform terraform/tfplan terraform/*.tfstate*
	@echo "$(GREEN)✓ Clean complete$(NC)"

.PHONY: logs
logs: ## Show Amplify logs
	amplify console

.PHONY: validate
validate: ## Validate all configurations
	@echo "$(BLUE)Validating configurations...$(NC)"
	@npm run lint || true
	@cd terraform && terraform validate || true
	@echo "$(GREEN)✓ Validation complete$(NC)"

.PHONY: setup-profile
setup-profile: ## Setup AWS profile for data-input-pipeline
	@echo "$(BLUE)Setting up AWS profile: $(AWS_PROFILE)$(NC)"
	@echo ""
	@echo "Run the following command to configure your profile:"
	@echo "  aws configure --profile $(AWS_PROFILE)"
	@echo ""
	@echo "Or export your credentials:"
	@echo "  export AWS_ACCESS_KEY_ID=your_access_key"
	@echo "  export AWS_SECRET_ACCESS_KEY=your_secret_key"
	@echo "  export AWS_DEFAULT_REGION=$(AWS_REGION)"
	@echo "  export AWS_PROFILE=$(AWS_PROFILE)"

.PHONY: info
info: ## Show deployment information
	@echo "$(BLUE)================================================$(NC)"
	@echo "$(BLUE)   Ascension AI - Deployment Information$(NC)"
	@echo "$(BLUE)================================================$(NC)"
	@echo ""
	@echo "Project: $(APP_NAME)"
	@echo "Environment: $(ENV)"
	@echo "AWS Profile: $(AWS_PROFILE)"
	@echo "AWS Region: $(AWS_REGION)"
	@echo ""
	@echo "Deployment Methods Available:"
	@echo "  1. Terraform (Infrastructure as Code)"
	@echo "  2. Amplify CLI"
	@echo ""
	@echo "Quick Commands:"
	@echo "  make deploy-terraform  - Deploy with Terraform"
	@echo "  make deploy-amplify   - Deploy with Amplify CLI"
	@echo "  make deploy          - Interactive deployment"
	@echo ""
	@echo "$(BLUE)================================================$(NC)"