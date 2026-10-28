# Service Level Objectives (SLOs)

Target service: `orders-api` running on Azure Kubernetes Service (AKS), monitored with Dynatrace OneAgent and ActiveGate.

## SLO Summary

| Indicator (SLI) | Target (SLO) | Window | Error Budget | Alert Trigger |
| :--- | :--- | :--- | :--- | :--- |
| **Availability** (`2xx`/`3xx` ÷ total requests) | `99.9%` | 30 days | `43.2 min` / month | Burn rate > 14× (5m/1h) or > 6× (30m/6h) |
| **Latency** (`p95` response time) | `< 250 ms` | 30 days | `5%` slow requests | `p95 > 400 ms` for 5 consecutive min |
| **Error Rate** (`5xx` ÷ total requests) | `< 0.5%` | 7 days | `0.5%` of requests | `5xx > 2.0%` for 3 consecutive min |
| **Pod Readiness** (ready ÷ desired replicas) | `100%` | 24 hours | — | `ready < desired` for 5 consecutive min |

## Measurement Strategy in Dynatrace
- **Availability & Error Rate:** Captured automatically via OneAgent distributed tracing on the `orders-api` service entity.
- **Latency:** Service response time percentiles (`p50`, `p95`, `p99`) segmented by endpoint (`/health`, `/orders`).
- **Infrastructure Saturation:** AKS node CPU/memory pressure and pod restart counts ingested via ActiveGate + Kubernetes API.
- **Azure Control Plane:** AKS diagnostic logs and resource metrics forwarded to Log Analytics and pulled by the Dynatrace Azure integration.
