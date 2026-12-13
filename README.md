<div align="center">

# Enterprise Kubernetes & AKS Platform Engineering

[![Azure AKS](https://img.shields.io/badge/Azure-AKS_1.30-0078D4?style=for-the-badge&logo=microsoftazure&logoColor=white)](https://azure.microsoft.com/en-us/products/kubernetes-service)
[![Kubernetes](https://img.shields.io/badge/Kubernetes-Production_Hardened-326CE5?style=for-the-badge&logo=kubernetes&logoColor=white)](https://kubernetes.io/)
[![Terraform](https://img.shields.io/badge/Terraform-IaC_Modular-7B42BC?style=for-the-badge&logo=terraform&logoColor=white)](https://www.terraform.io/)
[![Helm](https://img.shields.io/badge/Helm-v3_Charts-0F1689?style=for-the-badge&logo=helm&logoColor=white)](https://helm.sh/)
[![Velero](https://img.shields.io/badge/Velero-Backup_%26_DR-009688?style=for-the-badge)](https://velero.io/)

**Production-grade Azure Kubernetes Service (AKS) platform architecture featuring Terraform IaC, System/User Node Pools, Azure CNI Overlay + Calico Network Policies, AGIC & NGINX Ingress, Helm v3 Charts, HPA/VPA/Cluster Autoscaler, Azure Disk/Files CSI, Pod Security Standards, Velero DR, and SRE Troubleshooting Runbooks.**

</div>

---

## Architecture Overview

```mermaid
graph TD
    Client["External & Internal Clients"] -->|"HTTPS TLS 1.3"| AppGW["Azure Application Gateway WAF v2 (AGIC)"]
    AppGW -->|"Azure CNI Overlay"| Ingress["NGINX Ingress Controller"]
    Ingress -->|"NetworkPolicy Allow"| Deploy["Payments API Deployment (HPA + VPA + PDB)"]
    Deploy -->|"ReadWriteOnce CSI"| Disk["Azure Disk Premium ZRS (StatefulSet)"]
    Deploy -->|"ReadWriteMany CSI"| Files["Azure Files Premium (Audit Logs)"]
    Deploy -->|"Workload Identity"| AKV["Azure Key Vault Secrets CSI"]
    AKS["AKS Control Plane (Entra ID RBAC)"] -->|"AcrPull Managed Identity"| ACR["Azure Container Registry Premium"]
    AKS -->|"System Node Pool (Critical Addons)"| CoreDNS["CoreDNS + Calico + Metrics Server"]
    AKS -->|"User Node Pool (Autoscaler 3-15)"| Deploy
    Velero["Velero Backup & Snapshot"] -->|"Daily Schedule"| Blob["Azure Blob Backup Storage"]
```

---

## Key Platform Capabilities

| Domain | Implemented Components |
|---|---|
| **AKS & Node Pools** | Terraform IaC (`systempool` + `userpool`), Availability Zones `1,2,3`, Ephemeral OS disks, Cluster Autoscaler (`max_surge: 33%`) |
| **Workload Orchestration** | `Deployment` (zero-downtime `maxUnavailable: 0`), `StatefulSet` (volumeClaimTemplates), `DaemonSet` (Node Exporter), `PodDisruptionBudget` |
| **Advanced Networking** | Azure CNI Overlay, CoreDNS, Calico Default-Deny & Micro-segmented `NetworkPolicy`, AGIC WAF v2 + NGINX Ingress |
| **Packaging & Registry** | Reusable `enterprise-microservice` Helm v3 chart, Azure Container Registry (Premium, zone-redundant, Managed Identity `AcrPull`) |
| **Autoscaling** | `HorizontalPodAutoscaler` (`autoscaling/v2` CPU/Memory + stabilization windows), `VerticalPodAutoscaler`, Cluster Autoscaler |
| **Security & Governance** | Entra ID Azure RBAC, Pod Security Standards (`restricted`), non-root `SecurityContext`, `readOnlyRootFilesystem`, dropped Linux capabilities |
| **Storage & BCDR** | `disk.csi.azure.com` (`Premium_ZRS`), `file.csi.azure.com` (`ReadWriteMany`), Velero daily scheduled backups & snapshot restore drills |

---

## Repository Structure

```text
enterprise-aks-platform-engineering/
├── .gitignore
├── README.md
├── terraform/
│   ├── providers.tf                       # azurerm & azuread provider pins
│   ├── variables.tf                       # Cluster, SKU, networking & FinOps tag inputs
│   ├── main.tf                            # VNet, AGIC WAF v2, ACR Premium, AKS + Node Pools
│   ├── outputs.tf                         # Cluster name, OIDC issuer, ACR server, kubeconfig cmd
│   └── terraform.tfvars.example           # Sanitized environment variable template
├── kubernetes/
│   ├── base/
│   │   ├── namespaces-rbac.yaml           # Restricted PSS namespace, Workload Identity SA, RBAC
│   │   └── deployments-statefulset-daemonset.yaml  # Deployment, StatefulSet, DaemonSet, ConfigMap
│   ├── networking/
│   │   ├── network-policies.yaml          # Default-deny, CoreDNS & service-to-service policies
│   │   └── ingress-nginx-agic.yaml        # AGIC WAF & NGINX Ingress definitions
│   ├── autoscaling/
│   │   └── hpa-vpa.yaml                   # HPA v2, VPA & PodDisruptionBudget
│   └── storage/
│       └── storage-classes-pvc.yaml       # Azure Disk ZRS & Azure Files CSI StorageClasses
├── helm/
│   └── enterprise-microservice/           # Parameterized Helm v3 production chart
├── velero/
│   └── velero-backup-schedule.yaml        # Azure Blob BackupStorageLocation & daily schedule
├── scripts/
│   └── cluster-maintenance.sh             # Zero-downtime control-plane & nodepool upgrade script
└── runbooks/
    └── aks-troubleshooting-runbook.md     # CrashLoopBackOff, ImagePullBackOff, Pending, OOMKilled, DR
```

---

## Quick Start

```bash
# 1. Provision AKS Cluster, AGIC, VNet & ACR with Terraform
cd terraform
cp terraform.tfvars.example terraform.tfvars
terraform init && terraform plan && terraform apply

# 2. Fetch AKS Credentials (Entra ID RBAC)
az aks get-credentials --resource-group rg-aks-enterprise-prod --name aks-enterprise-prod-01

# 3. Apply Base Namespaces, RBAC, NetworkPolicies, Storage & Autoscaling
kubectl apply -f ../kubernetes/base/
kubectl apply -f ../kubernetes/networking/
kubectl apply -f ../kubernetes/storage/
kubectl apply -f ../kubernetes/autoscaling/

# 4. Deploy Microservice via Helm v3
helm upgrade --install payments-api ../helm/enterprise-microservice \
  --namespace payments-prod --create-namespace

# 5. Execute Zero-Downtime Cluster Upgrade
bash ../scripts/cluster-maintenance.sh rg-aks-enterprise-prod aks-enterprise-prod-01 1.30.5
```

---

## Author

**Kishan Maurya** — Senior DevSecOps & Azure Platform Engineer  
[LinkedIn](https://www.linkedin.com/in/kishan-devops) • [Email](mailto:Kishan.maurya4312@gmail.com)
