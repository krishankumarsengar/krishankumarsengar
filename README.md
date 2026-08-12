# CubeAPM Infrastructure

Infrastructure-as-code to self-host [CubeAPM](https://cubeapm.com) — an
observability platform for logs, metrics, and traces. This repository provides
ready-to-use Docker Compose stacks and a Kubernetes/Helm values example so you
can stand up CubeAPM for local evaluation or production.

## Layout

```
docker/
  single-node/     One CubeAPM node + MySQL (config & auth). Great for dev/demos.
  cluster/         Three CubeAPM nodes behind an nginx load balancer + MySQL.
kubernetes/
  helm/            Example values.yaml for the official CubeAPM Helm chart.
scripts/
  generate-session-key.sh   Generate the mandatory auth.key.session value.
  up.sh                     Convenience wrapper around `docker compose up`.
```

## Ports

CubeAPM exposes the following ports (published by the single node, or by the
nginx load balancer in the cluster stack):

| Port | Purpose                                            |
|------|----------------------------------------------------|
| 3125 | Web UI / API                                       |
| 3130 | APM ingest (Elastic / New Relic / Jaeger / Zipkin) |
| 4317 | OpenTelemetry OTLP gRPC                             |
| 4318 | OpenTelemetry OTLP HTTP                            |

## Prerequisites

- Docker Engine with Docker Compose v2 (**>= 2.23.1** to use the inline config;
  older versions can mount `config.properties` instead — see the notes in the
  compose files).
- A CubeAPM license `token`. CubeAPM will not start without it.

## Quick start (single node)

```bash
cd docker/single-node
cp .env.example .env

# Generate the mandatory session key and paste it into .env
../../scripts/generate-session-key.sh

# Edit .env: set CUBE_TOKEN, CUBE_AUTH_KEY_SESSION, MYSQL_ROOT_PASSWORD, etc.
docker compose up -d
```

Then open http://localhost:3125.

Alternatively, use the helper which validates `.env` for you:

```bash
./scripts/up.sh single-node
```

## Three-node cluster

```bash
cd docker/cluster
cp .env.example .env
../../scripts/generate-session-key.sh   # paste into .env
docker compose up -d
```

`cubeapm1` starts first and runs database migrations; `cubeapm2` and `cubeapm3`
wait for it to become healthy. Traffic is load balanced by nginx
(`nginx.conf`). In a real deployment, run each CubeAPM node on a separate host
and replace the bundled nginx with your platform load balancer.

## Kubernetes (Helm)

```bash
helm repo add cubeapm https://charts.cubeapm.com
helm repo update cubeapm

# Capture the full default values for your chart version to diff against:
helm show values cubeapm/cubeapm > kubernetes/helm/values.default.yaml

# Install / upgrade using the overrides in this repo:
helm upgrade --install cubeapm cubeapm/cubeapm -f kubernetes/helm/values.yaml
```

Edit `kubernetes/helm/values.yaml` to set your `token`, `auth.key.session`,
`base-url`, database URLs, storage size, and ingress. See the notes in that
file for handling secrets safely.

## Configuration

Every stack is driven by two mandatory CubeAPM parameters:

- `token` — your CubeAPM license token.
- `auth.key.session` — a 32-character hex key used to sign auth cookies.
  Generate one with `scripts/generate-session-key.sh`.

Common optional parameters (`base-url`, `auth.sys-admins`, `time-zone`,
`cluster.peers`, `database.url`, `auth.database.url`) are wired through the
`.env` files and Helm values. The full reference lives at
<https://docs.cubeapm.com/configure>.

Configuration precedence in CubeAPM is:
**command line > environment variables (`CUBE_` prefix) > config file > defaults.**

## Security notes

- The real `.env`, `config.properties`, and `values.default.yaml` files are
  git-ignored — never commit secrets.
- Change the default `MYSQL_ROOT_PASSWORD` before any non-local use.
- Use only `A-Za-z0-9.-_` characters in database passwords; other characters
  can break the connection DSN.
- For production, front CubeAPM with TLS and store secrets in a secret manager
  (Kubernetes Secret, sealed-secrets, external-secrets, etc.).

## References

- [Install CubeAPM](https://docs.cubeapm.com/install/install-cubeapm)
- [Docker](https://docs.cubeapm.com/install/docker)
- [Kubernetes](https://docs.cubeapm.com/install/kubernetes)
- [Configure CubeAPM](https://docs.cubeapm.com/configure)
