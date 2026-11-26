#!/bin/bash
set -e
kubectl delete storageclass local-path --ignore-not-found
echo "✅ Question 7 setup complete! Create StorageClass 'local-path' and mark it default."
