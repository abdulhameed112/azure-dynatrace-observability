# Azure Infrastructure Monitoring with Dynatrace

Infrastructure-as-Code observability blueprint for **Microsoft Azure (AKS)** using **Dynatrace** (OneAgent, ActiveGate, cloud integration, alerting profiles, and dashboards) codified via **Terraform**, **Kubernetes**, **Python**, and **GitHub Actions**.

## Architecture

```mermaid
flowchart LR
    subgraph Traffic["Load & Fault Simulation"]
        LOAD["scripts/simulate_load.py\n(Steady & Burst Traffic)"]
        FAULT["scripts/inject_fault.sh\n(Pod Restart / HTTP 500 / Latency)"]
    end

    subgraph Azure["Microsoft Azure (Terraform)"]
        VNET["VNet + Subnets + NSGs"]
        subgraph AKS["Azure Kubernetes Service (AKS)"]
            APP["Sample Microservice\n(orders-api)"]
            ONEAGENT["Dynatrace OneAgent\n(DaemonSet)"]
            ACTIVEGATE["Dynatrace ActiveGate\n(Kubernetes API Monitoring)"]
        end
        LAW["Log Analytics Workspace\n+ Diagnostic Settings"]
        MON_RBAC["Service Principal / Reader RBAC"]
    end

    subgraph Dynatrace["Dynatrace SaaS (Terraform Provider)"]
        DT_AZ["Azure Cloud Integration"]
        DT_ALERT["Alerting Profile &\nProblem Notifications"]
        DT_DASH["Golden Signals Dashboard"]
        DT_SLO["Availability & Latency SLOs"]
    end

    LOAD --> APP
    FAULT -.-> APP
    VNET --- AKS
    AKS --> LAW
    ONEAGENT --> DT_DASH
    ACTIVEGATE --> DT_AZ
    MON_RBAC --> DT_AZ
    DT_AZ --> DT_DASH
    DT_DASH --> DT_SLO
    DT_SLO --> DT_ALERT
```

## Components & Repository Layout

```text
azure-dynatrace-observability/
├── README.md
├── Makefile
├── docs/
│   ├── slo-definitions.md              # Availability, latency & error-rate SLOs
│   └── incident-playbooks.md           # Runbooks for top 3 AKS/Azure failure modes
├── terraform/
│   ├── versions.tf
│   ├── main.tf                         # Root module wiring Azure + Dynatrace
│   ├── variables.tf
│   ├── outputs.tf
│   ├── terraform.tfvars.example
│   ├── azure-infra/                    # VNet, NSGs, AKS, Log Analytics, Reader RBAC
│   └── dynatrace/                      # Azure integration, alerting profile, dashboard
├── k8s/
│   ├── dynatrace-operator/
│   │   └── dynakube.yaml               # DynaKube CR for OneAgent + ActiveGate
│   └── sample-app/
│       ├── namespace.yaml
│       ├── deployment.yaml             # Lightweight Python HTTP orders-api
│       ├── service.yaml
│       └── app.py                      # Reference source for the sample service
├── scripts/
│   ├── requirements.txt
│   ├── simulate_load.py                # Generates HTTP traffic & measures p95 latency
│   └── inject_fault.sh                 # Triggers pod crashes, 500 spikes, or latency
└── .github/workflows/
    └── ci.yml                          # terraform fmt/validate + YAML/Python checks
```

## Quick Start

### 1. Provision Azure AKS & Dynatrace configs with Terraform
Export your Dynatrace credentials (never commit tokens to Git):
```bash
export DYNATRACE_ENV_URL="https://YOUR_ENV_ID.live.dynatrace.com"
export DYNATRACE_API_TOKEN="dt0c01.XXXX"
```

Create your `terraform.tfvars`:
```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
# Fill in subscription_id, azure_tenant_id, azure_app_id, alert_email, etc.

terraform init
terraform plan
terraform apply
```

### 2. Deploy Dynatrace Operator & DynaKube on AKS
```bash
az aks get-credentials \
  --resource-group "$(terraform -chdir=terraform output -raw resource_group_name)" \
  --name "$(terraform -chdir=terraform output -raw aks_cluster_name)"

helm upgrade --install dynatrace-operator \
  oci://public.ecr.aws/dynatrace/dynatrace-operator \
  --create-namespace --namespace dynatrace --atomic

kubectl -n dynatrace create secret generic dynakube \
  --from-literal="apiToken=${DYNATRACE_API_TOKEN}" \
  --from-literal="dataIngestToken=${DYNATRACE_DATA_INGEST_TOKEN}"

# Update apiUrl in k8s/dynatrace-operator/dynakube.yaml before applying
kubectl apply -f k8s/dynatrace-operator/dynakube.yaml
```

### 3. Deploy the sample microservice
```bash
make k8s-deploy
kubectl -n demo-orders get pods,svc
```

### 4. Generate traffic & inject a controlled fault
```bash
pip install -r scripts/requirements.txt

# In terminal 1: steady load
python3 scripts/simulate_load.py --url http://<EXTERNAL_IP>/health --duration 120 --rps 5

# In terminal 2: simulate pod failure or HTTP 500 spike
bash scripts/inject_fault.sh pod-crash
bash scripts/inject_fault.sh error-spike
```

Capture screenshots from the Dynatrace UI (Service Flow, Davis AI Problem Card, and Golden Signals Dashboard) and add them under `docs/images/`.

### 5. Clean up
```bash
kubectl delete namespace demo-orders --ignore-not-found
terraform -chdir=terraform destroy
```

## Measured Results (Baseline Template)

| Metric | Baseline | Measured With Dynatrace |
| :--- | :--- | :--- |
| Azure resources monitored | Manual checks | AKS, VNet, Node Pools, Log Analytics |
| Mean Time to Detect (MTTD) | Reactive / user-reported | *Record time from `inject_fault.sh` to alert* |
| Alerting rules codified in Git | 0 | Alerting profile + email/webhook rule |
| Incident playbooks documented | 0 | 3 playbooks in `docs/incident-playbooks.md` |

## Author

**Abdul Hameed Ansari Mohammed** — Principal Site Reliability Engineer | Cloud DevOps Engineer  
[LinkedIn](https://www.linkedin.com/in/abdul-m-b46016134) · Atlanta, GA
