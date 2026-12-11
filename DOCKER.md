# Docker &amp; Deployment

This guide contains all steps to run Truck Signs API as Docker containers.
For a quick start option see: [Quickstart with Docker Compose](./README.md#docker)

## Table of Contents

- [Docker &amp; Deployment](#docker--deployment)
  - [Prerequisites](#prerequisites)
  - [Building the Image Manually](#building-the-image-manually)
  - [Running without Compose](#running-without-compose)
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

3.Create network and volumes:

```bash
docker network create tsa-network
docker volume create postgres_data
docker volume create media_data
```

4.Start the PostgreSQL container:

```bash
docker run -d --name tsa-db \
  --network tsa-network \
  --env-file .env \
  -e POSTGRES_USER -e POSTGRES_DB \
  -v postgres_data:/var/lib/postgresql \
  --health-cmd "pg_isready" \
  --restart unless-stopped \
  postgres:18.7-alpine
```

5.Start the backend container:

```bash
docker run -d --name tsa-backend \
  --network tsa-network \
  --env-file .env \
  -p 8020:8000 \
  -v media_data:/app/src/mediafiles \
  --restart unless-stopped \
  truck-signs-api-backend
```

The backend is now reachable at [localhost:8020/admin](http://localhost:8020/admin/).

## Volumes

Two named volumes persist data across container restarts:

|Volume          | Mount point                         | Purpose                      |
|----------------|-------------------------------------|------------------------------|
|`postgres_data` | `/var/lib/postgresql` (tsa-db)      | PostgreSQL data directory    |
|`media_data`    | `/app/src/mediafiles` (tsa-backend) | Uploaded customer media files|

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
# on updates: git pull instead of clone
```

3.Copy the env file template and fill in the values,
including `ALLOWED_HOSTS` with the VM IP address:

```bash
cp example.env .env
nano .env
```

> [!WARNING]
> Never commit the `.env` file, real values, IP addresses or usernames
> to the repository.

4.Build and start the stack:

```bash
docker compose up -d --build
```

5.Verify the deployment:

- Backend reachable at `http://<vm-ip>:8020/admin`
- Data persists across `docker compose down` / `up` (volumes survive)
- Containers restart automatically after host reboot or crash (`restart: unless-stopped`)
