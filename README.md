
# DevOps Intern Final Assessment

**An end-to-end DevOps project demonstrating Linux administration, shell scripting, Docker, CI/CD automation, container orchestration, service discovery, and centralised log monitoring.**

[![DevOps CI Pipeline](https://github.com/VarshaNeelvani/devops-intern-final/actions/workflows/ci.yml/badge.svg)](https://github.com/VarshaNeelvani/devops-intern-final/actions/workflows/ci.yml)

---

## Table of Contents

- [Project Overview](#project-overview)
- [Architecture](#architecture)
- [Technologies Used](#technologies-used)
- [Repository Structure](#repository-structure)
- [Prerequisites](#prerequisites)
- [Linux Administration and Shell Scripting](#linux-administration-and-shell-scripting)
- [Docker Containerisation](#docker-containerisation)
- [CI/CD Pipeline](#cicd-pipeline)
- [Container Orchestration with Nomad](#container-orchestration-with-nomad)
- [Service Discovery with Consul](#service-discovery-with-consul)
- [Centralised Log Monitoring](#centralised-log-monitoring)
- [Project Screenshots](#project-screenshots)
- [Troubleshooting](#troubleshooting)
- [Known Limitations](#known-limitations)
- [Future Improvements](#future-improvements)

---

## Project Overview

This project implements a simple NGINX web application and integrates multiple DevOps tools to demonstrate an end-to-end development and deployment workflow.

The application is containerised using Docker and deployed through HashiCorp Nomad. Consul provides service registration and health monitoring.

GitHub Actions automates shell script linting, Docker image building, application health testing, and publishing container images to GitHub Container Registry (GHCR).

For centralised log monitoring, Promtail collects application logs, Loki stores and indexes them, and Grafana provides a visual interface to explore the logs.

The project is implemented in an Ubuntu environment running through WSL2 on Windows, with Docker Desktop providing container support.

## Architecture

```mermaid
flowchart TD
    A[Developer] --> B[GitHub Repository]
    B --> C[GitHub Actions]

    C --> D[ShellCheck]
    C --> E[Hadolint]
    C --> F[Docker Build and Test]
    C --> G[Publish Image to GHCR]

    G --> H[Docker Image]
    H --> I[HashiCorp Nomad]
    I --> J[NGINX Application]
    I --> K[Consul Service Registration]

    J --> L[Promtail]
    L --> M[Loki]
    M --> N[Grafana]
```

## Technologies Used

| Category | Technologies |
|---|---|
| Operating System | Ubuntu on WSL2 |
| Scripting | Bash |
| Web Server | NGINX |
| Containerisation | Docker, Docker Compose |
| CI/CD | GitHub Actions |
| Container Registry | GitHub Container Registry |
| Orchestration | HashiCorp Nomad |
| Service Discovery | HashiCorp Consul |
| Log Collection | Promtail |
| Log Aggregation | Grafana Loki |
| Visualisation | Grafana |
| Version Control | Git, GitHub |

## Repository Structure

```text
devops-intern-final/
│
├── .github/
│   └── workflows/
│       └── ci.yml
│
├── app/
│   ├── Dockerfile
│   ├── index.html
│   └── nginx.conf
│
├── consul/
│   └── consul.hcl
│
├── docs/
│   └── screenshots/
│
├── monitoring/
│   ├── docker-compose.yml
│   ├── loki/
│   │   └── loki-config.yml
│   └── promtail/
│       └── promtail-config.yml
│
├── nomad/
│   ├── app.nomad.hcl
│   └── nomad.hcl
│
├── scripts/
│   ├── sysinfo.sh
│   └── healthcheck.sh
│
└── README.md
```

## Prerequisites

The following tools are required:

- Ubuntu Linux or WSL2
- Git
- Docker Desktop with WSL integration enabled
- Docker Compose
- HashiCorp Nomad
- HashiCorp Consul
- cURL
- ShellCheck

Verify Docker and Docker Compose:

```bash
docker --version
docker compose version
```

Verify Nomad and Consul:

```bash
nomad version
consul version
```

---

## Linux Administration and Shell Scripting

Two Bash scripts were developed to demonstrate Linux system administration and application health monitoring.

### 1. System Information Script

**File:** `scripts/sysinfo.sh`

Displays:

- Current username and effective UID.
- Hostname and kernel release.
- Current date and time.
- Disk usage.
- Memory usage.
- Docker daemon status.

Run:

```bash
./scripts/sysinfo.sh
```

The script displays system information in organised sections.

Example output structure:

```text
===== SYSTEM INFORMATION =====
Current User: [username]
Effective UID: [UID]

===== HOST INFORMATION =====
Hostname: [hostname]
Kernel Release: [kernel version]

===== DATE AND TIME =====
[Current date and time]

===== DISK USAGE =====
[Disk usage information]

===== MEMORY USAGE =====
[Memory usage information]

===== DOCKER STATUS =====
Docker daemon is running.
```

Actual values depend on the system where the script is executed.

### 2. Application Health Check Script

**File:** `scripts/healthcheck.sh`

Checks whether an application endpoint responds with HTTP status code `200`.

The default URL is:

```text
http://localhost:8080
```

Run using the default URL:

```bash
./scripts/healthcheck.sh
```

Check a specific endpoint:

```bash
./scripts/healthcheck.sh http://localhost:8080/healthz
```

Successful response:

```text
Health check passed: http://localhost:8080/healthz returned HTTP 200.
```

Example failure response:

```text
Health check failed: http://localhost:8080/invalid returned HTTP 404.
```

### Script Validation

Both scripts:

- Use the Bash shebang.
- Enable strict error handling with `set -euo pipefail`.
- Have executable permissions.
- Have been validated using ShellCheck.

---

## Docker Containerisation

The application is containerised using Docker and served through NGINX.

### Dockerfile Features

- Uses the official NGINX Alpine image.
- Configures NGINX to listen on port `8080`.
- Runs NGINX as a non-root user.
- Provides a `/healthz` endpoint.
- Includes a Docker `HEALTHCHECK`.
- Supports build identification through the `BUILD_SHA` build argument.

### Build the Docker Image

Run from the repository root:

```bash
docker build \
  --build-arg BUILD_SHA=local \
  -t devops-intern-final:local \
  ./app
```

### Run the Container

```bash
docker run -d \
  --name devops-nginx \
  -p 8080:8080 \
  devops-intern-final:local
```

### Verify the Application

Open the application:

```text
http://localhost:8080
```

Check the health endpoint:

```bash
curl -i http://localhost:8080/healthz
```

Expected response:

```text
HTTP/1.1 200 OK

healthy
```

### Useful Docker Commands

```bash
# List running containers
docker ps

# List Docker images
docker images

# View container logs
docker logs devops-nginx

# Check container health
docker inspect --format='{{.State.Health.Status}}' devops-nginx

# Stop the container
docker stop devops-nginx

# Remove the container
docker rm devops-nginx
```

---

## CI/CD Pipeline

GitHub Actions automates the project's validation, image building, testing, and publishing process.

**Workflow file:** `.github/workflows/ci.yml`

### Pipeline Stages

| Stage | Description |
|---|---|
| Lint | Runs ShellCheck and Hadolint |
| Build | Builds the Docker image using the commit SHA |
| Test | Starts the container and verifies application health |
| Publish | Publishes the image to GitHub Container Registry |

### Workflow Triggers

The pipeline runs on:

- Pushes to the `main` branch.
- Pull requests targeting the `main` branch.

### Container Image Publishing

After successful validation on a push to `main`, the workflow publishes the Docker image to GHCR.

**Image name:**

```text
ghcr.io/varshaneelvani/devops-intern-final
```

Published tags include:

- `latest`
- The Git commit SHA

### Pull the Published Image

```bash
docker pull ghcr.io/varshaneelvani/devops-intern-final:latest
```

### Run the Published Image

```bash
docker run -d \
  --name devops-ghcr \
  -p 8080:8080 \
  ghcr.io/varshaneelvani/devops-intern-final:latest
```

The workflow uses `GITHUB_TOKEN` with package write permissions for publishing images.

---

## Container Orchestration with Nomad

HashiCorp Nomad is used to deploy and manage the NGINX application.

**Configuration files:**

- `nomad/nomad.hcl`
- `nomad/app.nomad.hcl`

The application job defines:

- A service-type job.
- One application allocation.
- Docker as the task driver.
- Static port `8080`.
- CPU and memory resource allocations.
- An HTTP health check using `/healthz`.

### Start Consul

Open a terminal in the project root:

```bash
consul agent -config-file=consul/consul.hcl
```

Keep this terminal running.

### Start Nomad

Open another terminal:

```bash
nomad agent -config=nomad/nomad.hcl
```

Keep this terminal running.

### Validate the Configuration

```bash
nomad config validate nomad/nomad.hcl
```

Validate the application job:

```bash
nomad job validate nomad/app.nomad.hcl
```

### Deploy the Application

```bash
nomad job run nomad/app.nomad.hcl
```

### Verify Deployment

```bash
nomad job status devops-intern-final
```

Check Nomad nodes:

```bash
nomad node status
```

Check server members:

```bash
nomad server members
```

### Access the Application

In the Windows browser, access:

```text
http://172.19.166.41:8080
```

Health endpoint:

```text
http://172.19.166.41:8080/healthz
```

**Note:** The WSL IP address shown above is the address used during this implementation. It may change after restarting WSL.

---

## Service Discovery with Consul

HashiCorp Consul provides service registration and health monitoring.

The Nomad application service is registered with Consul.

### List Registered Services

```bash
consul catalog services
```

### Check Application Health

```bash
curl -s "http://127.0.0.1:8500/v1/health/service/devops-intern-final?pretty"
```

The application health check uses:

```text
/healthz
```

A passing health check indicates that the application is responding successfully.

### Consul UI

Access the Consul UI locally:

```text
http://localhost:8500
```

---

## Centralised Log Monitoring

The monitoring stack uses Promtail, Grafana Loki, and Grafana to collect, store, and explore application logs.

### Monitoring Architecture

```text
NGINX Application
       |
       v
    Promtail
       |
       v
      Loki
       |
       v
    Grafana
```

### Component Responsibilities

| Component | Responsibility |
|---|---|
| Promtail | Collects NGINX logs from Nomad allocation log files |
| Loki | Stores and indexes application logs |
| Grafana | Provides log exploration and visualisation |

### Start the Monitoring Stack

From the repository root:

```bash
docker compose -f monitoring/docker-compose.yml up -d
```

### Verify Running Services

```bash
docker compose -f monitoring/docker-compose.yml ps
```

### Check Loki Readiness

```bash
curl -i http://localhost:3100/ready
```

Expected response:

```text
HTTP/1.1 200 OK

ready
```

### Access Grafana

Open:

```text
http://localhost:3000
```

Local development credentials:

```text
Username: admin
Password: admin
```

Change the default password if prompted. These credentials are for the local demonstration environment only.

### Configure Loki as a Grafana Data Source

1. Open Grafana.
2. Navigate to **Connections → Data sources**.
3. Select **Add data source**.
4. Choose **Loki**.
5. Set the URL to:

```text
http://loki:3100
```

6. Click **Save & test**.

### Explore Application Logs

Open **Explore** in Grafana and select Loki.

Retrieve application logs using:

```logql
{job="nomad-nginx"}
```

Filter logs containing GET requests:

```logql
{job="nomad-nginx"} |= "GET"
```

### Monitoring Commands

```bash
# Check monitoring containers
docker compose -f monitoring/docker-compose.yml ps

# View all monitoring logs
docker compose -f monitoring/docker-compose.yml logs

# View Promtail logs
docker compose -f monitoring/docker-compose.yml logs promtail

# View Loki logs
docker compose -f monitoring/docker-compose.yml logs loki

# Stop the monitoring stack
docker compose -f monitoring/docker-compose.yml down
```

Docker named volumes are used to persist Loki data, Promtail positions, and Grafana data.

---

## Project Screenshots

The following screenshots demonstrate the implementation.

### Application and Docker

**NGINX application running in the browser**

![Application browser](docs/screenshots/03-application-browser.png)

**Docker container**

![Docker container](docs/screenshots/04-docker-container.png)

**Docker image and health check**

![Docker image and health check](docs/screenshots/05-docker-image-and-docker-healthcheck.png)

### Linux Administration

**System information script**

![System information script](docs/screenshots/sysinfo-sh.png)

**Application health check script**

![Health check script](docs/screenshots/healthcheck-sh.png)

### Nomad and Consul

**Consul UI**

![Consul UI](docs/screenshots/06-consul-ui.png)

**Nomad deployment**

![Nomad deployment](docs/screenshots/07-nomad-deployment_1.png)

**Nomad job status**

![Nomad job status](docs/screenshots/nomad-job-status.png)

### Log Monitoring

**Grafana displaying NGINX application logs**

![Grafana logs](docs/screenshots/08-grafana-logs.png)

---

## Troubleshooting

### Docker daemon unavailable

Make sure Docker Desktop is running and WSL integration is enabled.

Verify:

```bash
docker info
```

### Application is not accessible

Check running containers:

```bash
docker ps -a
```

View application logs:

```bash
docker logs devops-nginx
```

For a Nomad deployment, verify the job:

```bash
nomad job status devops-intern-final
```

### Loki is not ready

Check Loki logs:

```bash
docker compose -f monitoring/docker-compose.yml logs loki
```

Wait for Loki initialization and retry:

```bash
curl http://localhost:3100/ready
```

### Grafana displays no logs

Check Promtail logs:

```bash
docker compose -f monitoring/docker-compose.yml logs promtail
```

Verify that:

- The Nomad application is generating logs.
- The Promtail log path matches the Nomad allocation directory.
- Promtail can read the log files.
- Grafana is connected to Loki.
- The correct LogQL query is being used.

Example:

```logql
{job="nomad-nginx"}
```

---

## Known Limitations

- The project uses a single-node local Nomad and Consul configuration for demonstration purposes.
- Nomad bootstrap mode and disabled mTLS are intended only for this isolated learning environment, not production deployment.
- The WSL IP address can change after restarting WSL.
- Grafana uses default local development credentials unless changed.
- Promtail reached end of life in March 2026. Grafana Alloy is its recommended successor; Promtail is retained to meet the assessment requirements.
- The locally built Docker image reported approximately 73.7 MB in Docker disk usage, exceeding the assessment's 60 MB target. Image size optimisation remains an improvement area.

---

## Future Improvements

- Migrate log collection from Promtail to Grafana Alloy.
- Introduce secure authentication and TLS.
- Implement multi-node orchestration.
- Add automated monitoring alerts.
- Optimise Docker image size.
- Integrate additional application and infrastructure metrics.

---

## Conclusion

This project brings together Linux administration, Bash scripting, Docker containerisation, GitHub Actions CI/CD, container image publishing, HashiCorp Nomad, Consul service discovery, and centralised log monitoring using Loki, Promtail, and Grafana.

It demonstrates an end-to-end DevOps workflow implemented in a local WSL environment.

---






