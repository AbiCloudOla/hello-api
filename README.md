# Hello API

A serverless HTTP API deployed on AWS using API Gateway (HTTP API) and Lambda, provisioned with Terraform.

## Architecture

```
Client ──► API Gateway (HTTP API) ──► Lambda (Python 3.12)
```

**Key design decisions:**

| Decision | Choice | Rationale |
|---|---|---|
| API Gateway type | HTTP API (v2) | Lower latency, ~70% cheaper than REST API, native Lambda proxy support |
| Lambda runtime | Python 3.12 | Zero dependencies, fast cold starts (~80ms), simple packaging |
| IaC tool | Terraform | Declarative, reproducible, widely adopted |
| CI/CD | GitHub Actions | Tight GitHub integration, free for public repos |
| Terraform state | S3 backend with versioning | Shared state for local and CI/CD, protected by bucket versioning |
| Deployment packaging | `archive_file` data source | Keeps Lambda zip in sync with source, no external build step |

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/install) >= 1.5
- [AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/install-cliv2.html) configured with appropriate credentials
- Python 3.12+ (for local testing)

## Quick Start

```bash
# Install dev dependencies
pip install -r requirements-dev.txt

# Run tests
make test

# Initialise and deploy
make init
make plan
make apply
```

## Project Structure

```
.
├── .github/workflows/     # CI/CD pipelines
│   ├── ci.yml             # PR validation: lint, test, terraform validate & plan
│   └── deploy.yml         # Main branch: test, then terraform apply
├── src/
│   └── handler.py         # Lambda function
├── tests/
│   └── test_handler.py    # Unit tests
├── terraform/
│   ├── api_gateway.tf     # HTTP API, integration, route, stage
│   ├── lambda.tf          # Lambda function, IAM role, CloudWatch log group
│   ├── outputs.tf         # API endpoint URL, function name & ARN
│   ├── providers.tf       # AWS provider with default tags
│   ├── variables.tf       # Input variables with validation
│   └── versions.tf        # Required Terraform & provider versions, S3 backend
├── Makefile               # Common tasks
├── pytest.ini             # Pytest configuration
└── requirements-dev.txt   # Dev dependencies (pytest, ruff)
```

## CI/CD

Two GitHub Actions workflows handle the pipeline:

- **CI** (`ci.yml`) — runs on pull requests to `main`:
  - Python linting and formatting checks (ruff)
  - Unit tests (pytest)
  - Terraform format check, init, validate, and plan

- **Deploy** (`deploy.yml`) — runs on push to `main`:
  - Runs unit tests as a gate
  - Applies Terraform changes to AWS

### Required GitHub Secrets

| Secret | Description |
|---|---|
| `AWS_ACCESS_KEY_ID` | AWS access key for deployment |
| `AWS_SECRET_ACCESS_KEY` | AWS secret key for deployment |

Secrets must be set on the **`dev` GitHub environment** (Settings → Environments → dev).

## Production Considerations

This is a minimal deployment suitable for demonstration. For production use, consider:

- **State locking**: Add a DynamoDB table for Terraform state locking to prevent concurrent modifications
- **OIDC authentication**: Replace static AWS credentials with GitHub OIDC federation
- **Custom domain**: Attach a custom domain via Route 53 and ACM certificate
- **Environments**: Promote through dev → staging → prod using Terraform workspaces or separate state files
- **Monitoring**: Add CloudWatch alarms for Lambda errors and API Gateway 5xx rates
- **WAF**: Attach AWS WAF to API Gateway for request filtering

## Cleanup

```bash
make destroy
```
