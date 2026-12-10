# Derivatives Marketplace Infrastructure

Terraform/Terragrunt infrastructure for the Hashpower Derivatives Marketplace shared ECS cluster and perps subgraph monitor on AWS.

## Overview

Infrastructure as Code for the derivatives-marketplace repository, co-located with application code and CI/CD pipeline.

**Legacy services removed:** the legacy perps keeper and perps market maker ECS services (and their monitoring) have been removed from this directory. Unified cross-venue liquidation runs from [collateral-margin](https://github.com/hashpower-io/collateral-margin) (`svc-col-mar-keeper-*` on the shared `ecs-derivatives-marketplace-*` cluster), and the market maker is deployed from [hpdx-market-maker](https://github.com/hashpower-io/hpdx-market-maker) (ECS Fargate, ECR `hpdx-mm-<env>`). This directory keeps the shared ECS cluster, the GitHub Actions OIDC role, the legacy `perps-keeper-secrets-v3-<env>` and `perps-mktmkr-secrets-v1-<env>` secret containers, and the perps subgraph monitor.

## Architecture

- **Source**: GitHub repository (`hashpower-io/derivatives-marketplace`)
- **Registry**: GitHub Container Registry (GHCR)
- **IaC**: Terraform/Terragrunt
- **Deployment**: GitHub Actions with AWS OIDC
- **Secrets**: AWS Secrets Manager
- **Compute**: ECS Fargate
- **Networking**: Internal ALB, Route53

## Environments

| Environment | Directory | AWS Account | Network |
|-------------|-----------|-------------|---------|
| Development | `02-dev/` | titanio-dev | Arbitrum Sepolia |
| Production | `04-lmn/` | titanio-lmn | Arbitrum Mainnet |

## Quick Start

### Prerequisites

- Terraform >= 1.5
- Terragrunt >= 0.48
- AWS CLI with profiles: `titanio-dev`, `titanio-stg`, `titanio-lmn`

### Deploy Infrastructure

```bash
cd .bedrock/02-dev
terragrunt init
terragrunt plan
terragrunt apply
```

Create `secret.auto.tfvars` in each environment:
```hcl
ethereum_rpc_url   = "https://arb-sepolia.g.alchemy.com/v2/..."
```

## Infrastructure Components

### ECS Cluster
Shared Fargate cluster with Container Insights and CloudWatch logging.

### Secrets Management
AWS Secrets Manager secret containers kept from the legacy services (Terraform manages the containers only; it no longer writes secret versions):
```
perps-keeper-secrets-v3-{env}
perps-mktmkr-secrets-v1-{env}
```

### IAM & Security
- **OIDC Provider**: GitHub Actions authentication
- **Deployment Role**: `github-actions-derivatives-{env}`
- **ECS Task Role**: Secrets Manager access, CloudWatch logs

## Configuration

Key variables in `terraform.tfvars`:

```hcl
# Environment
account_shortname = "titanio-dev"
account_lifecycle = "dev"
default_region    = "us-east-1"

# ECS Cluster
ecs_cluster = {
  create  = true
  protect = false
}

# Contract Addresses
perps_address           = "0x6b87e9c19e2c8a79e068358afa8b62b087548817"
hashrate_oracle_address = "0x6f736186d2c93913721e2570c283dff2a08575e9"
```

## GitHub Actions

Configure repository secrets:
- `AWS_ROLE_ARN_DEV` / `AWS_ROLE_ARN_STG` / `AWS_ROLE_ARN_LMN`
- `SLACK_WEBHOOK_URL` (optional)

Get role ARN from Terraform:
```bash
terragrunt output github_actions_role_arn
```

## Troubleshooting

### Deployment Failures
1. Check GitHub Actions logs
2. Check ECS service events
3. Verify GHCR image exists and is accessible
4. Review security group rules

## Maintenance

### Destroy Environment
```bash
cd 02-dev
terragrunt destroy
```

## Directory Structure

```
.bedrock/
├── .terragrunt/
│   ├── 00_*.tf                    # Variables, providers, data, outputs
│   ├── 01_github_actions_iam.tf   # CI/CD IAM roles
│   ├── 01_secrets_manager.tf      # Secrets Manager
│   ├── 02_service_iam.tf          # ECS task IAM role
│   ├── 03_ecs_cluster.tf          # ECS cluster
│   └── 73_perps_subgraph_monitor.tf # Perps subgraph monitor
├── 02-dev/                        # Dev environment (Arbitrum Sepolia)
│   ├── terraform.tfvars
│   ├── secret.auto.tfvars         # gitignored
│   └── terragrunt.hcl
├── 04-lmn/                        # Production environment
└── root.hcl
```
