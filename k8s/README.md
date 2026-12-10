# Despliegue en Kubernetes — Club Deportivo León Saltillo (SportAdmin)

Arquitectura de **3 capas** desplegada en Kubernetes dentro del namespace `club-leon`:

```text
Usuario (Navegador)
   │
   ▼  NodePort :30080 (o port-forward :8080)
┌────────────────────────────────────────┐
│  CAPA 1: FRONTEND (Nginx, 2 réplicas)  │  k8s/05-frontend.yaml
│  - Sirve HTML, CSS, JS                 │  Service: frontend-service (NodePort)
│  - Proxy inverso *.php ────────────┐   │
└────────────────────────────────────┼───┘
                                     ▼  ClusterIP :80
┌────────────────────────────────────────┐
│  CAPA 2: BACKEND (PHP 8.2 + Apache)    │  k8s/04-backend.yaml
│  - APIs PHP en /Backend/*              │  Service: backend-service (ClusterIP)
│  - PDO MySQL + healthcheck /health.php │
└────────────────────────────────────┬───┘
                                     ▼  ClusterIP :3306
┌────────────────────────────────────────┐
│  CAPA 3: BASE DE DATOS (MySQL 8.0)     │  k8s/03-mysql.yaml
│  - PVC persistente (mysql-pvc, 1Gi)    │  Service: mysql-service (ClusterIP)
│  - Inicialización automática init.sql  │  ConfigMap: mysql-init-sql
└────────────────────────────────────────┘
```

## Estructura de archivos

| Archivo | Descripción |
| :--- | :--- |
| `k8s/docker/Dockerfile.frontend` | Imagen Nginx con el Frontend estático y vistas HTML |
| `k8s/docker/nginx.conf` | Configuración de Nginx (estáticos + proxy de `*.php` al `backend-service`) |
| `k8s/docker/Dockerfile.backend` | Imagen PHP 8.2 + Apache con `pdo_mysql`, `conexion.php`, `Backend/` y `/health.php` |
| `k8s/00-namespace.yaml` | Namespace `club-leon` |
| `k8s/01-configmap-secret.yaml` | Variables de entorno (`ConfigMap`) y credenciales (`Secret`) |
| `k8s/02-mysql-init-configmap.yaml` | Script `init.sql` empaquetado como `ConfigMap` |
| `k8s/03-mysql.yaml` | PVC, Deployment y Service ClusterIP de MySQL 8.0 |
| `k8s/04-backend.yaml` | Deployment y Service ClusterIP del Backend PHP |
| `k8s/05-frontend.yaml` | Deployment (2 réplicas) y Service NodePort (`30080`) del Frontend |

## Comandos para levantar en Minikube (desde WSL Ubuntu)

1. **Iniciar Minikube:**
   ```bash
   minikube start
   ```

2. **Construir las imágenes de Frontend y Backend y cargarlas en Minikube:**
   ```bash
   docker build -f k8s/docker/Dockerfile.backend -t club-leon-backend:latest .
   docker build -f k8s/docker/Dockerfile.frontend -t club-leon-frontend:latest .
   minikube image load club-leon-backend:latest
   minikube image load club-leon-frontend:latest
   ```

3. **Aplicar todos los manifiestos:**
   ```bash
   kubectl apply -f k8s/
   ```

4. **Verificar que los 3 servicios estén arriba:**
   ```bash
   kubectl get all,pvc -n club-leon
   ```

5. **Abrir la aplicación en el navegador (Windows/WSL):**
   ```bash
   kubectl port-forward -n club-leon svc/frontend-service 8080:80
   ```
   Luego abre `http://localhost:8080` en tu navegador (o usa `minikube service frontend-service -n club-leon --url`).
