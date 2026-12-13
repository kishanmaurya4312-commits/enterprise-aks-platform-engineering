# AKS Production Troubleshooting & Incident Runbook

## 1. CrashLoopBackOff
- **Symptoms:** Pod restarts repeatedly (`RESTARTS` incrementing, `Back-off restarting failed container`).
- **Diagnostics:**
  ```bash
  kubectl describe pod <pod> -n <ns>
  kubectl logs <pod> -n <ns> --previous
  kubectl get events -n <ns> --sort-by='.lastTimestamp'
  ```
- **Common Root Causes & Fix:**
  1. Missing ConfigMap/Key Vault secret mount -> verify `csi-secrets-store` provider pod logs in `kube-system`.
  2. Failing `livenessProbe` before app warm-up -> add a `startupProbe` with `failureThreshold: 30`.
  3. Read-only root filesystem write failure -> mount `emptyDir` on `/tmp` or `/var/run`.

## 2. ImagePullBackOff / ErrImagePull
- **Diagnostics:**
  ```bash
  kubectl describe pod <pod> -n <ns> | grep -A5 Events
  az aks check-acr --resource-group rg-aks-enterprise-prod --name aks-enterprise-prod-01 --acr acrenterpriseprod001.azurecr.io
  ```
- **Common Root Causes & Fix:**
  1. Kubelet managed identity missing `AcrPull` role -> verify `azurerm_role_assignment.aks_acr_pull`.
  2. Image tag typo or private ACR firewall blocking AKS egress IPs.

## 3. Pending Pods
- **Diagnostics:**
  ```bash
  kubectl describe pod <pod> -n <ns> | grep -A10 Conditions
  kubectl top nodes
  ```
- **Common Root Causes & Fix:**
  1. Insufficient CPU/Memory -> check Cluster Autoscaler logs (`kubectl logs -n kube-system deployment/cluster-autoscaler`) and `max_count`.
  2. PVC stuck in `Pending` -> verify CSI driver pods (`csi-azuredisk-node`, `csi-azurefile-node`) and availability zone alignment.
  3. Taints/Affinity mismatch -> check `nodeSelector` and `topologySpreadConstraints`.

## 4. OOMKilled (Exit Code 137)
- **Diagnostics:**
  ```bash
  kubectl get pod <pod> -n <ns> -o jsonpath='{.status.containerStatuses[0].lastState.terminated}'
  kubectl top pod <pod> -n <ns> --containers
  ```
- **Remediation:** Increase `resources.limits.memory`, align JVM `-XX:MaxRAMPercentage=75.0`, and review VPA recommendations (`kubectl describe vpa payments-api-vpa -n payments-prod`).

## 5. Node Maintenance (Cordon, Drain, Uncordon)
```bash
kubectl cordon <node-name>
kubectl drain <node-name> --ignore-daemonsets --delete-emptydir-data --grace-period=60
# Perform OS/kernel maintenance or VM replacement
kubectl uncordon <node-name>
```

## 6. Velero Cluster Disaster Recovery Drill
```bash
velero backup get
velero restore create --from-backup daily-prod-namespaces-backup-<timestamp> --include-namespaces payments-prod
velero restore describe <restore-name> --details
```
