# Docker & Deployment

This guide contains all steps to run Truck Signs API as Docker containers.
Pick ONE of the two ways described in this guide and stick to it:

- [Running without Compose](#running-without-compose) — plain `docker run`
- [VM Deployment](#vm-deployment) — same approach, tailored for a remote VM

> [!WARNING]
> Both ways use identical container names (`db`, `backend`), volumes and network.
> Do NOT mix them on the same machine: starting the second stack will fail with
> name collisions (container/network/volume already in use).

For a quick start option see: [Quickstart with Docker Compose](../README.md#docker-containerization)

## Table of Contents

- [Docker & Deployment](#docker--deployment)
  - [Prerequisites](#prerequisites)
  - [Building the Image Manually](#building-the-image-manually)
  - [Running without Compose](#running-without-compose)
  - [Managing the Running Stack](#managing-the-running-stack)
  - [Volumes](#volumes)
  - [VM Deployment](#vm-deployment)

## Prerequisites

- [Docker Engine](https://docs.docker.com/engine/install/)
- [Docker Compose](https://docs.docker.com/compose/install/)
- [Git](https://git-scm.com/install/)

## Building the Image Manually

Docker Compose builds the image implicitly. To build it explicitly:

```bash
docker build -t truck-signs-api-backend .
```

The Dockerfile uses `python:3.12.16-slim` as base image and installs
only production requirements (`--no-cache-dir`). The application itself
lives in `/app/src` inside the image; port 8020 is exposed, gunicorn
listens internally on 8000.

## Running without Compose

Start the database and the backend as separate containers.

1.Clone the repository:

```bash
git clone git@github.com:ralfs-devs/truck-signs-api.git
cd truck-signs-api
```

2.Copy the env file template and fill in your values:

```bash
cp example.env .env
nano .env
```

Uncomment at least the lines for these keys
and fill it with values according to your needs:

| Key                   | Value                                               |
|-----------------------|-----------------------------------------------------|
| MODE                  |  prod (strongly recommended for production use)     |
| SECRET_KEY            | `<choose a strong Django secret key>`               |
| ALLOWED_HOSTS         |  localhost,127.0.0.1,`<your_vm_ip>`                 |
| DB_NAME               | `<choose a database name>`                          |
| DB_USER               | `<choose a db username>`                            |
| DB_PASSWORD           | `<choose a strong db password>`                     |
| DB_HOST               |  db                                                 |
| DJANGO_ADMIN_USER     | `<choose a Django username>`                        |
| DJANGO_ADMIN_EMAIL    | `<choose a Django email address>`                   |
| DJANGO_ADMIN_PASSWORD | `<choose a Django password>`                        |

> [!IMPORTANT]
> These environment variables are mandatory and the entrypoint will abort on failure.
> The backend container will not stay up if any of them is missing.
> Superuser values are applied on first container start only — later changes
> in `.env` are ignored; rotate credentials via Django admin instead.

-------------------------------------------------------------------

> [!WARNING]
> Never commit the `.env` file, real values, IP addresses or usernames
> to the repository.

3.Create the network and volumes:

```bash
docker network create tsa-network
docker volume create postgres_data
docker volume create media_data
```

4.Load the env file into your shell and start the PostgreSQL container.
The official PostgreSQL image expects `POSTGRES_*` variables, so the `DB_*`
values from `.env` are mapped explicitly (same mapping as in `docker-compose.yml`):

```bash
set -a; source .env; set +a

docker run -d --name db \
  --network tsa-network \
  -e POSTGRES_USER="$DB_USER" \
  -e POSTGRES_DB="$DB_NAME" \
  -e POSTGRES_PASSWORD="$DB_PASSWORD" \
  -v postgres_data:/var/lib/postgresql \
  --health-cmd "pg_isready" \
  --restart unless-stopped \
  postgres:18.7-alpine
```

5.Start the backend container:

```bash
docker run -d --name backend \
  --network tsa-network \
  --env-file .env \
  -p 8020:8000 \
  -v media_data:/app/src/mediafiles \
  --restart unless-stopped \
  truck-signs-api-backend
```

> [!INFO]
> The backend is now reachable at
> [http://localhost:8020/admin/](http://localhost:8020/admin/) (inside the VM)
> or
> `http://<your_vm_ip>:8020/admin/` (from outside).

## Managing the Running Stack

Stop both containers:

```bash
docker stop db backend
```

Restart both containers:

```bash
docker start db backend
```

> [!Note]
> Volumes persist across stopping, restarting and removing containers,
> so no data is lost.

## Volumes

Two named volumes persist data across container restarts:

|Volume          | Mount point                         | Purpose                      |
|----------------|-------------------------------------|------------------------------|
|`postgres_data` | `/var/lib/postgresql` (db)          | PostgreSQL data directory    |
|`media_data`    | `/app/src/mediafiles` (backend)     | Uploaded customer media files|

> [!Note]
> PostgreSQL 18 changed its data directory from `/var/lib/postgresql/data`
> to `/var/lib/postgresql`. Mounting the old path silently creates an empty
> database on upgrade.
>
> Removing containers with `docker compose down` keeps the volumes intact.
> Volumes are only removed with `docker compose down -v` or explicit
>`docker volume rm`.

## VM Deployment

Manual deployment on a remote VM via SSH (no CD pipeline by design).

1.Prepare the VM: user, Docker group membership and firewall rule
for port 8020 are set up once by the administrator.

2.Clone or update the repository as the deploy user:

```bash
git clone git@github.com:ralfs-devs/truck-signs-api.git
cd truck-signs-api
```

> [!TIP]
> If you want to update an existing repository on your VM, replace `git clone`
> with `git pull`.

3.Copy the env file template and fill in your values:

```bash
cp example.env .env
nano .env
```

Uncomment at least the lines for these keys
and fill it with values according to your needs:

| Key                   | Value                                               |
|-----------------------|-----------------------------------------------------|
| MODE                  |  prod (strongly recommended for production use)     |
| SECRET_KEY            | `<choose a strong Django secret key>`               |
| ALLOWED_HOSTS         |  localhost,127.0.0.1,`<your_vm_ip>`                 |
| DB_NAME               | `<choose a database name>`                          |
| DB_USER               | `<choose a db username>`                            |
| DB_PASSWORD           | `<choose a strong db password>`                     |
| DB_HOST               |  db                                                 |
| DJANGO_ADMIN_USER     | `<choose a Django username>`                        |
| DJANGO_ADMIN_EMAIL    | `<choose a Django email address>`                   |
| DJANGO_ADMIN_PASSWORD | `<choose a Django password>`                        |

> [!IMPORTANT]
> These environment variables are mandatory and the entrypoint will abort on failure.
> The backend container will not stay up if any of them is missing.
> Superuser values are applied on first container start only — later changes
> in `.env` are ignored; rotate credentials via Django admin instead.

-------------------------------------------------------------------

> [!WARNING]
> Never commit the `.env` file, real values, IP addresses or usernames
> to the repository.

4.Build the image and create the network and volumes:

```bash
docker build -t truck-signs-api-backend .

docker network create tsa-network
docker volume create postgres_data
docker volume create media_data
```

5.Load the env file into your shell and start the PostgreSQL container.
The official PostgreSQL image expects `POSTGRES_*` variables, so the `DB_*`
values from `.env` are mapped explicitly:

```bash
set -a; source .env; set +a

docker run -d --name db \
  --network tsa-network \
  -e POSTGRES_USER="$DB_USER" \
  -e POSTGRES_DB="$DB_NAME" \
  -e POSTGRES_PASSWORD="$DB_PASSWORD" \
  -v postgres_data:/var/lib/postgresql \
  --health-cmd "pg_isready" \
  --restart unless-stopped \
  postgres:18.7-alpine
```

6.Start the backend container:

```bash
docker run -d --name backend \
  --network tsa-network \
  --env-file .env \
  -p 8020:8000 \
  -v media_data:/app/src/mediafiles \
  --restart unless-stopped \
  truck-signs-api-backend
```

7.Verify the deployment:

- Backend reachable at `http://<your_vm_ip>:8020/admin`
- Data persists across container restarts (named volumes)
- Containers restart automatically after host reboot or crash (`--restart unless-stopped`)
