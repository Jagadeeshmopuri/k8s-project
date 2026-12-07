#!/bin/bash
set -e
kubectl apply -f k8s/namespace/namespace.yaml
kubectl apply -f k8s/config/configmap.yaml
kubectl apply -f k8s/secret/secret.yaml
kubectl apply -f k8s/pv/pv.yaml
kubectl apply -f k8s/pvc/pvc.yaml
kubectl apply -f k8s/deployment/deployment.yaml
kubectl apply -f k8s/service/service.yaml
kubectl apply -f k8s/ingress/ingress.yaml
kubectl apply -f k8s/hpa/hpa.yaml
kubectl rollout status deployment/web-app-deployment -n web-app-ns
