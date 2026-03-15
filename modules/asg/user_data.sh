#!/bin/bash

# -------------------------------------------------------------------
# 1. SETUP LOGGING
# -------------------------------------------------------------------
exec > >(tee /var/log/user-data.log|logger -t user-data -s 2>/dev/console) 2>&1
echo "Starting user data script execution..."

# -------------------------------------------------------------------
# 2. WAIT FOR NETWORK ATTACHMENT (The Ubuntu Fix)
# -------------------------------------------------------------------
echo "Waiting 30 seconds for NAT Gateway routing to initialize..."
sleep 30

# -------------------------------------------------------------------
# 3. INSTALL DEPENDENCIES (Forcing IPv4)
# -------------------------------------------------------------------
echo "Updating OS and installing Docker, jq, and AWS CLI..."
# Force IPv4 to stop Ubuntu from attempting to hit IPv6 mirrors
apt-get -o Acquire::ForceIPv4=true update -y
apt-get -o Acquire::ForceIPv4=true install -y docker.io jq awscli

systemctl start docker
systemctl enable docker
usermod -aG docker ubuntu

# -------------------------------------------------------------------
# 4. SET TERRAFORM INJECTED VARIABLES
# -------------------------------------------------------------------
REGION="${aws_region}"
ECR_URL="${ecr_url}"
SSM_PARAM_NAME="${image_tag_param_name}"
SECRET_NAME="${secret_name}"

# -------------------------------------------------------------------
# 5. FETCH DATABASE CREDENTIALS FROM SECRETS MANAGER
# -------------------------------------------------------------------
echo "Fetching database credentials from Secrets Manager..."
SECRET_JSON=$(aws secretsmanager get-secret-value \
  --secret-id $SECRET_NAME \
  --region $REGION \
  --query SecretString \
  --output text)

DB_HOST=$(echo $SECRET_JSON | jq -r '.host')
DB_USER=$(echo $SECRET_JSON | jq -r '.username')
DB_PASS=$(echo $SECRET_JSON | jq -r '.password')
DB_NAME=$(echo $SECRET_JSON | jq -r '.dbname')

# -------------------------------------------------------------------
# 6. FETCH LATEST DOCKER IMAGE TAG FROM SSM
# -------------------------------------------------------------------
echo "Fetching latest image tag from SSM Parameter Store..."
IMAGE_TAG=$(aws ssm get-parameter \
  --name $SSM_PARAM_NAME \
  --region $REGION \
  --query "Parameter.Value" \
  --output text)

# -------------------------------------------------------------------
# 7. AUTHENTICATE AND PULL DOCKER IMAGE
# -------------------------------------------------------------------
echo "Authenticating with Amazon ECR..."
aws ecr get-login-password --region $REGION | docker login --username AWS --password-stdin $ECR_URL

echo "Pulling Docker image: $ECR_URL:$IMAGE_TAG..."
docker pull $ECR_URL:$IMAGE_TAG

# -------------------------------------------------------------------
# 8. RUN THE NODE.JS CONTAINER
# -------------------------------------------------------------------
echo "Starting the Node.js backend container..."

docker run -d \
  --name pixeldrop-backend \
  --restart unless-stopped \
  -p 8080:8080 \
  -e DB_HOST=$DB_HOST \
  -e DB_USER=$DB_USER \
  -e DB_PASSWORD=$DB_PASS \
  -e DB_NAME=$DB_NAME \
  -e NODE_ENV=production \
  $ECR_URL:$IMAGE_TAG

echo "User data script completed successfully!"