# PowerShell script for Windows users to set up service accounts
# Run this script in PowerShell to create the necessary service accounts

param(
    [Parameter(Mandatory=$true)]
    [string]$ProjectId,
    
    [Parameter(Mandatory=$false)]
    [string[]]$Environments = @("dev", "test", "prod")
)

Write-Host "Creating service accounts for Apigee CI/CD..." -ForegroundColor Green

foreach ($env in $Environments) {
    $saName = "apigee-cicd-$env"
    $saEmail = "$saName@$ProjectId.iam.gserviceaccount.com"
    
    Write-Host "Creating service account for $env environment..." -ForegroundColor Yellow
    
    # Create service account
    & gcloud iam service-accounts create $saName `
        --display-name="Apigee CI/CD $($env.Substring(0,1).ToUpper() + $env.Substring(1))" `
        --description="Service account for Apigee CI/CD in $env environment" `
        --project=$ProjectId
    
    if ($LASTEXITCODE -ne 0) {
        Write-Error "Failed to create service account for $env"
        continue
    }
    
    # Assign roles
    & gcloud projects add-iam-policy-binding $ProjectId `
        --member="serviceAccount:$saEmail" `
        --role="roles/apigee.environmentAdmin"
    
    & gcloud projects add-iam-policy-binding $ProjectId `
        --member="serviceAccount:$saEmail" `
        --role="roles/apigee.developerAdmin"
    
    # Create key
    & gcloud iam service-accounts keys create "key-$env.json" `
        --iam-account=$saEmail `
        --project=$ProjectId
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "Service account created for $env. Key saved as key-$env.json" -ForegroundColor Green
        
        # Base64 encode the key for GitLab
        $keyContent = Get-Content "key-$env.json" -Raw
        $bytes = [System.Text.Encoding]::UTF8.GetBytes($keyContent)
        $base64 = [System.Convert]::ToBase64String($bytes)
        
        Write-Host "Base64 encoded key for GitLab CI/CD variable:" -ForegroundColor Cyan
        Write-Host $base64 -ForegroundColor White
        Write-Host "---" -ForegroundColor Gray
    } else {
        Write-Error "Failed to create key for $env service account"
    }
}

Write-Host "Service account setup completed!" -ForegroundColor Green
Write-Host "Remember to:" -ForegroundColor Yellow
Write-Host "1. Copy the base64 encoded keys above" -ForegroundColor White
Write-Host "2. Add them as masked variables in GitLab CI/CD settings" -ForegroundColor White
Write-Host "3. Delete the key files after uploading to GitLab" -ForegroundColor White
Write-Host "4. Update the PROJECT_ID and APIGEE_ORG in .gitlab-ci.yml" -ForegroundColor White