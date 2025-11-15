# Deployment Scripts for Apigee Shared Flow

# Script to create service accounts for different environments
# Run this script to set up the necessary service accounts

#!/bin/bash

# Configuration
PROJECT_ID="your-gcp-project-id"
ENVIRONMENTS=("dev" "test" "prod")

echo "Creating service accounts for Apigee CI/CD..."

for env in "${ENVIRONMENTS[@]}"; do
    SA_NAME="apigee-cicd-${env}"
    SA_EMAIL="${SA_NAME}@${PROJECT_ID}.iam.gserviceaccount.com"
    
    echo "Creating service account for ${env} environment..."
    
    # Create service account
    gcloud iam service-accounts create ${SA_NAME} \
        --display-name="Apigee CI/CD ${env^}" \
        --description="Service account for Apigee CI/CD in ${env} environment" \
        --project=${PROJECT_ID}
    
    # Assign roles
    gcloud projects add-iam-policy-binding ${PROJECT_ID} \
        --member="serviceAccount:${SA_EMAIL}" \
        --role="roles/apigee.environmentAdmin"
    
    gcloud projects add-iam-policy-binding ${PROJECT_ID} \
        --member="serviceAccount:${SA_EMAIL}" \
        --role="roles/apigee.developerAdmin"
    
    # Create key
    gcloud iam service-accounts keys create "key-${env}.json" \
        --iam-account=${SA_EMAIL} \
        --project=${PROJECT_ID}
    
    echo "Service account created for ${env}. Key saved as key-${env}.json"
    echo "Base64 encode this key for GitLab CI/CD variables:"
    echo "base64 -w 0 key-${env}.json"
    echo "---"
done

echo "Service account setup completed!"
echo "Remember to:"
echo "1. Base64 encode each key file"
echo "2. Add them as masked variables in GitLab CI/CD settings"
echo "3. Delete the key files after uploading to GitLab"