<#
.SYNOPSIS
    Script to run Databricks Unity Catalog Terraform examples.

.DESCRIPTION
    This PowerShell script provides an interactive menu to initialize, plan, apply,
    or destroy any of the Terraform examples in this repository.

.EXAMPLE
    .\run-examples.ps1
    
.EXAMPLE
    .\run-examples.ps1 -Example "basic-catalog-schema-table" -Action "plan"

.NOTES
    Prerequisites:
    - Terraform CLI installed and in PATH
    - Azure CLI authenticated (az login)
    - Databricks CLI configured (optional)
    - Required environment variables set for authentication
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [ValidateSet(
        "basic-catalog-schema-table",
        "external-location-keyvault",
        "external-location-managed-identity",
        "external-location-service-principal"
    )]
    [string]$Example,

    [Parameter(Mandatory = $false)]
    [ValidateSet("init", "plan", "apply", "destroy", "validate", "fmt")]
    [string]$Action
)

# Script configuration
$ErrorActionPreference = "Stop"
$ScriptRoot = $PSScriptRoot

# Define examples with descriptions
$Examples = @{
    "basic-catalog-schema-table" = @{
        Description = "Configure Unity Catalog grants on catalogs, schemas, and tables"
        Prerequisites = @("Unity Catalog enabled workspace", "Existing catalog and groups")
        RequiredVars = @()
    }
    "external-location-keyvault" = @{
        Description = "Create storage credential with Service Principal (secret from Key Vault)"
        Prerequisites = @("Azure Key Vault with SP secret", "Service Principal with storage access")
        RequiredVars = @("TF_VAR_key_vault_id", "TF_VAR_tenant_id", "TF_VAR_client_id")
    }
    "external-location-managed-identity" = @{
        Description = "Create storage credential with Managed Identity (RECOMMENDED)"
        Prerequisites = @("Databricks Access Connector", "ADLS Gen2 storage account")
        RequiredVars = @()
    }
    "external-location-service-principal" = @{
        Description = "Create storage credential with Service Principal (NOT recommended)"
        Prerequisites = @("Service Principal with storage access", "Client secret")
        RequiredVars = @("TF_VAR_tenant_id", "TF_VAR_client_id", "TF_VAR_client_secret")
    }
}

function Write-Header {
    param([string]$Text)
    Write-Host ""
    Write-Host "=" * 70 -ForegroundColor Cyan
    Write-Host " $Text" -ForegroundColor Cyan
    Write-Host "=" * 70 -ForegroundColor Cyan
    Write-Host ""
}

function Write-ExampleInfo {
    param([string]$ExampleName)
    
    $info = $Examples[$ExampleName]
    Write-Host "Example: " -NoNewline -ForegroundColor Yellow
    Write-Host $ExampleName -ForegroundColor White
    Write-Host "Description: " -NoNewline -ForegroundColor Yellow
    Write-Host $info.Description -ForegroundColor White
    Write-Host ""
    
    if ($info.Prerequisites.Count -gt 0) {
        Write-Host "Prerequisites:" -ForegroundColor Yellow
        foreach ($prereq in $info.Prerequisites) {
            Write-Host "  - $prereq" -ForegroundColor Gray
        }
        Write-Host ""
    }
    
    if ($info.RequiredVars.Count -gt 0) {
        Write-Host "Required Environment Variables:" -ForegroundColor Yellow
        foreach ($var in $info.RequiredVars) {
            $value = [Environment]::GetEnvironmentVariable($var)
            $status = if ($value) { "[SET]" } else { "[NOT SET]" }
            $color = if ($value) { "Green" } else { "Red" }
            Write-Host "  - $var " -NoNewline -ForegroundColor Gray
            Write-Host $status -ForegroundColor $color
        }
        Write-Host ""
    }
}

function Show-Menu {
    Write-Header "Databricks Unity Catalog Terraform Examples"
    
    Write-Host "Available Examples:" -ForegroundColor Yellow
    Write-Host ""
    
    $i = 1
    foreach ($example in $Examples.Keys | Sort-Object) {
        $info = $Examples[$example]
        Write-Host "  [$i] " -NoNewline -ForegroundColor Cyan
        Write-Host $example -ForegroundColor White
        Write-Host "      $($info.Description)" -ForegroundColor Gray
        $i++
    }
    
    Write-Host ""
    Write-Host "  [0] Exit" -ForegroundColor Red
    Write-Host ""
}

function Show-ActionMenu {
    Write-Host "Available Actions:" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "  [1] init     - Initialize Terraform (download providers)" -ForegroundColor White
    Write-Host "  [2] validate - Validate configuration syntax" -ForegroundColor White
    Write-Host "  [3] fmt      - Format Terraform files" -ForegroundColor White
    Write-Host "  [4] plan     - Preview changes" -ForegroundColor White
    Write-Host "  [5] apply    - Apply changes" -ForegroundColor White
    Write-Host "  [6] destroy  - Destroy resources" -ForegroundColor Red
    Write-Host ""
    Write-Host "  [0] Back to example selection" -ForegroundColor Gray
    Write-Host ""
}

