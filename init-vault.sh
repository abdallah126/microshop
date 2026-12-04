#!/usr/bin/env bash
set -euo pipefail

# Read secrets from environment variables (fallback to dev defaults for local testing)
JWT_SECRET="${JWT_SECRET:-dev-only-jwt-secret-change-in-prod}"
INTERNAL_TOKEN="${INTERNAL_TOKEN:-dev-only-internal-token-change-in-prod}"
ADMIN_PASSWORD="${ADMIN_PASSWORD:-dev-only-admin-pass}"
DB_PASSWORD="${DB_PASSWORD:-app}"

echo "Configuring Vault Kubernetes Auth and KV secrets..."
kubectl exec -n vault vault-0 -- vault auth enable kubernetes || true

kubectl exec -n vault vault-0 -- sh -c '
vault write auth/kubernetes/config \
  kubernetes_host="https://$KUBERNETES_PORT_443_TCP_ADDR:443"
'

kubectl exec -n vault vault-0 -- vault kv put secret/microshop \
  JWT_SECRET="$JWT_SECRET" \
  INTERNAL_TOKEN="$INTERNAL_TOKEN" \
  ADMIN_PASSWORD="$ADMIN_PASSWORD" \
  DB_PASSWORD="$DB_PASSWORD"

kubectl exec -n vault vault-0 -- sh -c '
vault policy write microshop-policy - <<POLICY
path "secret/data/microshop" {
  capabilities = ["read"]
}
POLICY
'

kubectl exec -n vault vault-0 -- vault write auth/kubernetes/role/microshop-role \
  bound_service_account_names=default \
  bound_service_account_namespaces=microshop \
  policies=microshop-policy \
  ttl=24h

echo "Vault configuration completed successfully."
