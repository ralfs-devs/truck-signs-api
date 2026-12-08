# Truck Signs API

__Truck Signs API__ is the REST API backend for an online store
that sells pre-designed vinyl signs with customizable lettering lines for trucks.
It exposes product catalog, ordering, and customer-design upload endpoints via Django REST Framework
and ships with the Django admin panel for managing catalog data and media files.

## Table of Contents

- [Truck Signs API](#truck-signs-api)
  - [Table of Contents](#table-of-contents)
  - [Prerequisites](#prerequisites)
  - [Quickstart on local Machine](#quickstart-on-local-machine)
  - [Docker (Containerization)](#docker-containerization)
  - [Usage](#usage)
    - [Settings](#settings)
    - [Models](#models)
    - [Brief Explanation of the Views](#brief-explanation-of-the-views)
  - [Screenshots of the Django Backend Admin Panel](#screenshots-of-the-django-backend-admin-panel)
    - [Mobile View](#mobile-view)
    - [Desktop View](#desktop-view)

## Prerequisites

- [Python 3.12.16](https://www.python.org/downloads/release/python-31216/)
- [Git](https://git-scm.com/install/)

## Quickstart on local machine

1.Clone the repo:

```bash
git clone git@github.com:ralfs-devs/truck-signs-api.git
cd truck-signs-api
```

2.Copy the content of the example.env file into a .env file:

```bash
cp example.env .env
```

and adjust it to your needs:

```bash
nano .env
```

> [!TIP]
> For local development uncomment MODE=dev and DEBUG_ENABLED=True in .env.

3.Create virtual environment:

```bash
python -m venv .venv
```

4.Activate the virtual environment:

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

5.Install requirements:

```bash
pip install -r requirements.txt
```

6.Migrate database:

```bash
python src/manage.py makemigrations
python src/manage.py migrate
```

7.Collect static files:

```bash
python src/manage.py collectstatic
```

8.Start the Python Development Server:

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

1.Copy `example.env` to `.env` and fill in the required values
 (never commit real values):

```bash
cp example.env .env
```

2.Build the image and start the Stack:

```bash
docker compose up -d --build
```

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

## Screenshots of the Django Backend Admin Panel

### Mobile View

![alt text](./src/screenshots/Admin_Panel_View_Mobile.png)

![alt text](./src/screenshots/Admin_Panel_View_Mobile_2.png)

![alt text](./src/screenshots/Admin_Panel_View_Mobile_3.png)

### Desktop View

![alt text](./src/screenshots/Admin_Panel_View.png)

![alt text](./src/screenshots/Admin_Panel_View_2.png)

![alt text](./src/screenshots/Admin_Panel_View_3.png)
