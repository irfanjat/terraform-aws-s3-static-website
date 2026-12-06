# terraform-aws-s3-static-website

Terraform configuration that provisions an AWS S3 bucket configured for static website hosting and uploads a simple `index.html` + `style.css`.

## Overview

- **Status:** Terraform code + static site assets; no live endpoint is hardcoded.
- **What it creates:** S3 bucket (randomized suffix), public-access-block settings, a public-read bucket policy, website configuration, and two S3 objects (`index.html`, `style.css`).
- **Default region:** `eu-north-1` (configurable).

## Architecture

```mermaid
flowchart LR
  User((Browser)) -->|HTTP| Website[S3 static website endpoint]
  subgraph AWS[AWS account / region]
    TF[Terraform] -->|creates| Bucket[S3 bucket\nrandom suffix]
    TF -->|uploads| Index[index.html\ntext/html]
    TF -->|uploads| CSS[style.css\ntext/css]
    TF -->|configures| Policy[Public read bucket policy\nGetObject]
    Bucket --- Website
    Index --- Bucket
    CSS --- Bucket
    Policy --- Bucket
  end
```

## Tech stack

- Terraform `>= 1.5.0`, AWS provider `~> 5.92`, Random provider `3.6.2`
- AWS S3 (bucket, website configuration, public access/policy, objects)
- Static frontend: HTML/CSS

## Repository structure

```text
.
├── main.tf                  # S3 bucket, policy, website config, object uploads
├── variables.tf             # aws_region, bucket_prefix
├── outputs.tf               # website_endpoint
├── terraform.tfvars.example # Example variable values
├── index.html               # Site homepage
├── style.css                # Site styles
└── .gitignore
```

## Prerequisites

- Terraform >= 1.5.0
- AWS CLI configured (`aws configure`) with permissions to create S3 buckets/policies/objects

## Deploy / run

```bash
cp terraform.tfvars.example terraform.tfvars   # optional: adjust region/prefix
terraform init
terraform fmt -check
terraform validate
terraform plan
terraform apply
```

After apply, Terraform prints the website endpoint:

```bash
terraform output website_endpoint
# open http://$(terraform output -raw website_endpoint)
```

## Inputs and outputs

Inputs (`variables.tf`): `aws_region` (default `eu-north-1`), `bucket_prefix` (default `mywebapp-bucket`).

Output: `website_endpoint` — the S3 static website endpoint.

## Verification / testing

- Static checks: `terraform fmt -check` and `terraform validate`.
- Runtime check after apply: open the `website_endpoint` URL in a browser / `curl` it and confirm the HTML loads.
- No automated tests are included.

## Notes / limitations

- **Public access:** the configuration disables S3 public-access blocks and attaches a public `s3:GetObject` policy so the site is reachable. This is intentional for a static website demo; do not use this pattern for private data.
- **Cost/cleanup:** S3 storage/requests may incur small charges; run `terraform destroy` to remove resources. The bucket must be empty before destroy (Terraform-managed objects are removed as part of destroy).
- **No HTTPS/custom domain/CDN** is configured; S3 website endpoints are HTTP only.
- **State:** do not commit `terraform.tfstate`, `.terraform/`, or `terraform.tfvars`.

## Cleanup

```bash
terraform destroy
```
