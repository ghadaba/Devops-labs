#!/usr/bin/env bash
set -euo pipefail

NS=tp-ingress

echo "1. Namespace:"
kubectl get namespace "$NS"

echo "2. Deployment and Pods:"
kubectl get deployment,pods -n "$NS" -o wide

echo "3. Service and endpoints:"
kubectl get service,endpoints -n "$NS"

echo "4. Ingress and controller class:"
kubectl get ingress -n "$NS"
kubectl get ingressclass nginx

echo "5. HTTP test through the Ingress controller:"
curl --fail --show-error --silent \
  -H 'Host: echo.lab.local' \
  http://127.0.0.1:8080/
