# Incident Response Playbooks

Each playbook maps directly to a Dynatrace Davis AI problem category and alerting rule configured in `terraform/dynatrace/alerting-profiles.tf`.

## Playbook 1: High HTTP 5xx Error Rate
- **Trigger:** `5xx` error rate > 2% for 3 consecutive minutes.
- **Severity:** `ERROR` / P2
- **Triage Steps:**
  1. Open the Dynatrace Problem card and review **Davis AI root-cause** and affected service calls.
  2. Check recent deployments in `demo-orders`:
     ```bash
     kubectl -n demo-orders rollout history deployment/orders-api
     kubectl -n demo-orders logs -l app=orders-api --tail=100
     ```
  3. Confirm whether errors correlate with the `SIMULATE_ERROR_RATE` flag or a bad image rollout.
- **Mitigation:**
  - Roll back the latest deployment if regression started post-deploy:
    ```bash
    kubectl -n demo-orders rollout undo deployment/orders-api
    ```
  - Clear any test fault-injection env var: `bash scripts/inject_fault.sh recover`.
- **Verification:** Confirm error rate drops below `0.5%` and Dynatrace closes the problem automatically.

## Playbook 2: Pod CrashLoopBackOff / Unready Replicas
- **Trigger:** Available pods < desired replicas for 5 minutes or > 3 restarts in 10 minutes.
- **Severity:** `AVAILABILITY` / P1
- **Triage Steps:**
  1. Inspect pod status and recent events:
     ```bash
     kubectl -n demo-orders get pods -o wide
     kubectl -n demo-orders describe pod -l app=orders-api
     kubectl -n demo-orders logs -l app=orders-api --previous
     ```
  2. Check for `OOMKilled` (exit code `137`), bad readiness probe, or missing config/secret.
- **Mitigation:**
  - Increase memory limits in `k8s/sample-app/deployment.yaml` if `OOMKilled`.
  - Revert bad configuration or roll back image version.
- **Verification:** All desired replicas remain `Running` and `1/1 Ready` for 10 consecutive minutes.

## Playbook 3: AKS Node Saturation (CPU / Memory Pressure)
- **Trigger:** Node CPU > 85% or memory > 85% for 10 consecutive minutes.
- **Severity:** `RESOURCE_CONTENTION` / P2
- **Triage Steps:**
  1. Review the Dynatrace **Golden Signals Dashboard** and AKS node metrics:
     ```bash
     kubectl top nodes
     kubectl top pods -A --sort-by=cpu | head -n 15
     ```
  2. Identify runaway pods or unscheduled pending workloads.
- **Mitigation:**
  - Scale out the AKS node pool temporarily or tighten pod CPU/memory limits.
  - Enable cluster autoscaler if sustained growth is expected.
- **Verification:** Node CPU/memory utilization stabilizes below `70%` and `p95` latency returns under `250 ms`.
