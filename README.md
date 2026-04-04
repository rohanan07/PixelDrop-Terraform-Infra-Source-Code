# PixelDrop – AWS Infrastructure as Code

![Terraform](https://img.shields.io/badge/IaC-Terraform-purple?logo=terraform)
![AWS](https://img.shields.io/badge/AWS-Cloud-orange?logo=amazonaws)
![Infrastructure](https://img.shields.io/badge/Infrastructure-as%20Code-blue)
![Architecture](https://img.shields.io/badge/Architecture-3--Tier%20AWS-success)
![Scaling](https://img.shields.io/badge/Scaling-Auto%20Scaling%20Group-blueviolet)
![Deployment](https://img.shields.io/badge/Deployment-Rolling%20Deployments-brightgreen)
![Security](https://img.shields.io/badge/Security-Secrets%20Manager%20%7C%20SSM-red)
![License](https://img.shields.io/badge/license-MIT-green)

This repository contains the complete **Terraform configuration** used to provision the production infrastructure for **PixelDrop**, a high-performance wallpaper delivery platform.

The infrastructure follows modern DevOps principles including **Infrastructure as Code (IaC)**, **immutable deployments**, **network isolation**, and **automated CI/CD integration**.

The application layer deployed on this infrastructure is maintained in a separate repository.

---

# 🏗️ Architecture Overview
![Architecture Diagram](https://github.com/rohanan07/PixelDrop-Terraform-Infra-Source-Code/blob/main/pixeldrop%20terraform%20architecture.png)

The infrastructure implements a **highly available three-tier architecture on AWS** across multiple Availability Zones.

```
Internet
   │
   ▼
Application Load Balancer (Public Subnets)
   │
   ▼
EC2 Auto Scaling Group (Private Subnets)
   │
   ▼
Amazon RDS PostgreSQL (Database Subnets)
```

Supporting components include:

- Amazon CloudFront for image delivery
- Amazon S3 for asset storage
- NAT Gateways for controlled outbound internet access
- Bastion Host for secure administrative access

---

# 🏗️ Architectural Decisions

## 1. Network Topology & Isolation

The network layer is built using a **custom VPC** designed for security and high availability.

### Custom VPC
A logically isolated network spanning multiple **Availability Zones**.

### Public Subnets
Hosts internet-facing resources:

- Application Load Balancer (ALB)
- Bastion Host

These subnets route internet traffic through an **Internet Gateway**.

### Private Subnets

Application and database layers are isolated from the internet:

- **Backend Subnets:** EC2 Auto Scaling Group running the Node.js application
- **Database Subnets:** Amazon RDS PostgreSQL instance

Outbound internet access for package updates and image pulls is routed through **NAT Gateways**.

---

## 2. Immutable Infrastructure

The compute layer is designed around **ephemeral infrastructure** principles.

### Auto Scaling Group

Application servers are managed through an **Auto Scaling Group (ASG)**.

Instances are treated as disposable and are replaced during deployments rather than updated in place.

### Dynamic Bootstrapping

EC2 instances are launched via **Launch Templates** and configured at runtime using **Base64-encoded cloud-init scripts**.

During boot, instances dynamically retrieve:

- Database credentials from **AWS Secrets Manager**
- Latest Docker image tag from **AWS Systems Manager Parameter Store**

### Zero-Downtime Deployments

Application deployments use **ASG Instance Refresh**, enabling rolling replacement of instances while maintaining service availability.

---

## 3. Security Posture

Security is enforced through multiple layers.

### Security Groups

Traffic is tightly controlled using layered firewall rules.

- **ALB Security Group**  
  Accepts HTTP/HTTPS traffic from the internet.

- **Backend Security Group**  
  Accepts application traffic only from the ALB on port **8080**.

- **RDS Security Group**  
  Accepts database traffic only from:
  - Backend EC2 instances
  - Bastion Host

### Principle of Least Privilege

Application instances assume an **IAM Role** with minimal required permissions:

- `secretsmanager:GetSecretValue`
- Amazon ECR read access
- AWS Systems Manager parameter retrieval

---

# 📂 Repository Structure

```
pixeldrop-infra
│
├── backend.tf                 # Remote state configuration (S3 + DynamoDB)
├── provider.tf                # AWS provider configuration
├── .terraform.lock.hcl        # Terraform dependency lock file
├── .gitignore
│
├── environments               # Environment specific Terraform configs
│   ├── dev
│       ├── main.tf
│       ├── outputs.tf
│       ├── variables.tf
│
├── modules
│   ├── alb                    # Application Load Balancer module
│   ├── asg                    # Auto Scaling Group module
│   ├── ec2                    # EC2 related configurations
│   ├── iam                    # IAM roles and policies
│   ├── rds                    # PostgreSQL RDS instance
│   ├── secrets                # AWS Secrets Manager resources
│   ├── security               # Security groups and networking rules
│   ├── ssm                    # SSM Parameter Store configuration
│   ├── vpc                    # VPC, subnets, NAT gateways, routing
│   │
│   └── serverless             # Serverless components
│       ├── lambda_src         # Lambda function source code
│       │   ├── index.js
│       ├── lambda.tf          # Lambda function infrastructure
│       ├── iam.tf             # IAM role for Lambda
│       ├── s3.tf              # S3 bucket for assets
│       ├── cloudfront.tf      # CloudFront distribution
│       ├── variables.tf
│       ├── outputs.tf
│       └── lambda_function.zip
```


---

# 🚀 Usage

## 1. Initialize Terraform

Initializes the working directory and downloads required providers.

```bash
terraform init
```

---

## 2. Review the Execution Plan

Shows which resources will be created, updated, or destroyed.

```bash
terraform plan
```

---

## 3. Apply the Configuration

Creates or updates the infrastructure.

```bash
terraform apply --auto-approve
```

---

## 4. Teardown Infrastructure

Destroys all resources managed by Terraform.

```bash
terraform destroy --auto-approve
```

---

# 🔐 Remote State Management

Terraform state is stored remotely using **Amazon S3** with **DynamoDB state locking**.

This ensures:

- safe collaboration
- state consistency
- prevention of concurrent modifications

---

# 🔗 Related Repositories

### PixelDrop Backend API & CI/CD

Contains the Node.js application, Docker configuration, and GitHub Actions pipelines that deploy to this infrastructure.

```
https://github.com/rohanan07/PixelDrop-Backend-Source-Code.git
```

---

# 📄 License

MIT License
