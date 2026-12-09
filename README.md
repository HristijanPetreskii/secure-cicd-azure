# Secure CI/CD Pipeline on Azure (DevSecOps demo)

A small Python API wrapped in a security-focused CI/CD pipeline and Azure infrastructure defined as code.
The application is intentionally tiny. The point of the project is the **pipeline and the controls around it**.

![CI](https://github.com/HristijanPetreskii/secure-cicd-azure/actions/workflows/ci.yml/badge.svg)

## What it demonstrates

| Area | Implementation |
|---|---|
| CI/CD | GitHub Actions, least-privilege `GITHUB_TOKEN` (`contents: read`) |
| SAST | Bandit on the Python code |
| Dependency scanning | pip-audit + Dependabot (pip, Docker, Actions, Terraform) |
| Secrets scanning | Gitleaks over the full git history |
| Container security | Non-root user, slim base image, healthcheck, Trivy scan (fails on HIGH/CRITICAL) |
| Infrastructure as Code | Terraform for Azure (Resource Group, Log Analytics, Key Vault, Container Apps) |
| IaC scanning | Checkov on the Terraform code, `terraform fmt` and `validate` |
| Secrets management | Azure Key Vault with RBAC, purge protection, deny-by-default network rules |
| Identity | Managed Identity for the app, no stored credentials |
| Observability | Container Apps logs flow into Log Analytics |

## Architecture

```
 Developer ── push / PR ──▶ GitHub Actions
                               │
        ┌──────────┬───────────┼────────────┬───────────────┐
        ▼          ▼           ▼            ▼               ▼
     pytest     Bandit     pip-audit     Gitleaks     Checkov + terraform validate
        └──────────┴─────┬─────┴────────────┘
                         ▼
                 docker build ──▶ Trivy scan (gate)
                         
 Terraform ──▶ Azure: Resource Group
                 ├─ Log Analytics Workspace
                 ├─ Key Vault (RBAC, purge protection)
                 └─ Container Apps Environment ─▶ Container App (Managed Identity ─▶ Key Vault Secrets User)
```

## Run locally

```bash
python -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt -r requirements-dev.txt
pytest -q
bandit -r app -ll
pip-audit -r requirements.txt

docker build -t secure-cicd-demo .
docker run --rm -p 8000:8000 secure-cicd-demo
curl http://localhost:8000/health
```

## Deploy the infrastructure

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars   # set your subscription_id
az login
terraform init
terraform plan
terraform apply
```

## Design decisions

- **Gates, not reports.** Bandit, pip-audit, Trivy and Checkov fail the build, so a problem blocks the merge instead of sitting in a report.
- **No long-lived secrets.** The app reads secrets from Key Vault through its Managed Identity. Gitleaks guards the repository itself.
- **Least privilege.** The workflow token is read-only, the container runs as a non-root user, and the Key Vault denies network access by default.
- **Everything is code.** The infrastructure can be recreated and reviewed like any other change.

## Possible next steps

- Deploy job using GitHub OIDC federation to Azure (no client secrets)
- Push the image to Azure Container Registry and sign it (cosign)
- Azure Policy and Defender for Cloud
- Alerts in Azure Monitor
