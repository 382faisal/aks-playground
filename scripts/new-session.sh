#!/usr/bin/env bash
# Run once per KodeKloud session, after "az login" with the new session's account.
# It creates storage for the Terraform state, then gives GitHub this session's details.
set -euo pipefail

RG=$(az group list --query "[?starts_with(name,'kml_rg_main')].name | [0]" -o tsv)
if [ -z "$RG" ]; then
  echo "No kml_rg_main resource group found. Run 'az login' with the new session's account."
  exit 1
fi
SUBSCRIPTION=$(az account show --query id -o tsv)
TENANT=$(az account show --query tenantId -o tsv)

# Storage names: lowercase letters and digits only, 24 at most
STATE_ACCOUNT=$(printf 'tfstate%s' "${RG##*-}" | tr -cd 'a-z0-9' | cut -c1-24)

echo "Resource group:  $RG"
echo "State storage:   $STATE_ACCOUNT"
echo
echo "Copy these two from the playground start page:"
read -rp  "  Client ID: " CLIENT_ID
read -rsp "  Client secret (hidden while you paste): " CLIENT_SECRET
echo

echo "Creating storage for the Terraform state..."
az storage account create --name "$STATE_ACCOUNT" --resource-group "$RG" \
  --location eastus --sku Standard_LRS --min-tls-version TLS1_2 \
  --allow-blob-public-access false --output none
KEY=$(az storage account keys list --account-name "$STATE_ACCOUNT" \
  --resource-group "$RG" --query "[0].value" -o tsv)
az storage container create --name tfstate --account-name "$STATE_ACCOUNT" \
  --account-key "$KEY" --output none

echo "Saving the details in GitHub..."
for VAULT in playground-plan playground; do
  printf '%s' "$CLIENT_ID"     | gh secret set ARM_CLIENT_ID       --env "$VAULT"
  printf '%s' "$CLIENT_SECRET" | gh secret set ARM_CLIENT_SECRET   --env "$VAULT"
  printf '%s' "$TENANT"        | gh secret set ARM_TENANT_ID       --env "$VAULT"
  printf '%s' "$SUBSCRIPTION"  | gh secret set ARM_SUBSCRIPTION_ID --env "$VAULT"
  printf '%s' "$KEY"           | gh secret set ARM_ACCESS_KEY      --env "$VAULT"
done
gh variable set RESOURCE_GROUP --body "$RG"
gh variable set STATE_ACCOUNT  --body "$STATE_ACCOUNT"

echo "Done. Now push a new tag, or run an existing tag again."
