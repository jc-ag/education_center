#!/bin/bash

# Destroy script for AppGini Education Center Kubernetes deployment
# This script deletes all resources, images, and cleans up cache

set -e

echo "Starting destruction of AppGini Education Center..."

# Delete all Kubernetes resources defined in the manifest
echo "Deleting Kubernetes resources..."
kubectl delete -f k8s/appgini-educenter.yaml --ignore-not-found=true

# Wait a bit for resources to be deleted
echo "Waiting for resources to be deleted..."
sleep 10

# Delete the namespace explicitly to ensure cleanup
echo "Deleting namespace..."
kubectl delete namespace appgini --ignore-not-found=true

# Delete Docker images
echo "Deleting Docker images..."
docker rmi appgini-educenter:latest --force 2>/dev/null || echo "Image appgini-educenter:latest not found or already deleted"
docker rmi mysql:5.7 --force 2>/dev/null || echo "Image mysql:5.7 not found or already deleted"

# Clean up Docker cache and unused resources
echo "Cleaning up Docker cache..."
docker system prune -a -f

# Additional cleanup - remove any dangling resources
echo "Removing dangling Docker resources..."
docker volume prune -f
docker network prune -f

echo "Destruction complete! All resources, images, and cache have been cleaned up."