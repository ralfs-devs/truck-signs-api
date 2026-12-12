# Testing & Quality Assurance

This document describes the quality assurance mechanisms of the Truck Signs API:
local linting and formatting tools, the Django test suite, and how they are wired
into the CI pipelines (see [README](../README.md#continuous-integration) for the
workflow overview).

## Local Tooling

All commands below are run from the project root. The Python source code lives
in the `src` directory.

### Code-Style Checker

For code style checks the project uses `flake8`. The configuration follows the
PEP 8 defaults with project-specific deviations (e.g. line length).

```bash
flake8 src
```

### Import Order

Imports are kept sorted consistently via `isort`. In CI it runs in check-only
mode; locally you can let it apply fixes:

```bash
isort --check-only src   # check (used in CI)
isort src                # apply fixes
```

### Formatter

The project uses `black` as code formatter. In CI it runs in check-only mode;
locally you can let it reformat the code base:

```bash
black --check .          # check (used in CI)
black .                  # apply formatting
```

## Django Test Suite

The tests are executed with the built-in Django test runner from the `src`
directory, using the development settings (SQLite, no external database):

```bash
cd src
MODE=dev python manage.py test
```

In CI the test job additionally sets a dedicated `SECRET_KEY` that contains no
real credentials. It runs only after the lint job has passed.

## CI Pipeline

The CI workflows live in `.github/workflows/` and are described in the
[README](../README.md#continuous-integration). In short:

- __Lint and Test Python Code Base:__ runs `flake8`, `black --check` and
  `isort --check-only`, followed by the Django test suite.
- __Build Application:__ builds and pushes the Docker image on tag pushes or
  manual dispatch.
- __Check open PR for feature branch:__ enforces the PR-first workflow for
  non-main branches.