function Invoke-TerraformAction {
    param(
        [string]$ExamplePath,
        [string]$Action
    )
    
    $originalLocation = Get-Location
    
    try {
        Set-Location $ExamplePath
        
        switch ($Action) {
            "init" {
                Write-Host "Running: terraform init" -ForegroundColor Cyan
                terraform init
            }
            "validate" {
                Write-Host "Running: terraform validate" -ForegroundColor Cyan
                terraform validate
            }
            "fmt" {
                Write-Host "Running: terraform fmt" -ForegroundColor Cyan
                terraform fmt
            }
            "plan" {
                Write-Host "Running: terraform plan" -ForegroundColor Cyan
                terraform plan -out=tfplan
            }
            "apply" {
                $confirm = Read-Host "Are you sure you want to apply changes? (yes/no)"
                if ($confirm -eq "yes") {
                    if (Test-Path "tfplan") {
                        Write-Host "Running: terraform apply tfplan" -ForegroundColor Cyan
                        terraform apply tfplan
                    } else {
                        Write-Host "Running: terraform apply" -ForegroundColor Cyan
                        terraform apply
                    }
                } else {
                    Write-Host "Apply cancelled." -ForegroundColor Yellow
                }
            }
            "destroy" {
                Write-Host "WARNING: This will destroy all resources!" -ForegroundColor Red
                $confirm = Read-Host "Type 'destroy' to confirm"
                if ($confirm -eq "destroy") {
                    Write-Host "Running: terraform destroy" -ForegroundColor Cyan
                    terraform destroy
                } else {
                    Write-Host "Destroy cancelled." -ForegroundColor Yellow
                }
            }
        }
    }
    finally {
        Set-Location $originalLocation
    }
}

function Test-Prerequisites {
    $hasErrors = $false
    
    # Check Terraform
    if (-not (Get-Command terraform -ErrorAction SilentlyContinue)) {
        Write-Host "ERROR: Terraform CLI not found in PATH" -ForegroundColor Red
        $hasErrors = $true
    } else {
        $tfVersion = terraform version -json | ConvertFrom-Json
        Write-Host "Terraform version: $($tfVersion.terraform_version)" -ForegroundColor Green
    }
    
    # Check Azure CLI (optional but recommended)
    if (Get-Command az -ErrorAction SilentlyContinue) {
        try {
            $account = az account show 2>$null | ConvertFrom-Json
            Write-Host "Azure CLI: Logged in as $($account.user.name)" -ForegroundColor Green
        } catch {
            Write-Host "WARNING: Azure CLI not authenticated (run 'az login')" -ForegroundColor Yellow
        }
    } else {
        Write-Host "WARNING: Azure CLI not found (optional)" -ForegroundColor Yellow
    }
    
    return -not $hasErrors
}

# Main execution
function Main {
    Write-Header "Prerequisites Check"
    
    if (-not (Test-Prerequisites)) {
        Write-Host "Please install required tools and try again." -ForegroundColor Red
        exit 1
    }
    
    # If parameters provided, run directly
    if ($Example -and $Action) {
        $examplePath = Join-Path $ScriptRoot $Example
        
        if (-not (Test-Path $examplePath)) {
            Write-Host "ERROR: Example path not found: $examplePath" -ForegroundColor Red
            exit 1
        }
        
        Write-ExampleInfo -ExampleName $Example
        Invoke-TerraformAction -ExamplePath $examplePath -Action $Action
        exit 0
    }
    
    # Interactive mode
    while ($true) {
        Show-Menu
        $exampleChoice = Read-Host "Select an example (0-4)"
        
        if ($exampleChoice -eq "0") {
            Write-Host "Goodbye!" -ForegroundColor Cyan
            exit 0
        }
        
        $exampleKeys = $Examples.Keys | Sort-Object
        $selectedIndex = [int]$exampleChoice - 1
        
        if ($selectedIndex -lt 0 -or $selectedIndex -ge $exampleKeys.Count) {
            Write-Host "Invalid selection. Please try again." -ForegroundColor Red
            continue
        }
        
        $selectedExample = $exampleKeys[$selectedIndex]
        $examplePath = Join-Path $ScriptRoot $selectedExample
        
        Write-Header "Selected: $selectedExample"
        Write-ExampleInfo -ExampleName $selectedExample
        
        while ($true) {
            Show-ActionMenu
            $actionChoice = Read-Host "Select an action (0-6)"
            
            if ($actionChoice -eq "0") {
                break
            }
            
            $actionMap = @{
                "1" = "init"
                "2" = "validate"
                "3" = "fmt"
                "4" = "plan"
                "5" = "apply"
                "6" = "destroy"
            }
            
            if ($actionMap.ContainsKey($actionChoice)) {
                $selectedAction = $actionMap[$actionChoice]
                Write-Host ""
                Invoke-TerraformAction -ExamplePath $examplePath -Action $selectedAction
                Write-Host ""
                Write-Host "Press Enter to continue..." -ForegroundColor Gray
                Read-Host
            } else {
                Write-Host "Invalid selection. Please try again." -ForegroundColor Red
            }
        }
    }
}

# Run main function
Main
