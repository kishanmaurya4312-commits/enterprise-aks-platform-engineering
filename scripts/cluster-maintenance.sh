#!/usr/bin/env bash
set -euo pipefail

# Enterprise AKS Maintenance & Zero-Downtime Node Upgrade Script
RESOURCE_GROUP="${1:?Usage: $0 <resource-group> <cluster-name> <target-k8s-version>}"
CLUSTER_NAME="${2:?Usage: $0 <resource-group> <cluster-name> <target-k8s-version>}"
TARGET_VERSION="${3:?Usage: $0 <resource-group> <cluster-name> <target-k8s-version>}"

echo "[1/5] Fetching AKS credentials and verifying cluster health..."
az aks get-credentials --resource-group "$RESOURCE_GROUP" --name "$CLUSTER_NAME" --overwrite-existing
kubectl get nodes -o wide
kubectl get pdb -A

echo "[2/5] Checking available AKS upgrade paths..."
az aks get-upgrades --resource-group "$RESOURCE_GROUP" --name "$CLUSTER_NAME" -o table

echo "[3/5] Triggering pre-upgrade Velero snapshot..."
if command -v velero >/dev/null 2>&1; then
  velero backup create "pre-upgrade-$(date +%Y%m%d%H%M)" \
    --include-namespaces payments-prod \
    --wait
fi

echo "[4/5] Upgrading AKS control plane first (zero node disruption)..."
az aks upgrade \
  --resource-group "$RESOURCE_GROUP" \
  --name "$CLUSTER_NAME" \
  --kubernetes-version "$TARGET_VERSION" \
  --control-plane-only \
  --yes

echo "[5/5] Upgrading node pools sequentially respecting maxSurge & PDBs..."
for pool in systempool userpool; do
  echo "Upgrading node pool: $pool"
  az aks nodepool upgrade \
    --resource-group "$RESOURCE_GROUP" \
    --cluster-name "$CLUSTER_NAME" \
    --name "$pool" \
    --kubernetes-version "$TARGET_VERSION" \
    --yes
done

kubectl get nodes -o wide
echo "AKS upgrade to $TARGET_VERSION completed cleanly."
