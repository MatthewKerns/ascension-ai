#!/bin/bash

# Amplify CLI Deployment Script for Ascension AI
# This script uses your AWS profile for authentication

set -e  # Exit on error

echo "🚀 Starting Amplify CLI deployment for Ascension AI"

# Configuration
AWS_PROFILE="${AWS_PROFILE:-data-input-pipeline}"
AWS_REGION="${AWS_REGION:-us-east-1}"
APP_NAME="ascension-ai"
ENV_NAME="${ENV_NAME:-production}"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}✓${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

# Check prerequisites
check_prerequisites() {
    echo "Checking prerequisites..."

    # Check if AWS CLI is installed
    if ! command -v aws &> /dev/null; then
        print_error "AWS CLI is not installed. Please install it first."
        echo "Visit: https://aws.amazon.com/cli/"
        exit 1
    fi

    # Check if Amplify CLI is installed
    if ! command -v amplify &> /dev/null; then
        print_warning "Amplify CLI is not installed. Installing now..."
        npm install -g @aws-amplify/cli
    fi

    # Check AWS profile
    if ! aws configure list --profile "$AWS_PROFILE" &> /dev/null; then
        print_error "AWS profile '$AWS_PROFILE' not found."
        echo "Please configure it with: aws configure --profile $AWS_PROFILE"
        exit 1
    fi

    print_status "All prerequisites met"
}

# Initialize Amplify project
init_amplify() {
    echo "Initializing Amplify project..."

    # Create amplify configuration
    cat > amplify-config.json << EOF
{
    "projectName": "$APP_NAME",
    "envName": "$ENV_NAME",
    "defaultEditor": "code",
    "appType": "javascript",
    "javascript": {
        "framework": "react",
        "config": {
            "SourceDir": ".",
            "DistributionDir": ".next",
            "BuildCommand": "npm run build",
            "StartCommand": "npm run start"
        }
    },
    "providers": {
        "awscloudformation": {
            "AuthRoleName": "amplify-${APP_NAME}-${ENV_NAME}-authRole",
            "UnauthRoleArn": "amplify-${APP_NAME}-${ENV_NAME}-unauthRole",
            "StackName": "amplify-${APP_NAME}-${ENV_NAME}",
            "StackId": "",
            "AmplifyAppId": ""
        }
    }
}
EOF

    # Initialize Amplify with headless mode
    amplify init \
        --amplify "{\"projectName\":\"$APP_NAME\",\"envName\":\"$ENV_NAME\",\"defaultEditor\":\"code\"}" \
        --frontend "{\"frontend\":\"javascript\",\"framework\":\"react\",\"config\":{\"SourceDir\":\".\",\"DistributionDir\":\".next\",\"BuildCommand\":\"npm run build\",\"StartCommand\":\"npm run start\"}}" \
        --providers "{\"awscloudformation\":{\"configLevel\":\"project\",\"useProfile\":true,\"profileName\":\"$AWS_PROFILE\",\"region\":\"$AWS_REGION\"}}" \
        --yes

    print_status "Amplify project initialized"
}

# Add hosting to Amplify
add_hosting() {
    echo "Adding hosting configuration..."

    # Add hosting with Amplify Console
    amplify add hosting << EOF
1
3
EOF

    print_status "Hosting configuration added"
}

# Configure build settings
configure_build() {
    echo "Configuring build settings..."

    # Ensure amplify.yml exists
    if [ ! -f "amplify.yml" ]; then
        cat > amplify.yml << 'EOF'
version: 1
frontend:
  phases:
    preBuild:
      commands:
        - npm ci
    build:
      commands:
        - npm run build
  artifacts:
    baseDirectory: .next
    files:
      - '**/*'
  cache:
    paths:
      - node_modules/**/*
      - .next/cache/**/*
EOF
    fi

    print_status "Build settings configured"
}

# Publish the app
publish_app() {
    echo "Publishing app to Amplify Console..."

    # Build and publish
    amplify publish --yes

    print_status "App published successfully!"
}

# Main execution
main() {
    echo "================================================"
    echo "   Amplify CLI Deployment Script"
    echo "   AWS Profile: $AWS_PROFILE"
    echo "   Region: $AWS_REGION"
    echo "   App Name: $APP_NAME"
    echo "================================================"
    echo ""

    check_prerequisites

    # Check if amplify is already initialized
    if [ -d "amplify" ]; then
        print_warning "Amplify already initialized. Skipping init..."
    else
        init_amplify
    fi

    add_hosting
    configure_build
    publish_app

    echo ""
    echo "================================================"
    print_status "Deployment complete!"
    echo "Your app should be available at the Amplify Console URL"
    echo ""
    echo "Next steps:"
    echo "1. Visit AWS Amplify Console to see your app"
    echo "2. Configure custom domain if needed"
    echo "3. Set up CI/CD pipeline for automatic deployments"
    echo "================================================"
}

# Run main function
main