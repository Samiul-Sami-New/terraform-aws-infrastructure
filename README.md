# Terraform AWS Infrastructure

[![Terraform CI](https://github.com/Samiul-Sami-New/terraform-aws-infrastructure/actions/workflows/terraform.yml/badge.svg)](https://github.com/Samiul-Sami-New/terraform-aws-infrastructure/actions/workflows/terraform.yml)

A hands-on Infrastructure as Code (IaC) project that provisions AWS networking and compute resources with Terraform, split into reusable modules, with remote state in S3 and automated checks in GitHub Actions.

## Project Overview

- A VPC with public and private subnets, an Internet Gateway and route tables
- An EC2 web server (Amazon Linux 2023 + Apache) installed by user data
- Instance access through AWS Systems Manager (SSM) Session Manager, with no SSH port open
- Code organized into `network`, `security` and `compute` modules
- Terraform state stored in an encrypted, versioned S3 bucket with state locking
- Every push and pull request runs format, validate and lint checks in CI

## Architecture

```mermaid
flowchart TB
    user([Internet user]) -->|HTTP :80| igw[Internet Gateway]
    subgraph vpc["VPC 10.0.0.0/16"]
        igw --> prt[Public route table<br/>0.0.0.0/0 → IGW]
        subgraph pub["Public subnet 10.0.1.0/24"]
            sg{{"Security group<br/>in: TCP 80 · out: TCP 443"}}
            ec2["EC2 t3.micro<br/>Amazon Linux 2023 + Apache<br/>IMDSv2 · no SSH key"]
            sg --- ec2
        end
        prt --> pub
        subgraph priv["Private subnet 10.0.2.0/24"]
            reserved[Reserved for private workloads<br/>no NAT gateway, to avoid cost]
        end
        pvt[Private route table<br/>local only] --> priv
    end
    ec2 -. IAM role + SSM agent .-> ssm[AWS Systems Manager<br/>Session Manager]
    admin([Admin]) -->|aws ssm start-session| ssm

    subgraph state["Terraform state"]
        s3[(S3 bucket<br/>versioned · encrypted · private<br/>native lock file)]
    end
    dev([terraform plan / apply]) --> s3
```

## Project Structure

```text
├── .github/workflows/terraform.yml   # CI: fmt, validate, tflint
├── bootstrap/main.tf                 # one-time: S3 bucket for remote state
├── backend.tf                        # S3 backend with native locking
├── backend.hcl.example               # bucket name template (backend.hcl is not committed)
├── main.tf                           # provider + module wiring
├── moved.tf                          # moved blocks used to migrate into modules without recreating resources
├── variables.tf / outputs.tf
└── modules/
    ├── network/                      # VPC, subnets, IGW, route tables
    ├── security/                     # security group and rules
    └── compute/                      # IAM role/profile for SSM, EC2 instance
```

## Remote State and Locking

State is kept in S3 instead of on a laptop:

- **Versioning**: every state write keeps the previous version, so a bad change can be rolled back. Old versions expire after 90 days.
- **Encryption**: server-side encryption (SSE-S3) on the bucket, and `encrypt = true` in the backend.
- **Private**: all public access is blocked.
- **Locking**: `use_lockfile = true` uses S3's native lock file, so two runs cannot change state at the same time. No DynamoDB table is needed (Terraform 1.10+).
- **Protected**: the bucket has `prevent_destroy`, so `terraform destroy` cannot remove it by accident.

The bucket is created once by the small `bootstrap/` configuration, which keeps its own local state.

## Getting Started

```bash
# 1. Create the state bucket (once)
terraform -chdir=bootstrap init
terraform -chdir=bootstrap apply
terraform -chdir=bootstrap output state_bucket

# 2. Point the main project at it
cp backend.hcl.example backend.hcl     # set the bucket name
terraform init -backend-config=backend.hcl

# 3. Review and apply
terraform fmt -recursive
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
```

Moving an existing local state to S3: `terraform init -backend-config=backend.hcl -migrate-state`, then run `terraform plan` and confirm it shows **No changes**.

Destroy the test infrastructure when it is no longer needed with `terraform destroy`, after reviewing the plan.

## CI/CD

[`.github/workflows/terraform.yml`](.github/workflows/terraform.yml) runs on every push to `main` and on every pull request:

1. `terraform fmt -check -recursive`: formatting
2. `terraform validate` for the root module and `bootstrap/` (with `-backend=false`, so CI needs no AWS credentials)
3. `tflint --recursive`: catches deprecated syntax, unused declarations and missing version constraints

## Validation and Testing

The deployment was validated using Terraform, the AWS CLI, SSM Session Manager and HTTP checks.

- `terraform plan` after the module refactor and state migration: **No changes**, so no resource was recreated.
- Verified EC2 instance state and network interface.
- Verified the Internet Gateway route, Security Group egress and Network ACL rules.
- Verified SSM registration and `PingStatus: Online`.
- Confirmed Apache was running and received `HTTP/1.1 200 OK`.

## Troubleshooting Experience

During testing, the first EC2 user-data script failed to install Apache because package repository requests timed out, and SSM Agent could not reach the SSM endpoint.

After tracing the networking configuration and confirming SSM registration, I connected through Session Manager, installed Apache and verified HTTP responses. The user data was then made resilient (retries) so new instances come up without manual steps.

An earlier plan also proposed replacing the EC2 instance because of an AMI change and public IP drift. Pinning the AMI and setting `user_data_replace_on_change = false` removed the unwanted replacement.

## Security Considerations

- Session Manager instead of an inbound SSH port.
- IMDSv2 required for instance metadata.
- Least-privilege egress: outbound HTTPS only.
- Encrypted, private, versioned remote state; `backend.hcl`, state, plan files and `.tfvars` are excluded from Git.
- Never commit AWS credentials, secrets or sensitive variable files.

## Cost Considerations

- No NAT Gateway, which is the most expensive part of a typical VPC.
- The state bucket holds a few small files; its cost is a few cents per month at most.
- The EC2 instance and its EBS volume cost money while they exist. Stop or destroy them when not needed.

## Future Improvements

- Run `terraform plan` in CI on pull requests through GitHub OIDC (no long-lived AWS keys)
- Add `checkov` or `trivy` security scanning to the pipeline
- Separate `dev` and `prod` environments with their own state keys

## Author

**Samiul Sami**

GitHub: [Samiul-Sami-New](https://github.com/Samiul-Sami-New)
