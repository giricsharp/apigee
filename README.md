# Apigee Shared Flow Deployment Pipeline

This repository contains the GitLab CI/CD pipeline configuration for deploying Apigee Shared Flows to Google Cloud Platform.

## Project Structure

```
├── .gitlab-ci.yml                          # GitLab CI/CD pipeline configuration
├── sharedflowbundle/                       # Apigee Shared Flow bundle
│   ├── sharedflowbundle.xml                # Bundle manifest
│   ├── sharedflows/
│   │   └── shared-flow-dp2.xml             # Shared flow definition
│   └── policies/                           # Policy definitions
│       ├── Add-CORS-Headers.xml
│       ├── Validate-Request.xml
│       └── Log-Request.xml
├── tests/                                  # Test files
│   ├── postman-collection.json            # Postman test collection
│   └── postman-environment-dev.json       # Development environment config
└── README.md                              # This file
```

## Prerequisites

1. **GCP Project**: A Google Cloud Project with Apigee enabled
2. **Service Accounts**: Create service accounts for each environment (dev, test, prod) with the following roles:
   - Apigee Environment Admin
   - Apigee Organization Admin
3. **GitLab Variables**: Configure the following CI/CD variables in GitLab:
   - `GCP_PROJECT_ID`: Your GCP project ID
   - `APIGEE_ORG`: Your Apigee organization name
   - `DEV_GCP_SERVICE_ACCOUNT_KEY`: Base64 encoded service account key for dev
   - `TEST_GCP_SERVICE_ACCOUNT_KEY`: Base64 encoded service account key for test
   - `PROD_GCP_SERVICE_ACCOUNT_KEY`: Base64 encoded service account key for prod

## Pipeline Stages

### 1. Validate
- Validates the shared flow bundle structure
- Runs apigeelint for code quality checks
- Triggers on merge requests and main branches

### 2. Build
- Packages the shared flow bundle
- Creates deployment artifacts
- Generates versioned zip files

### 3. Deploy-Dev
- Deploys to development environment
- Manual trigger for controlled deployments
- Imports and deploys the shared flow

### 4. Test
- Runs automated tests using Newman (Postman CLI)
- Validates shared flow functionality
- Generates test reports

### 5. Deploy-Test
- Deploys to test environment
- Manual trigger after successful dev deployment and tests
- Only runs on main branch

### 6. Deploy-Prod
- Deploys to production environment
- Manual trigger after successful test deployment
- Additional approval gates recommended

## Configuration

### GitLab CI/CD Variables

Set the following variables in your GitLab project:

| Variable | Description | Scope | Masked |
|----------|-------------|-------|---------|
| `GCP_PROJECT_ID` | GCP Project ID | All | No |
| `APIGEE_ORG` | Apigee Organization | All | No |
| `DEV_GCP_SERVICE_ACCOUNT_KEY` | Dev Service Account Key (Base64) | All | Yes |
| `TEST_GCP_SERVICE_ACCOUNT_KEY` | Test Service Account Key (Base64) | All | Yes |
| `PROD_GCP_SERVICE_ACCOUNT_KEY` | Prod Service Account Key (Base64) | All | Yes |

### Service Account Permissions

Each environment service account needs these IAM roles:
- `roles/apigee.environmentAdmin`
- `roles/apigee.developerAdmin`

### Creating Service Account Keys

```bash
# Create service account
gcloud iam service-accounts create apigee-cicd-dev \
    --display-name="Apigee CI/CD Dev" \
    --description="Service account for Apigee CI/CD in dev environment"

# Assign roles
gcloud projects add-iam-policy-binding YOUR_PROJECT_ID \
    --member="serviceAccount:apigee-cicd-dev@YOUR_PROJECT_ID.iam.gserviceaccount.com" \
    --role="roles/apigee.environmentAdmin"

# Create and download key
gcloud iam service-accounts keys create key-dev.json \
    --iam-account=apigee-cicd-dev@YOUR_PROJECT_ID.iam.gserviceaccount.com

# Base64 encode for GitLab variable
base64 -w 0 key-dev.json
```

## Usage

### Development Workflow

1. **Feature Branch**: Create feature branch for changes
2. **Merge Request**: Create MR to trigger validation and build
3. **Manual Deploy**: Deploy to dev environment for testing
4. **Merge**: Merge to main branch for test/prod deployment

### Manual Deployment

All deployment jobs are manual to provide control:
- Navigate to GitLab CI/CD → Pipelines
- Click the play button for the desired deployment stage
- Monitor logs for deployment status

### Testing

Tests are automatically triggered after successful dev deployment:
- Postman collections are executed using Newman
- Results are available in GitLab test reports
- Custom test scripts can be added to the `tests/` directory

## Troubleshooting

### Common Issues

1. **Authentication Errors**
   - Verify service account keys are correctly base64 encoded
   - Check IAM permissions for service accounts
   - Ensure GCP project ID is correct

2. **Deployment Failures**
   - Check Apigee organization name
   - Verify shared flow bundle structure
   - Review apigeelint validation results

3. **Test Failures**
   - Update Postman environment files with correct URLs
   - Check API endpoints are accessible
   - Review test assertions

### Debugging

Enable debug logging by adding to pipeline:
```yaml
variables:
  GITLAB_CI_DEBUG: "true"
```

## Security Best Practices

1. **Service Account Keys**: Rotate regularly and store securely
2. **Least Privilege**: Grant minimum required permissions
3. **Environment Separation**: Use separate service accounts per environment
4. **Secrets Management**: Use GitLab CI/CD variables with masking enabled
5. **Audit Logging**: Enable GCP audit logs for deployment tracking

## Customization

### Adding New Policies

1. Create policy XML file in `sharedflowbundle/policies/`
2. Add policy reference to shared flow definition
3. Update tests if needed
4. Commit and trigger pipeline

### Environment-Specific Configuration

For environment-specific configurations:
1. Use GitLab CI/CD variables with environment scoping
2. Create separate configuration files per environment
3. Use variable substitution in deployment scripts

### Advanced Testing

Add additional test stages:
- Integration tests
- Security tests
- Performance tests
- Contract testing

## Support

For issues and questions:
1. Check GitLab pipeline logs
2. Review Apigee deployment logs
3. Consult Apigee documentation
4. Contact the platform team