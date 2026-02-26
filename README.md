# Hello API

Simple serverless HTTP API on AWS. Uses API Gateway (HTTP API) to front a Python Lambda function, all provisioned with Terraform.

## Architecture

```
Client -> API Gateway (HTTP API) -> Lambda (Python 3.12)
```

I went with HTTP API (v2) rather than REST API (v1) because it's cheaper, has lower latency, and the extra features of REST API (request validation, usage plans, etc.) aren't needed here. Python was a natural choice for the Lambda runtime since the handler has zero external dependencies, which keeps the deployment package small and cold starts fast.

Terraform state lives in an S3 bucket with versioning enabled so that both local runs and CI/CD share the same state.

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/install) >= 1.5
- [AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/install-cliv2.html) configured with appropriate credentials
- Python 3.12+ (for local testing)

## Quick Start

```bash
pip install -r requirements-dev.txt

make test
make init
make plan
make apply
```

## Project Structure

```
.
├── .github/workflows/
│   ├── ci.yml              # Runs on PRs: lint, test, tf validate & plan
│   └── deploy.yml          # Runs on push to main: test then tf apply
├── src/
│   └── handler.py          # Lambda function
├── tests/
│   └── test_handler.py     # Unit tests
├── terraform/
│   ├── api_gateway.tf      # HTTP API, integration, route, stage
│   ├── lambda.tf           # Lambda function, IAM role, log group
│   ├── outputs.tf
│   ├── providers.tf
│   ├── variables.tf
│   └── versions.tf         # Provider versions and S3 backend config
├── Makefile
├── pytest.ini
└── requirements-dev.txt
```

## CI/CD

There are two GitHub Actions workflows:

**CI** (`ci.yml`) runs on pull requests against `main`. It lints the Python code with ruff, runs pytest, and does a `terraform fmt -check`, `validate`, and `plan`.

**Deploy** (`deploy.yml`) runs when commits land on `main`. It gates on tests passing, then does `terraform apply`. It can also be triggered manually via `workflow_dispatch`.

Both workflows pull AWS credentials from GitHub environment secrets. These need to be configured under the `dev` environment in the repo settings (Settings > Environments > dev):

- `AWS_ACCESS_KEY_ID`
- `AWS_SECRET_ACCESS_KEY`

## What I'd add for production

- DynamoDB table for Terraform state locking (prevents concurrent applies)
- GitHub OIDC federation instead of static AWS keys
- Custom domain with Route 53 and an ACM cert
- CloudWatch alarms on Lambda errors and API Gateway 5xx rates
- Separate state files or workspaces per environment (dev/staging/prod)

## Cleanup

```bash
make destroy
```
