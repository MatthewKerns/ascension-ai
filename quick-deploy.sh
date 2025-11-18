#!/bin/bash

# Quick Deployment Script for Ascension AI
# This script will help you deploy despite disk space limitations

echo "🚀 Quick Deployment for Ascension AI"
echo "===================================="
echo ""

# Use the correct AWS profile
export AWS_PROFILE=data-pipeline-project
export AWS_REGION=us-east-1

echo "✅ AWS Profile: data-pipeline-project"
echo "✅ AWS Account: 880385175553"
echo "✅ User: MatthewKerns"
echo ""

echo "📦 Creating deployment package..."
echo ""

# Option 1: Deploy via GitHub (Recommended)
echo "Option 1: Deploy via GitHub (Recommended)"
echo "-----------------------------------------"
echo "1. First, create a GitHub repository:"
echo "   Go to: https://github.com/new"
echo "   Name: ascension-ai"
echo ""
echo "2. Push your code:"
echo "   git remote add origin https://github.com/YOUR_USERNAME/ascension-ai.git"
echo "   git branch -M main"
echo "   git push -u origin main"
echo ""
echo "3. Connect to Amplify:"
echo "   Go to: https://console.aws.amazon.com/amplify/home?region=us-east-1"
echo "   Click: 'New app' > 'Host web app'"
echo "   Select: GitHub"
echo "   Repository: ascension-ai"
echo "   Branch: main"
echo ""
echo "   The amplify.yml file is already configured!"
echo ""

# Option 2: Manual deployment via S3 and Amplify
echo "Option 2: Create S3 bucket for deployment"
echo "-----------------------------------------"
read -p "Do you want to create an S3 deployment bucket? (y/n): " create_bucket

if [ "$create_bucket" = "y" ]; then
    BUCKET_NAME="ascension-ai-deploy-$(date +%s)"

    echo "Creating S3 bucket: $BUCKET_NAME"
    aws s3 mb s3://$BUCKET_NAME --profile data-pipeline-project --region us-east-1

    echo "Uploading code to S3..."
    aws s3 sync . s3://$BUCKET_NAME/ \
        --exclude "node_modules/*" \
        --exclude ".next/*" \
        --exclude ".git/*" \
        --profile data-pipeline-project \
        --region us-east-1

    echo ""
    echo "✅ Code uploaded to S3: $BUCKET_NAME"
    echo ""
    echo "Now go to AWS Amplify Console:"
    echo "1. https://console.aws.amazon.com/amplify/home?region=us-east-1"
    echo "2. Click 'New app' > 'Host web app'"
    echo "3. Select 'Deploy without Git provider'"
    echo "4. Choose 'Amazon S3'"
    echo "5. Bucket: $BUCKET_NAME"
fi

echo ""
echo "===================================="
echo "🎉 Ready for deployment!"
echo ""
echo "Amplify will:"
echo "- Build your Next.js app in the cloud"
echo "- Deploy to a global CDN"
echo "- Provide you with a URL"
echo "- Set up CI/CD for automatic deployments"
echo ""
echo "Your amplify.yml is already configured for optimal Next.js deployment!"