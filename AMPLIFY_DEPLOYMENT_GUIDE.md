# AWS Amplify Deployment Guide for Ascension AI

## ✅ Pre-Deployment Checklist

Your project is now ready for AWS Amplify deployment! The following have been configured:

- ✅ Git repository initialized
- ✅ `amplify.yml` configuration file created
- ✅ Next.js configured for Amplify hosting
- ✅ All code committed to Git
- ✅ Package-lock.json generated for consistent builds

## 🚀 Deployment Steps

### Option 1: Deploy via GitHub (Recommended)

1. **Push to GitHub**
   ```bash
   # Create a new repository on GitHub first, then:
   git remote add origin https://github.com/YOUR_USERNAME/ascension-ai.git
   git branch -M main
   git push -u origin main
   ```

2. **Connect to AWS Amplify**
   - Go to [AWS Amplify Console](https://console.aws.amazon.com/amplify)
   - Click "New app" → "Host web app"
   - Select "GitHub" as your source provider
   - Authorize AWS Amplify to access your GitHub account
   - Select your repository and branch (main)

3. **Configure Build Settings**
   - Amplify will auto-detect the `amplify.yml` file
   - Review the build settings (should be pre-configured correctly)
   - Environment: Choose "Production" or "Development"

4. **Deploy**
   - Click "Save and deploy"
   - Wait for the build to complete (usually 5-10 minutes)
   - Your app will be live at: `https://main.XXXXXXXXX.amplifyapp.com`

### Option 2: Deploy via Manual Upload

1. **Build the Project Locally**
   ```bash
   npm run build
   ```

2. **Create a Deployment Bundle**
   ```bash
   # Create a zip file of your project (excluding node_modules)
   zip -r ascension-ai.zip . -x "node_modules/*" ".git/*" ".next/cache/*"
   ```

3. **Upload to Amplify**
   - Go to [AWS Amplify Console](https://console.aws.amazon.com/amplify)
   - Click "New app" → "Host web app"
   - Select "Deploy without Git provider"
   - Drop your zip file or browse to select it
   - Configure app name and environment

### Option 3: Deploy via AWS CLI

1. **Install AWS CLI and Amplify CLI**
   ```bash
   # Install AWS CLI
   curl "https://awscli.amazonaws.com/AWSCLIV2.pkg" -o "AWSCLIV2.pkg"
   sudo installer -pkg AWSCLIV2.pkg -target /

   # Install Amplify CLI
   npm install -g @aws-amplify/cli
   ```

2. **Configure AWS Credentials**
   ```bash
   aws configure
   # Enter your AWS Access Key ID and Secret Access Key
   ```

3. **Initialize Amplify**
   ```bash
   amplify init
   # Follow the prompts to configure your app
   ```

4. **Add Hosting**
   ```bash
   amplify add hosting
   # Select: Hosting with Amplify Console
   # Select: Continuous deployment (Git-based)
   ```

5. **Publish**
   ```bash
   amplify publish
   ```

## 🌐 Custom Domain Setup

After deployment, set up your custom domain (ascension-ai.net):

1. **In Amplify Console**
   - Go to your app → Domain management
   - Click "Add domain"
   - Enter: `ascension-ai.net`

2. **DNS Configuration**
   - Add the provided CNAME records to your domain registrar
   - For root domain, you may need to:
     - Use Route 53 (AWS's DNS service), OR
     - Set up domain forwarding from your registrar

3. **SSL Certificate**
   - Amplify automatically provisions an SSL certificate
   - This may take 15-30 minutes to activate

## 🔧 Environment Variables

If you need to add environment variables:

1. **In Amplify Console**
   - Go to App settings → Environment variables
   - Add your variables (e.g., API keys)

2. **Update Build Settings**
   ```yaml
   build:
     commands:
       - echo "NEXT_PUBLIC_API_URL=$API_URL" >> .env.production
       - npm run build
   ```

## 📊 Build Settings Reference

Your `amplify.yml` is configured with:
- **Node version**: Latest LTS (auto-detected)
- **Build command**: `npm run build`
- **Build output**: `.next` directory
- **Cache**: `node_modules` and `.next/cache`

## 🚦 Post-Deployment Checklist

- [ ] Verify all pages load correctly
- [ ] Test contact form functionality
- [ ] Check mobile responsiveness
- [ ] Verify animations work properly
- [ ] Test navigation and scroll behavior
- [ ] Set up monitoring and analytics
- [ ] Configure custom domain
- [ ] Set up email notifications for form submissions

## 🔍 Monitoring & Analytics

1. **Enable Amplify Monitoring**
   - Go to App settings → Monitoring
   - Enable CloudWatch alarms

2. **Add Analytics** (Optional)
   ```bash
   npm install @aws-amplify/analytics
   ```

## 🆘 Troubleshooting

### Build Failures
- Check the build logs in Amplify Console
- Ensure all dependencies are in `package.json`
- Verify Node version compatibility

### 404 Errors
- Check `trailingSlash: true` in next.config.mjs
- Verify rewrites and redirects

### Performance Issues
- Enable Amplify Performance Mode
- Optimize images and assets
- Use Next.js Image Optimization

## 📚 Resources

- [AWS Amplify Docs](https://docs.amplify.aws/)
- [Next.js on Amplify](https://docs.amplify.aws/guides/hosting/nextjs/q/platform/js/)
- [Amplify Discord](https://discord.gg/amplify)

## 🎉 Success!

Once deployed, your Ascension AI website will be:
- Globally distributed via CloudFront CDN
- Auto-scaling based on traffic
- Secured with SSL/TLS
- Continuously deployed with each git push

---

**Need Help?** Check the Amplify build logs or reach out in the AWS Amplify Discord community.