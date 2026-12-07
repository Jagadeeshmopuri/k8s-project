#!/bin/bash
kubectl delete -f k8s/namespace/namespace.yaml --ignore-not-found
kubectl delete -f k8s/pv/pv.yaml --ignore-not-found
