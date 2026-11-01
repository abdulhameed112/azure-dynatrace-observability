#!/usr/bin/env bash
set -euo pipefail

NAMESPACE="${NAMESPACE:-demo-orders}"
DEPLOYMENT="${DEPLOYMENT:-orders-api}"
ACTION="${1:-}"

case "${ACTION}" in
  error-spike)
    echo "[$(date -u +%FT%TZ)] Injecting 50% HTTP 500 error spike into ${NAMESPACE}/${DEPLOYMENT}..."
    kubectl -n "${NAMESPACE}" set env "deployment/${DEPLOYMENT}" SIMULATE_ERROR_RATE=0.50
    ;;
  high-latency)
    echo "[$(date -u +%FT%TZ)] Injecting 600ms latency into ${NAMESPACE}/${DEPLOYMENT}..."
    kubectl -n "${NAMESPACE}" set env "deployment/${DEPLOYMENT}" SIMULATE_LATENCY_MS=600
    ;;
  pod-crash)
    echo "[$(date -u +%FT%TZ)] Deleting one pod to trigger restart & availability alert..."
    POD="$(kubectl -n "${NAMESPACE}" get pods -l app=orders-api -o jsonpath='{.items[0].metadata.name}')"
    kubectl -n "${NAMESPACE}" delete pod "${POD}" --grace-period=0 --force
    ;;
  recover)
    echo "[$(date -u +%FT%TZ)] Clearing injected faults on ${NAMESPACE}/${DEPLOYMENT}..."
    kubectl -n "${NAMESPACE}" set env "deployment/${DEPLOYMENT}" SIMULATE_ERROR_RATE=0.0 SIMULATE_LATENCY_MS=0
    ;;
  *)
    echo "Usage: $0 {error-spike|high-latency|pod-crash|recover}"
    exit 1
    ;;
esac
