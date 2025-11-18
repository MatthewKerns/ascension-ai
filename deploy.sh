#!/bin/bash

# Universal Deployment Script for Ascension AI
# Supports both Terraform and Amplify CLI deployment methods

set -e

# Configuration
AWS_PROFILE="${AWS_PROFILE:-data-input-pipeline}"
AWS_REGION="${AWS_REGION:-us-east-1}"
APP_NAME="ascension-ai"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Functions
print_header() {
    echo ""
    echo -e "${BLUE}================================================${NC}"
    echo -e "${BLUE}   Ascension AI - AWS Deployment${NC}"
    echo -e "${BLUE}   Profile: $AWS_PROFILE${NC}"
    echo -e "${BLUE}   Region: $AWS_REGION${NC}"
    echo -e "${BLUE}================================================${NC}"
    echo ""
}

print_success() {
    echo -e "${GREEN}✓${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
    exit 1
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

print_info() {
    echo -e "${BLUE}ℹ${NC} $1"
}

# Check AWS Profile
check_aws_profile() {
    print_info "Checking AWS profile configuration..."

    if ! aws configure list --profile "$AWS_PROFILE" &> /dev/null; then
        print_error "AWS profile '$AWS_PROFILE' not found."
        echo ""
        echo "To configure your AWS profile, run:"
        echo "  aws configure --profile $AWS_PROFILE"
        echo ""
        echo "Or set your credentials:"
        echo "  export AWS_ACCESS_KEY_ID=your_access_key"
        echo "  export AWS_SECRET_ACCESS_KEY=your_secret_key"
        echo "  export AWS_DEFAULT_REGION=$AWS_REGION"
        exit 1
    fi

    print_success "AWS profile '$AWS_PROFILE' configured"

    # Display current identity
    echo "Current AWS identity:"
    aws sts get-caller-identity --profile "$AWS_PROFILE" --output table
}

# Terraform Deployment
deploy_with_terraform() {
    print_info "Starting Terraform deployment..."

    cd terraform

    # Check if Terraform is installed
    if ! command -v terraform &> /dev/null; then
        print_error "Terraform is not installed."
        echo "Install with: brew install terraform"
        exit 1
    fi

    # Initialize Terraform
    print_info "Initializing Terraform..."
    terraform init

    # Create terraform.tfvars if it doesn't exist
    if [ ! -f "terraform.tfvars" ]; then
        print_warning "Creating terraform.tfvars from template..."
        cp terraform.tfvars.example terraform.tfvars
        print_warning "Please edit terraform/terraform.tfvars with your configuration"
        echo "Especially update:"
        echo "  - repository_url"
        echo "  - github_token (or set TF_VAR_github_token environment variable)"
        exit 1
    fi

    # Plan deployment
    print_info "Planning Terraform deployment..."
    terraform plan -out=tfplan

    # Ask for confirmation
    echo ""
    read -p "Do you want to apply this plan? (yes/no): " confirm
    if [ "$confirm" != "yes" ]; then
        print_warning "Deployment cancelled"
        exit 0
    fi

    # Apply Terraform
    print_info "Applying Terraform configuration..."
    terraform apply tfplan

    # Show outputs
    echo ""
    print_success "Terraform deployment complete!"
    echo ""
    echo "Deployment details:"
    terraform output

    cd ..
}

# Amplify CLI Deployment
deploy_with_amplify_cli() {
    print_info "Starting Amplify CLI deployment..."

    # Make script executable and run
    chmod +x amplify-cli-config/amplify-init.sh

    # Set environment variables
    export AWS_PROFILE="$AWS_PROFILE"
    export AWS_REGION="$AWS_REGION"

    # Run Amplify CLI deployment
    ./amplify-cli-config/amplify-init.sh
}

# Manual deployment instructions
show_manual_instructions() {
    print_info "Manual deployment instructions:"
    echo ""
    echo "Option 1: Deploy via AWS Console"
    echo "  1. Go to https://console.aws.amazon.com/amplify"
    echo "  2. Click 'New app' > 'Host web app'"
    echo "  3. Connect your GitHub repository"
    echo "  4. Use the amplify.yml file for build configuration"
    echo ""
    echo "Option 2: Deploy via AWS CLI"
    echo "  aws amplify create-app --name $APP_NAME --profile $AWS_PROFILE"
    echo "  aws amplify create-branch --app-id <app-id> --branch-name main --profile $AWS_PROFILE"
    echo ""
}

# Create GitHub repository
setup_github() {
    print_info "Setting up GitHub repository..."

    # Check if gh CLI is installed
    if command -v gh &> /dev/null; then
        echo "Do you want to create a GitHub repository? (yes/no)"
        read -r create_repo

        if [ "$create_repo" == "yes" ]; then
            gh repo create "$APP_NAME" --public --source=. --remote=origin --push
            print_success "GitHub repository created and code pushed"
        fi
    else
        print_warning "GitHub CLI not installed. Please create repository manually."
        echo "Install with: brew install gh"
        echo ""
        echo "Manual steps:"
        echo "  1. Create repository on GitHub"
        echo "  2. git remote add origin https://github.com/YOUR_USERNAME/$APP_NAME.git"
        echo "  3. git push -u origin main"
    fi
}

# Main menu
show_menu() {
    print_header

    echo "Select deployment method:"
    echo ""
    echo "  1) Deploy with Terraform (Infrastructure as Code)"
    echo "  2) Deploy with Amplify CLI"
    echo "  3) Setup GitHub repository"
    echo "  4) Check AWS configuration"
    echo "  5) Show manual deployment instructions"
    echo "  6) Exit"
    echo ""
    read -p "Enter choice [1-6]: " choice

    case $choice in
        1)
            check_aws_profile
            deploy_with_terraform
            ;;
        2)
            check_aws_profile
            deploy_with_amplify_cli
            ;;
        3)
            setup_github
            ;;
        4)
            check_aws_profile
            ;;
        5)
            show_manual_instructions
            ;;
        6)
            print_info "Exiting..."
            exit 0
            ;;
        *)
            print_error "Invalid choice"
            ;;
    esac
}

# Main execution
main() {
    # Check if running from correct directory
    if [ ! -f "package.json" ]; then
        print_error "Please run this script from the project root directory"
    fi

    # Show menu in a loop
    while true; do
        show_menu
        echo ""
        read -p "Press Enter to continue..."
    done
}

# Run main function
main