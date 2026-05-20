# education_center — Local Docker deployment

This workspace provides a Dockerized local deployment for the AppGini-based `education_center` app.

Quick start

1. Build and start the app and database:

```bash
docker compose up --build
```

2. The app will be available at: http://localhost:8080

Notes

- The Compose configuration uses `mysql:5.7` and a PHP `php:7.4-apache` image (as in the repository `Dockerfile`).
- The `init-db` service waits for MySQL and runs `updateDB.php` to create the schema automatically.
- Persistent data:
  - MySQL data is stored in the `db_data` volume.
  - Uploaded images are mounted from `./raw_app/education_center/images` (ensure this folder exists).

Environment variables (in `docker-compose.yml`)
- `MYSQL_ROOT_PASSWORD`, `MYSQL_DATABASE`, `MYSQL_USER`, `MYSQL_PASSWORD` — DB service
- `GENERATE_CONFIG`, `DB_SERVER`, `DB_USERNAME`, `DB_PASSWORD`, `DB_DATABASE`, `ADMIN_USERNAME`, `ADMIN_PASSWORD`, `ADMIN_EMAIL` — app service

Files changed / added
- `docker-compose.yml` — Compose setup for `app`, `db`, and `init-db`.
- `docker/php.ini` — small php config with sane defaults for uploads/memory.
- `docker/init-db.sh` — helper script to wait for DB and run `updateDB.php`.
- `docker-entrypoint.sh` — updated to ensure permissions for mounted volumes.

Next steps (optional)
- Provide a SQL dump instead of `updateDB.php` for faster, deterministic schema creation.
- Configure SMTP settings in the app admin to enable emails.
- Harden PHP settings and disable development features for production.
# AppGini Education Center (OTCM) — Kubernetes Local Deployment

This repository contains the **AppGini Online Training Center (OTCM)** PHP application and a Kubernetes manifest for running it locally (Minikube/Kind/etc).

---

## 📦 What’s Included

- `raw_app/education_center/` — the AppGini-generated PHP app (moved into `raw_app/`).
- `Dockerfile` — builds a PHP/Apache container image for the app.
- `docker-entrypoint.sh` — supports optional `config.php` generation via env vars.
- `k8s/appgini-educenter.yaml` — deploys:
  - a **MySQL (5.7)** deployment + PVC
  - the **PHP app deployment**
  - services (NodePort for web access)

---

## 🚀 Quick Start (Local Kubernetes)

### 1) Build the PHP image

From the repo root:

```bash
docker build -t appgini-educenter:latest .
```

If using a local cluster (kind/minikube), load it into the cluster:

```bash
# kind
kind load docker-image appgini-educenter:latest

# minikube
minikube image load appgini-educenter:latest
```

### 2) Apply the Kubernetes manifest

```bash
kubectl apply -f k8s/appgini-educenter.yaml
```

### 3) Access the app

#### Option A — NodePort (default)

To find `<node-ip>`, run:

```bash
kubectl get nodes -o wide
```

Look for the `INTERNAL-IP` or `EXTERNAL-IP` column.

Open in browser:

```
http://<node-ip>:30080
```

For local clusters, `<node-ip>` is usually `localhost`.

#### Option B — port-forward

```bash
kubectl -n appgini port-forward svc/appgini 8080:80
```

Then open:

```
http://localhost:8080
```

---

## 🚀 Quick Start (MicroK8s)

### 1) Build the PHP image

```bash
docker build -t appgini-educenter:latest .
```

### 2) Load the image into MicroK8s

```bash
docker save appgini-educenter:latest -o appgini-image.tar
microk8s ctr image import appgini-image.tar
```

### 3) Apply the Kubernetes manifest

```bash
kubectl apply -f k8s/appgini-educenter.yaml
```

### 4) Access the app

#### Option A — NodePort (default)

To find `<node-ip>`, run:

```bash
kubectl get nodes -o wide
```

Look for the `INTERNAL-IP` or `EXTERNAL-IP` column.

Open in browser:

```
http://<node-ip>:30080
```

For MicroK8s, `<node-ip>` is usually `localhost` or your machine's IP.

#### Option B — port-forward

```bash
kubectl -n appgini port-forward svc/appgini 8080:80
```

Then open:

```
http://localhost:8080
```

---

## 🧩 Configuration

### DB credentials

The manifest provides Kubernetes Secrets for:

- `mysql-user`
- `mysql-password`
- `mysql-database`

These are injected into the PHP container as env vars used by the app.

### App setup (config.php)

The app normally requires a `config.php` file that contains database credentials.

#### Option 1 (recommended): use the built-in setup wizard

1. Open the app in your browser.
2. Follow the on-screen setup flow.
3. When prompted for database details, use:
   - **MySQL server (host):** `mysql`
   - **Database name:** `appgini`
   - **MySQL Username:** `appgini`
   - **MySQL password:** `appgini`
4. The app will create `config.php` and initialize the database.

#### Option 2: auto-generate `config.php` (optional)

If you want the container to auto-generate `config.php` at startup, set the env var:

```yaml
- name: GENERATE_CONFIG
  value: "1"
```

Then rebuild/redeploy the app.

---

## � Teardown and Cleanup

To destroy all resources, delete deployments, remove images, and clean up cache, run the automated destroy script:

```bash
./destroy.sh
```

This script will:
- Delete all Kubernetes resources (deployments, services, PVC, secrets, namespace)
- Remove Docker images (`appgini-educenter:latest` and `mysql:5.7`)
- Clean up Docker cache and dangling resources

For manual cleanup:

```bash
# Delete Kubernetes resources
kubectl delete -f k8s/appgini-educenter.yaml

# Delete namespace
kubectl delete namespace appgini

# Remove images
docker rmi appgini-educenter:latest mysql:5.7

# Clean cache
docker system prune -a
```

---

## 🧩 Troubleshooting

- If the app cannot connect to MySQL, check `kubectl -n appgini logs deploy/appgini` and `kubectl -n appgini logs deploy/mysql`.
- If you hit permission issues writing `config.php`, ensure the container has write access to `/var/www/html` (the entrypoint script already sets ownership to `www-data`).
