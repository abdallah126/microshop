#!/bin/bash
kubectl exec -n vault vault-0 -- /bin/sh -c '
vault auth enable kubernetes 2>/dev/null || true
vault write auth/kubernetes/config kubernetes_host="https://kubernetes.default.svc:443"
vault kv put secret/microshop JWT_SECRET="supersecretjwtkey123" INTERNAL_TOKEN="internalservicetoken456" ADMIN_PASSWORD="AdminPassword123!"
vault policy write microshop-policy - <<EOP
path "secret/data/microshop" {
  capabilities = ["read"]
}
EOP
vault write auth/kubernetes/role/microshop-role \
  bound_service_account_names=default \
  bound_service_account_namespaces=microshop \
  policies=microshop-policy \
  ttl=24h
'
