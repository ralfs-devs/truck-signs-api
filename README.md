# Truck Signs API

__Truck Signs API__ is the REST API backend for an online store
that sells pre-designed vinyl signs with customizable lettering lines for trucks.
It exposes product catalog, ordering, and customer-design upload endpoints via Django REST Framework
and ships with the Django admin panel for managing catalog data and media files.

> [!NOTE]
> Additional documentation:
>
> - [Docker and Deployment](docs/docker.md#docker--deployment)
> - [Testing & Quality Assurance](docs/testing.md)
> - [Admin Panel Screenshots](docs/admin_screens.md)

## Table of Contents

- [Truck Signs API](#truck-signs-api)
  - [Prerequisites](#prerequisites)
  - [Quickstart on local machine](#quickstart-on-local-machine)
  - [Docker (Containerization)](#docker-containerization)
  - [Usage](#usage)
    - [Settings](#settings)
    - [Models](#models)
    - [Brief Explanation of the Views](#brief-explanation-of-the-views)
    - [Deploy a Single Container without Compose](#deploy-a-single-container-without-compose)
  - [Continuous Integration](#continuous-integration)

## Prerequisites

- [Python 3.12.16](https://www.python.org/downloads/release/python-31216/)
- [Git](https://git-scm.com/install/)

## Quickstart on local machine

1. Clone the repo:

   ```bash
   git clone git@github.com:ralfs-devs/truck-signs-api.git
   cd truck-signs-api
   ```

2. Copy the content of the example.env file into a .env file:

   ```bash
   cp example.env .env
   ```

   and adjust it to your needs:

   ```bash
   nano .env
   ```

   > [!NOTE]
   > For local development uncomment MODE=dev and DEBUG_ENABLED=True in .env.

3. Create virtual environment:

   ```bash
   python -m venv .venv
   ```

4. Activate the virtual environment:

   Unix-like OS (Linux / macOS):

   ```bash
   source .venv/bin/activate
   ```

   Windows (Git Bash):

   ```bash
   source .venv/Scripts/activate
   ```

   Windows (PowerShell):

   ```powershell
   . .venv\Scripts\Activate.ps1
   ```

5. Install requirements:

   ```bash
   pip install -r requirements.txt
   ```

6. Migrate database:

   ```bash
   python src/manage.py makemigrations
   python src/manage.py migrate
   ```

7. Collect static files:

   ```bash
   python src/manage.py collectstatic
   ```

8. Start the Python Development Server:

   ```bash
   python src/manage.py runserver
   ```

## Docker (Containerization)

The application can also be run fully containerized.
All Docker commands require a local clone of this repository:

```bash
git clone git@github.com:ralfs-devs/truck-signs-api.git
cd truck-signs-api
```

Quickstart with Docker Compose:

1. Copy `example.env` to `.env` and fill in the required values
   (never commit real values):

   ```bash
   cp example.env .env
   ```

2. Build the image and start the Stack:

   ```bash
   docker compose up -d --build
   ```

   > [!NOTE]
   > For detailed deployment instructions using Compose
   > see: [Docker & Deployment](docs/docker.md#deployment-with-compose)

## Usage

### Settings

The `settings.py` inside the `src/tsa_app` folder contains the different settings configuration for the application.

The `example.env` file in the project root contains an overview about configuration values that can be set for the app.

### Control Application Settings via Env-Variables

You can provide all configuration via a `.env` file in the project root.
Copy `example.env` to `.env`, fill in the required values (DB, SECRET_KEY, etc.), and keep this file out of version
 control to avoid leaking secrets.

### Database switch via MODE

- `MODE=prod` -> PostgreSQL, using `DB_NAME`, `DB_USER`, `DB_PASSWORD`, `DB_HOST`, `DB_PORT` from `.env`.
- `MODE` unset or `MODE=dev` -> SQLite at `src/db.sqlite3`; no DB env vars needed.

### Models

Most of the models do what can be inferred from their name. The following dots are notes about some of the models to make clearer their purpose:

- __Category Model:__ The category of the vinyls in the store. It contains the title of the category as well as the basic properties shared among products that belong to a same category. For example, _Truck Logo_ is a category for all vinyls that has a logo of a truck plus some lines of letterings (note that the vinyls are instances of the model _Product_). Another category is _Fire Extinguisher_, that is for all vinyls that has a logo of a fire extinguisher.
- __Lettering Item Category:__ This is the category of the lettering, for example: _Company Name_, _VIM NUMBER_, ... Each has a different pricing.
- __Lettering Item Variations:__ This contains a foreign key to the __Lettering Item Category__ and the text added by the client.
- __Product Variation:__ This model has the original product as a foreign key, plus the lettering lines (instances of the __Lettering Item Variations__ model) added by the client.

### Brief Explanation of the Views

Most of the views are CBV imported from _rest_framework.generics_, and they allow the backend api to do the basic CRUD operations expected, and so they inherit from the _ListAPIView_, _CreateAPIView_, _RetrieveAPIView_, ..., and so on.

The behavior of some of the views had to be modified to address functionalities such as creation of order and payment, as in this case, for example, both functionalities are implemented in the same view, and so a _GenericAPIView_ was the view from which it inherits. Another example of this is the _UploadCustomerImage_ View that takes the vinyl template uploaded by the clients and creates a new product based on it.

### Deploy a Single Container without Compose

For setups without Docker Compose the backend can also be run as a standalone
container. This requires an external PostgreSQL instance reachable at `DB_HOST`:

```bash
docker build -t truck-signs-api-backend .

docker run -d --name backend \
  -p 8020:8000 \
  --env-file .env \
  -e DB_HOST=<postgres_host> \
  truck-signs-api-backend
```

> [!NOTE]
> Replace `<postgres_host>` and provide all mandatory variables via .env
> (placeholders only, never real credentials).
> The full guide including the database container and VM deployment is
> documented in [Docker & Deployment](docs/docker.md#running-without-compose).

## Continuous Integration

The repository contains three GitHub Actions workflows (`.github/workflows/`),
all pinned to fixed action versions and running on `ubuntu-24.04`.

### Lint and Test Python Code Base

Runs on every push or pull request to `main` that touches Python files
or `requirements.txt`.

- __lint job:__ sets up Python 3.12.16 and runs `flake8`, `black --check`
  and `isort --check-only` to enforce code style and formatting.
- __test job:__ runs after a successful lint job with `MODE=dev` and a
  dedicated CI `SECRET_KEY` (no real credentials involved) and executes
  the Django test suite via `python manage.py test` from the `src`
  directory. The tests run against SQLite, so no database service is
  required.

### Build Application

Triggered by pushing a tag or manually via `workflow_dispatch`. Builds
the Docker image with Buildx/QEMU and pushes it to the GitHub Container
Registry (`ghcr.io/<owner>/<repo>:latest` plus a tag matching the pushed
tag name). Authentication uses the built-in `GITHUB_TOKEN`.

### Check open PR for feature branch

Runs on every push to a non-main branch and on newly opened pull
requests. Fails if the pushed branch does not have an open pull request,
enforcing the PR-first workflow.

For detailed information on linters, formatters and local test execution
see [testing.md](docs/testing.md).
