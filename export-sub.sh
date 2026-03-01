#!/bin/bash
# AIL3
# `az login`
# `az account show`

SUBSCRIPTION_ID="$(az account show --query id)"
OUTPUT_DIR="./exported"
CONVERT_TO_BICEP=true
ENABLE_POLICY=false
ENABLE_RBAC=true
ENABLE_MGMT=false

[ -d "${OUTPUT_DIR}" ] && echo "Fatal! existing output ${OUTPUT_DIR}" && exit 1

echo "Setting subscription..."
az account set --subscription "$SUBSCRIPTION_ID"

mkdir -p "$OUTPUT_DIR/resource-groups"
mkdir -p "$OUTPUT_DIR/policy/definitions"
mkdir -p "$OUTPUT_DIR/policy/assignments"
mkdir -p "$OUTPUT_DIR/policy/initiatives"
mkdir -p "$OUTPUT_DIR/rbac"
mkdir -p "$OUTPUT_DIR/management-groups"

###############################################
# EXPORT RESOURCE GROUPS + RESOURCES
###############################################

echo "Fetching resource groups..."
RESOURCE_GROUPS=$(az group list --query "[].name" -o tsv)

for RG in $RESOURCE_GROUPS; do
    echo "Processing resource group: $RG"

    RG_DIR="$OUTPUT_DIR/resource-groups/$RG"
    mkdir -p "$RG_DIR"

    RESOURCES=$(az resource list -g "$RG" --query "[].id" -o tsv)

    for RES_ID in $RESOURCES; do
        RES_NAME=$(basename "$RES_ID")
        RES_TYPE=$(az resource show --ids "$RES_ID" --query "type" -o tsv)
        SAFE_TYPE=$(echo "$RES_TYPE" | tr '/' '_')

        FILE_BASE="$RG_DIR/${SAFE_TYPE}__${RES_NAME}"
        ARM_FILE="${FILE_BASE}.json"
        BICEP_FILE="${FILE_BASE}.bicep"

        echo "Exporting resource: $RES_NAME ($RES_TYPE)"
        az resource export --ids "$RES_ID" > "$ARM_FILE"

        # shellcheck disable=SC2181
        if [ $? -ne 0 ]; then
            echo "Fatal! Failed to export $RES_ID"
            continue
        fi

        if [ "$CONVERT_TO_BICEP" = true ]; then
            az bicep decompile --file "$ARM_FILE" --outfile "$BICEP_FILE"
        fi
    done
done

if [ "$ENABLE_POLICY" = true ]; then
###############################################
# EXPORT POLICY DEFINITIONS
###############################################

echo "Exporting policy definitions..."
POLICY_DEFS=$(az policy definition list --query "[].name" -o tsv)

for DEF in $POLICY_DEFS; do
    az policy definition show --name "$DEF" \
        > "$OUTPUT_DIR/policy/definitions/${DEF}.json"
done

###############################################
# EXPORT POLICY INITIATIVES (policy sets)
###############################################

echo "Exporting policy initiatives..."
POLICY_SETS=$(az policy set-definition list --query "[].name" -o tsv)

for SET in $POLICY_SETS; do
    az policy set-definition show --name "$SET" \
        > "$OUTPUT_DIR/policy/initiatives/${SET}.json"
done

###############################################
# EXPORT POLICY ASSIGNMENTS
###############################################

echo "Exporting policy assignments..."
POLICY_ASSIGN=$(az policy assignment list --query "[].name" -o tsv)

for ASSIGN in $POLICY_ASSIGN; do
    az policy assignment show --name "$ASSIGN" \
        > "$OUTPUT_DIR/policy/assignments/${ASSIGN}.json"
done

fi

if [ "$ENABLE_RBAC" = true ]; then
###############################################
# EXPORT RBAC ROLE ASSIGNMENTS
###############################################

echo "Exporting RBAC role assignments..."
az role assignment list \
    > "$OUTPUT_DIR/rbac/role-assignments.json"

fi

if [ "$ENABLE_MGMT" = true ]; then
###############################################
# EXPORT MANAGEMENT GROUPS
###############################################

echo "Exporting management groups..."
MG_LIST=$(az account management-group list --query "[].name" -o tsv)

for MG in $MG_LIST; do
    az account management-group show --name "$MG" \
        > "$OUTPUT_DIR/management-groups/${MG}.json"
done

fi

echo "Export completed."
