
# DevOps Intern Final Assessment

**An end-to-end DevOps project demonstrating Linux administration, shell scripting, Docker, CI/CD automation, container orchestration, service discovery, centralised log monitoring, and infrastructure metrics monitoring.**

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
- [NGINX Metrics Monitoring](#nginx-metrics-monitoring)
- [Project Screenshots](#project-screenshots)
- [Troubleshooting](#troubleshooting)
- [Known Limitations](#known-limitations)
- [Future Improvements](#future-improvements)
- [Conclusion](#conclusion)

---

## Project Overview

This project implements a simple NGINX web application and integrates multiple DevOps tools to demonstrate an end-to-end development and deployment workflow.

The application is containerised using Docker and deployed through HashiCorp Nomad. Consul provides service registration and health monitoring.

GitHub Actions automates shell script linting, Docker image building, application health testing, and publishing container images to GitHub Container Registry (GHCR).

For centralised log monitoring, Promtail collects application logs, Loki stores and indexes them, and Grafana provides a visual interface to explore the logs.

An additional metrics monitoring extension integrates NGINX Prometheus Exporter, Prometheus, and Grafana to collect and visualise NGINX performance metrics.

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

    J --> O[NGINX Status Endpoint]
    O --> P[NGINX Prometheus Exporter]
    P --> Q[Prometheus]
    Q --> N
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
| Metrics Exporting | NGINX Prometheus Exporter |
| Metrics Collection | Prometheus |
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
├── metrics/
│   ├── docker-compose.yml
│   ├── prometheus/
│   │   └── prometheus.yml
│   └── grafana/
│       └── dashboards/
│           └── nginx-dashboard.json
│
├── monitoring/
│   ├── docker-compose.yml
│   ├── loki/
│   │   └── loki-config.yml
│   ├── promtail/
│   │   └── promtail-config.yml
│   └── grafana/
│       └── provisioning/
│           └── dashboards/
│               └── dashboard.yml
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
http://<WSL-IP>:8080
```

Health endpoint:

```text
http://<WSL-IP>:8080/healthz
```

**Note:** Replace `<WSL-IP>` with the current IP address of your WSL instance. Run `hostname -I` inside Ubuntu to obtain it. The address may change after restarting WSL.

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

## NGINX Metrics Monitoring

An additional metrics monitoring extension integrates NGINX Prometheus Exporter, Prometheus, and Grafana to collect and visualise NGINX performance metrics.

### Metrics Architecture

```text
             NGINX Application
                    |
                    v
             /nginx_status
                    |
                    v
        NGINX Prometheus Exporter
                    |
                    v
                Prometheus
                    |
                    v
                 Grafana
                    |
                    v
         NGINX Monitoring Dashboard
```

### Component Responsibilities

| Component | Responsibility |
|---|---|
| NGINX stub_status | Exposes NGINX connection and request statistics |
| NGINX Prometheus Exporter | Collects NGINX status information and exposes Prometheus metrics |
| Prometheus | Scrapes and stores time-series metrics |
| Grafana | Visualises metrics through dashboards |

### NGINX Status Endpoint

The NGINX configuration in `app/nginx.conf` includes the `stub_status` module.

The status endpoint is:

```text
http://<WSL-IP>:8080/nginx_status
```

Replace `<WSL-IP>` with the current IP address of your WSL instance, obtained by running `hostname -I` inside Ubuntu.

The endpoint uses NGINX access-control rules to restrict access to permitted network ranges.

It exposes information such as:

- Active connections.
- Accepted connections.
- Handled connections.
- Total HTTP requests.
- Reading connections.
- Writing connections.
- Waiting connections.

### Prometheus Configuration

**File:** `metrics/prometheus/prometheus.yml`

Prometheus is configured with a 15-second scrape interval.

```yaml
global:
  scrape_interval: 15s
  evaluation_interval: 15s

scrape_configs:
  - job_name: nginx
    static_configs:
      - targets:
          - nginx-exporter:9113
```

The `nginx` job scrapes metrics from the NGINX Prometheus Exporter on port `9113`.

### Metrics Docker Compose Configuration

**File:** `metrics/docker-compose.yml`

The metrics Compose project contains two services:

| Service | Description |
|---|---|
| nginx-exporter | Collects metrics from the NGINX status endpoint |
| prometheus | Scrapes and stores exported metrics |

The exporter uses the following scrape URI:

```text
http://nginx-app:8080/nginx_status
```

Prometheus exposes its web interface on port `9090`, while the exporter exposes metrics on port `9113`.

Prometheus data is persisted using the `prometheus-data` Docker named volume.

### Docker Network Integration

The NGINX application is deployed using HashiCorp Nomad.

To allow the Nomad-managed NGINX container to communicate with the exporter, both containers use the Docker network `metrics_default`.

The Nomad Docker task uses the following network configuration:

```hcl
config {
  image = "devops-intern-final:local"
  ports = ["http"]

  network_mode    = "metrics_default"
  network_aliases = ["nginx-app"]
}
```

The `nginx-app` network alias allows the exporter to reach the NGINX container using its service name.

This configuration makes the network attachment persistent across Nomad redeployments.

**Important:** The `metrics_default` Docker network must exist before the Nomad NGINX application is deployed.

### Start the Metrics Stack
Follow these steps in order.

**1. Start the metrics Compose project first:**

```bash
docker compose -f metrics/docker-compose.yml up -d
```

This creates the `metrics_default` network and starts the exporter and Prometheus containers.

The exporter container can start before the NGINX application is available. Once the Nomad application joins the network, subsequent Prometheus scrapes should report `nginx_up 1`.

**2. Deploy or update the Nomad application:**

```bash
nomad job run nomad/app.nomad.hcl
```

**3. Verify that the NGINX container has joined the metrics network:**

```bash
docker network inspect metrics_default
```

### Verify NGINX Exporter

Check exporter metrics:

```bash
curl http://localhost:9113/metrics
```

Check NGINX availability:

```bash
curl -s http://localhost:9113/metrics | grep '^nginx_up'
```

Expected output:

```text
nginx_up 1
```

The value `1` indicates that the exporter can successfully scrape NGINX.

### Verify Prometheus

Open the Prometheus web interface:

```text
http://localhost:9090
```

Navigate to **Status → Targets**.

The NGINX exporter scrape target should show **UP**.

You can also verify the NGINX availability metric using the Prometheus query interface:

```promql
nginx_up
```

Expected value:

```text
1
```

### Grafana Prometheus Data Source

Grafana uses Prometheus as its metrics data source.

Configure the Prometheus data source with the following URL:

```text
http://prometheus:9090
```

Steps:

1. Open Grafana.
2. Navigate to **Connections → Data sources**.
3. Select **Add data source**.
4. Choose **Prometheus**.
5. Set the URL to `http://prometheus:9090`.
6. Click **Save & test**.

### NGINX Monitoring Dashboard

The Grafana dashboard is titled **NGINX Monitoring Dashboard**.

It contains six panels:

| Panel | Prometheus Query |
|---|---|
| NGINX Status | `nginx_up` |
| Active Connections | `nginx_connections_active` |
| Total HTTP Requests | `nginx_http_requests_total` |
| Reading Connections | `nginx_connections_reading` |
| Writing Connections | `nginx_connections_writing` |
| Waiting Connections | `nginx_connections_waiting` |

The dashboard JSON is stored in:

`metrics/grafana/dashboards/nginx-dashboard.json`

Grafana automatically loads the dashboard through file-based provisioning.

The provisioning configuration is stored in:

`monitoring/grafana/provisioning/dashboards/dashboard.yml`

The dashboard JSON and provisioning configuration are mounted into the Grafana container through `monitoring/docker-compose.yml`.

The dashboard is available under the **DevOps Monitoring** folder.

**Note:** The dashboard uses a Prometheus data source UID. If you deploy this project in another Grafana instance, ensure that the configured Prometheus data source UID matches the UID referenced in the dashboard JSON.

**NGINX Prometheus and Grafana Dashboard:**

![NGINX Metrics Dashboard](docs/screenshots/Prometheus-Grafana-metrics.png)

### Access Metrics Monitoring Interfaces

| Service | URL |
|---|---|
| NGINX Application | http://localhost:8080 |
| NGINX Status | http://<WSL-IP>:8080/nginx_status |
| NGINX Exporter | http://localhost:9113/metrics |
| Prometheus | http://localhost:9090 |
| Grafana | http://localhost:3000 |

### Metrics Stack Commands

```bash
# Start metrics services
docker compose -f metrics/docker-compose.yml up -d

# Validate metrics Compose configuration
docker compose -f metrics/docker-compose.yml config

# Check metrics containers
docker compose -f metrics/docker-compose.yml ps

# View exporter logs
docker logs nginx-exporter

# View Prometheus logs
docker logs prometheus

# Check NGINX metrics availability
curl -s http://localhost:9113/metrics | grep '^nginx_'

# Stop metrics services
docker compose -f metrics/docker-compose.yml down
```

Prometheus uses a Docker named volume to persist collected time-series data.

Grafana dashboard provisioning maintains the dashboard configuration in the project repository.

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

### Metrics Monitoring

**Prometheus and Grafana NGINX metrics dashboard**

![Prometheus and Grafana metrics dashboard](docs/screenshots/Prometheus-Grafana-metrics.png)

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

### NGINX exporter cannot reach the application

Check that the metrics network exists:

```bash
docker network inspect metrics_default
```

Verify the NGINX container is connected to the network:

```bash
docker ps
```

Inspect its network configuration:

```bash
docker inspect <nginx-container-id> --format '{{json .NetworkSettings.Networks}}'
```

Verify the exporter logs:

```bash
docker logs nginx-exporter
```

Check the NGINX status endpoint from the WSL host:

```bash
curl -i http://<WSL-IP>:8080/nginx_status
```

If the metrics network does not exist, start the metrics Compose project:

```bash
docker compose -f metrics/docker-compose.yml up -d
```

Then redeploy the Nomad application:

```bash
nomad job run nomad/app.nomad.hcl
```

### Prometheus target is DOWN

Check exporter metrics:

```bash
curl http://localhost:9113/metrics
```

Check Prometheus targets:

```text
http://localhost:9090/targets
```

Verify that:

- The exporter container is running.
- The NGINX application is running.
- Both containers are connected to `metrics_default`.
- The NGINX container has the `nginx-app` network alias.
- The exporter scrape URI points to `http://nginx-app:8080/nginx_status`.

### Grafana displays no metrics

Verify that the Prometheus data source URL is:

```text
http://prometheus:9090
```

Check that the Prometheus target is UP and the required metric queries return data.

---

## Known Limitations

- The project uses a single-node local Nomad and Consul configuration for demonstration purposes.
- Nomad bootstrap mode and disabled mTLS are intended only for this isolated learning environment, not production deployment.
- The WSL IP address can change after restarting WSL.
- Grafana uses default local development credentials unless changed.
- Promtail reached end of life in March 2026. Grafana Alloy is its recommended successor; Promtail is retained to meet the assessment requirements.
- The locally built Docker image reported approximately 73.7 MB in Docker disk usage, exceeding the assessment's 60 MB target. Image size optimisation remains an improvement area.
- The metrics extension uses a local Docker network to connect the Nomad-managed NGINX application with the exporter.
- The metrics monitoring extension is designed for local demonstration and is not configured for production-grade authentication or high availability.

---

## Future Improvements

- Migrate log collection from Promtail to Grafana Alloy.
- Introduce secure authentication and TLS.
- Implement multi-node orchestration.
- Add automated monitoring alerts.
- Optimise Docker image size.
- Provision Grafana data sources automatically.
- Expand the Grafana dashboard with additional application and infrastructure metrics.
- Introduce automated deployment and monitoring validation.

---

## Conclusion

This project brings together Linux administration, Bash scripting, Docker containerisation, GitHub Actions CI/CD, container image publishing, HashiCorp Nomad, Consul service discovery, and centralised log monitoring using Loki, Promtail, and Grafana.

The additional NGINX metrics monitoring extension integrates NGINX Prometheus Exporter, Prometheus, and Grafana to demonstrate application performance monitoring and visualisation.

It demonstrates an end-to-end DevOps workflow implemented in a local WSL environment.

---
