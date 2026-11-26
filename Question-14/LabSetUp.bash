#!/bin/bash
set -e
kubectl create namespace cert-manager --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f https://github.com/cert-manager/cert-manager/releases/download/v1.14.0/cert-manager.crds.yaml
rm -f "$HOME/resources.yaml" "$HOME/subject.yaml"
echo "✅ Question 14 setup complete!"
