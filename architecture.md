# Architecture

## Overview

```
                         ┌─────────────────────────────────────┐
                         │           GitHub                    │
                         │  push → Actions (test → build →     │
                         │          push ACR → deploy)         │
                         └──────────────────┬──────────────────┘
                                            │
                                            ▼
┌───────────────────────────────────────────────────────────────────────────┐
│                     Azure Resource Group                                  │
│                                                                           │
│  ┌─────────────────────────────────────────────────────────────────────┐  │
│  │                    Virtual Network (10.10.0.0/16)                   │  │
│  │                                                                     │  │
│  │   ┌──────────────────────────┐    ┌────────────────────────────┐   │  │
│  │   │  Subnet ACA (10.10.1/23) │    │  Subnet Private (10.10.3)  │   │  │
│  │   │  + NSG (80/443)          │    │  (reserved)                │   │  │
│  │   │                          │    │                            │   │  │
│  │   │  ┌────────────────────┐  │    └────────────────────────────┘   │  │
│  │   │  │ Container Apps Env │  │                                     │  │
│  │   │  │  ┌──────────────┐  │  │                                     │  │
│  │   │  │  │ Container App│  │  │                                     │  │
│  │   │  │  │  (FastAPI)   │  │  │                                     │  │
│  │   │  │  │  port 8000   │  │  │                                     │  │
│  │   │  │  └──────────────┘  │  │                                     │  │
│  │   │  └────────────────────┘  │                                     │  │
│  │   └──────────────────────────┘                                     │  │
│  └─────────────────────────────────────────────────────────────────────┘  │
│                                                                           │
│  ┌──────────────────────┐   ┌──────────────────────┐                     │
│  │ Azure Container      │   │ Log Analytics        │                     │
│  │ Registry (ACR)       │   │ Workspace            │                     │
│  │ images: api:latest   │   │ logs + metrics       │                     │
│  └──────────────────────┘   └──────────────────────┘                     │
│                                                                           │
│  Action Group (email alerts)                                              │
└───────────────────────────────────────────────────────────────────────────┘
```

## Flow

1. Developer pushes code to `main`
2. GitHub Actions runs tests (pytest)
3. On success: builds Docker image and pushes to Azure Container Registry
4. Updates Azure Container App with the new image
5. Traffic is served via public HTTPS endpoint of Container Apps
6. Logs and metrics go to Log Analytics

## Components

| Component              | Purpose                                      |
|------------------------|----------------------------------------------|
| Virtual Network + NSG  | Network isolation and security rules         |
| Azure Container Registry | Store Docker images securely               |
| Container Apps Env     | Managed serverless container platform        |
| Container App          | Runs the FastAPI application                 |
| Log Analytics          | Centralized logging and monitoring           |
| GitHub Actions         | CI/CD automation                             |

## Security

- Images stored in private ACR
- Container runs as non-root user
- NSG restricts inbound traffic to HTTP/HTTPS
- Secrets managed via GitHub Secrets + Azure service principal
- Multi-stage Docker build reduces attack surface
