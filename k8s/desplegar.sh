#!/usr/bin/env bash
set -e

echo "=== 1. Iniciando Minikube ==="
minikube start

echo "=== 2. Construyendo imagenes Docker (Backend y Frontend) ==="
docker build -f k8s/docker/Dockerfile.backend -t club-leon-backend:latest .
docker build -f k8s/docker/Dockerfile.frontend -t club-leon-frontend:latest .

echo "=== 3. Cargando imagenes en Minikube ==="
minikube image load club-leon-backend:latest
minikube image load club-leon-frontend:latest

echo "=== 4. Desplegando en Kubernetes (namespace club-leon) ==="
kubectl apply -f k8s/

echo "=== 5. Esperando a que MySQL, Backend y Frontend esten listos ==="
kubectl rollout status deployment/mysql -n club-leon --timeout=180s
kubectl rollout status deployment/backend -n club-leon --timeout=180s
kubectl rollout status deployment/frontend -n club-leon --timeout=180s

echo "=== 6. Estado actual del cluster ==="
kubectl get all,pvc,cm,secret -n club-leon

echo ""
echo "LISTO! Abriendo la app en http://localhost:8080 (Ctrl+C para cerrar el tunel)"
kubectl port-forward -n club-leon svc/frontend-service 8080:80
