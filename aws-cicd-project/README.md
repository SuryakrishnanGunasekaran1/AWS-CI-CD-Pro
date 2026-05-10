# 🚀 AWS CI/CD Pipeline — Demo App

> A Node.js web app deployed automatically via AWS CodePipeline → CodeBuild → CodeDeploy → EC2

![Pipeline](https://img.shields.io/badge/CI/CD-AWS%20CodePipeline-orange)
![Platform](https://img.shields.io/badge/Platform-AWS%20Free%20Tier-yellow)
![Node](https://img.shields.io/badge/Node.js-18.x-green)

---

## 📁 Project Structure

```
aws-cicd-project/
├── src/
│   └── app.js              # Express.js server
├── public/
│   └── index.html          # Frontend landing page
├── tests/
│   └── app.test.js         # Jest unit tests
├── scripts/
│   ├── before_install.sh   # Installs Node.js on EC2
│   ├── stop_server.sh      # Stops running app
│   ├── start_server.sh     # Starts new app version
│   └── validate_service.sh # Health check after deploy
├── buildspec.yml           # AWS CodeBuild instructions
├── appspec.yml             # AWS CodeDeploy instructions
├── package.json
└── README.md
```

---

## 🏗️ Architecture

```
GitHub Push → CodePipeline → CodeBuild (test+build) → CodeDeploy → EC2 (Live App)
```

---

## 🛠️ Step-by-Step AWS Setup

### Step 1 — Push This Project to GitHub

```bash
git init
git add .
git commit -m "Initial commit — AWS CI/CD app"
git remote add origin https://github.com/YOUR_USERNAME/aws-cicd-project.git
git push -u origin main
```

---

### Step 2 — Create an EC2 Instance

1. Go to **AWS Console → EC2 → Launch Instance**
2. Choose: **Amazon Linux 2 AMI** (Free Tier eligible)
3. Instance type: **t2.micro** (Free Tier)
4. Create a new key pair → download `.pem` file
5. Security Group — open these ports:
   - **Port 22** (SSH) — your IP
   - **Port 80** (HTTP) — Anywhere
   - **Port 3000** (App) — Anywhere
6. Launch the instance

#### Install CodeDeploy Agent on EC2

SSH into your instance and run:

```bash
ssh -i your-key.pem ec2-user@YOUR_EC2_IP

# On EC2:
sudo yum update -y
sudo yum install -y ruby wget

cd /home/ec2-user
wget https://aws-codedeploy-ap-south-1.s3.ap-south-1.amazonaws.com/latest/install
chmod +x ./install
sudo ./install auto

sudo systemctl start codedeploy-agent
sudo systemctl enable codedeploy-agent
sudo systemctl status codedeploy-agent  # Should show: active (running)
```

> ⚠️ Replace `ap-south-1` with your AWS region in the wget URL.

---

### Step 3 — Create IAM Roles

#### A) EC2 Role (for CodeDeploy access)

1. Go to **IAM → Roles → Create Role**
2. Trusted entity: **EC2**
3. Attach policies:
   - `AmazonEC2RoleforAWSCodeDeploy`
   - `AmazonS3ReadOnlyAccess`
4. Name it: `EC2-CodeDeploy-Role`
5. **Attach this role to your EC2 instance** (EC2 → Actions → Security → Modify IAM Role)

#### B) CodeDeploy Role

1. **IAM → Roles → Create Role**
2. Trusted entity: **CodeDeploy**
3. Attach policy: `AWSCodeDeployRole`
4. Name it: `CodeDeploy-Service-Role`

#### C) CodePipeline Role

1. **IAM → Roles → Create Role**
2. Trusted entity: **CodePipeline**
3. Attach policies:
   - `AWSCodePipelineFullAccess`
   - `AWSCodeBuildAdminAccess`
   - `AWSCodeDeployFullAccess`
   - `AmazonS3FullAccess`
4. Name it: `CodePipeline-Service-Role`

---

### Step 4 — Create S3 Bucket (for build artifacts)

1. Go to **S3 → Create Bucket**
2. Name: `my-cicd-artifacts-YOUR_NAME` (must be globally unique)
3. Region: Same as your EC2
4. Uncheck "Block all public access" → acknowledge
5. Leave everything else default → Create

---

### Step 5 — Create CodeDeploy Application

1. Go to **CodeDeploy → Applications → Create Application**
2. Application name: `my-cicd-app`
3. Compute platform: **EC2/On-premises**
4. Click **Create**

#### Create Deployment Group

1. Inside your app → **Create Deployment Group**
2. Name: `my-cicd-deployment-group`
3. Service role: `CodeDeploy-Service-Role`
4. Deployment type: **In-place**
5. Environment → **Amazon EC2 Instances**
   - Tag Key: `Name`, Value: `your-ec2-instance-name`
6. Deployment config: `CodeDeployDefault.AllAtOnce`
7. Uncheck Load Balancer → Create

---

### Step 6 — Create CodeBuild Project

1. Go to **CodeBuild → Create Build Project**
2. Project name: `my-cicd-build`
3. Source: **GitHub** → Connect your account → select your repo
4. Environment:
   - Managed image: **Amazon Linux 2**
   - Runtime: **Standard**
   - Image: `aws/codebuild/amazonlinux2-x86_64-standard:4.0`
   - Service role: Create new (auto-generated)
5. Buildspec: **Use buildspec file** (it reads `buildspec.yml` from repo)
6. Artifacts: **Amazon S3** → select your S3 bucket
7. Create build project

---

### Step 7 — Create CodePipeline

1. Go to **CodePipeline → Create Pipeline**
2. Pipeline name: `my-cicd-pipeline`
3. Service role: `CodePipeline-Service-Role`
4. Artifact store: **Custom location** → select your S3 bucket

**Stage 1 — Source:**
- Provider: **GitHub (Version 2)**
- Connect to GitHub → select your repo → branch: `main`

**Stage 2 — Build:**
- Provider: **AWS CodeBuild**
- Select: `my-cicd-build`

**Stage 3 — Deploy:**
- Provider: **AWS CodeDeploy**
- Application: `my-cicd-app`
- Deployment group: `my-cicd-deployment-group`

5. Review and **Create Pipeline** ✅

---

### Step 8 — Test Your Pipeline!

Make any change and push to GitHub:

```bash
# Edit public/index.html — change any text
git add .
git commit -m "test: trigger pipeline"
git push origin main
```

Watch in AWS Console → CodePipeline — it will automatically:
1. ✅ Pull code from GitHub
2. ✅ Run `npm install` + `npm test`
3. ✅ Deploy to your EC2

Visit `http://YOUR_EC2_PUBLIC_IP:3000` to see your live app! 🎉

---

## 🧪 Running Tests Locally

```bash
npm install
npm test
```

---

## 📄 Resume Bullets

- Designed and deployed an **automated CI/CD pipeline** on AWS using CodePipeline, CodeBuild, and CodeDeploy
- Configured **GitHub webhook integration** to trigger automated builds on every code push to `main` branch
- Provisioned **AWS EC2 (t2.micro)** with IAM roles, security groups, and CodeDeploy agent
- Authored `buildspec.yml` and `appspec.yml` to define build, test, and deploy stages
- Implemented **health check validation** with automatic rollback on failed deployments

---

## 🛠 Tech Stack

| Technology | Purpose |
|---|---|
| Node.js + Express | Web application |
| Jest + Supertest | Unit testing |
| AWS CodePipeline | Orchestrate CI/CD |
| AWS CodeBuild | Build & test |
| AWS CodeDeploy | Deploy to EC2 |
| AWS EC2 (t2.micro) | Hosting |
| AWS S3 | Artifact storage |
| AWS IAM | Permissions |
| GitHub | Source control |

---

## 💰 Cost

**$0** — entirely on AWS Free Tier (within 12-month free tier limits)

---

*Built for resume/portfolio purposes — demonstrates real-world AWS DevOps skills*
