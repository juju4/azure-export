# ================================
# Azure Subscription Export Script
# ================================
# AIL3

$subscriptionId = (az account subscription --id)
$outputDir = "./exported"
$convertToBicep = $true

Write-Host "Setting subscription..."
az account set --subscription $subscriptionId

# Create folder structure
New-Item -ItemType Directory -Force -Path "$outputDir/resource-groups" | Out-Null
New-Item -ItemType Directory -Force -Path "$outputDir/policy/definitions" | Out-Null
New-Item -ItemType Directory -Force -Path "$outputDir/policy/assignments" | Out-Null
New-Item -ItemType Directory -Force -Path "$outputDir/policy/initiatives" | Out-Null
New-Item -ItemType Directory -Force -Path "$outputDir/rbac" | Out-Null
New-Item -ItemType Directory -Force -Path "$outputDir/management-groups" | Out-Null

# ==========================================
# EXPORT RESOURCE GROUPS + INDIVIDUAL RESOURCES
# ==========================================

Write-Host "Fetching resource groups..."
$resourceGroups = az group list --query "[].name" -o tsv

foreach ($rg in $resourceGroups) {
    Write-Host "Processing resource group: $rg"

    $rgDir = "$outputDir/resource-groups/$rg"
    New-Item -ItemType Directory -Force -Path $rgDir | Out-Null

    $resources = az resource list -g $rg --query "[].id" -o tsv

    foreach ($resId in $resources) {
        $resName = Split-Path $resId -Leaf
        $resType = az resource show --ids $resId --query "type" -o tsv
        $safeType = $resType -replace '/', '_'

        $fileBase = "$rgDir/${safeType}__${resName}"
        $armFile = "$fileBase.json"
        $bicepFile = "$fileBase.bicep"

        Write-Host "Exporting resource: $resName ($resType)"

        try {
            az resource export --ids $resId | Out-File -FilePath $armFile -Encoding utf8
        }
        catch {
            Write-Warning "Failed to export $resId"
            continue
        }

        if ($convertToBicep) {
            Write-Host "Converting to Bicep..."
            az bicep decompile --file $armFile --outfile $bicepFile
        }
    }
}

# ==========================
# EXPORT POLICY DEFINITIONS
# ==========================

Write-Host "Exporting policy definitions..."
$policyDefs = az policy definition list --query "[].name" -o tsv

foreach ($def in $policyDefs) {
    az policy definition show --name $def |
        Out-File -FilePath "$outputDir/policy/definitions/${def}.json" -Encoding utf8
}

# ==========================
# EXPORT POLICY INITIATIVES
# ==========================

Write-Host "Exporting policy initiatives..."
$policySets = az policy set-definition list --query "[].name" -o tsv

foreach ($set in $policySets) {
    az policy set-definition show --name $set |
        Out-File -FilePath "$outputDir/policy/initiatives/${set}.json" -Encoding utf8
}

# ==========================
# EXPORT POLICY ASSIGNMENTS
# ==========================

Write-Host "Exporting policy assignments..."
$policyAssignments = az policy assignment list --query "[].name" -o tsv

foreach ($assign in $policyAssignments) {
    az policy assignment show --name $assign |
        Out-File -FilePath "$outputDir/policy/assignments/${assign}.json" -Encoding utf8
}

# ==========================
# EXPORT RBAC ROLE ASSIGNMENTS
# ==========================

Write-Host "Exporting RBAC role assignments..."
az role assignment list |
    Out-File -FilePath "$outputDir/rbac/role-assignments.json" -Encoding utf8

# ==========================
# EXPORT MANAGEMENT GROUPS
# ==========================

Write-Host "Exporting management groups..."
$mgList = az account management-group list --query "[].name" -o tsv

foreach ($mg in $mgList) {
    az account management-group show --name $mg |
        Out-File -FilePath "$outputDir/management-groups/${mg}.json" -Encoding utf8
}

Write-Host "Export completed."
