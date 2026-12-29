# AWS EKS + ECR + RDS Terraform Reference

A **learning/development foundation** for a two-AZ VPC, EKS managed node group, ECR repositories, private PostgreSQL RDS, Pod Identity, and S3 state backend. This provisions infrastructure, **not** Docker images, Kubernetes Deployments, ALB/Ingress, DNS, HTTPS, CI/CD, or a fully production-hardened platform.

## Requirements
- Terraform >= 1.10, AWS provider 6.x, AWS CLI, kubectl, AWS credentials with appropriate permissions.
- Check EKS Kubernetes version and RDS instance/storage availability in your AWS region.
- Understand AWS charges: EKS, EC2, NAT Gateway, RDS, EIP, Secrets Manager, storage and traffic.

## 1. Bootstrap the state bucket

From `bootstrap/`:

```powershell
terraform init
terraform plan -var='state_bucket_name=YOUR-GLOBALLY-UNIQUE-BUCKET'
terraform apply -var='state_bucket_name=YOUR-GLOBALLY-UNIQUE-BUCKET'
```

Bootstrap deliberately uses separate **local state**. Back it up securely and never commit it. Protect the bucket from deletion and restrict IAM access. S3 versioning, encryption, TLS-only bucket policy and public-access blocking are enabled. Bucket names are globally unique.

## 2. Configure the main backend

Replace `REPLACE-WITH-YOUR-STATE-BUCKET` in `environments/dev.s3.tfbackend` and `environments/prod.s3.tfbackend` with the bucket name. These files contain no credentials.

**Each environment uses a different state key.** Do not simply switch tfvars against the same initialized backend. Use separate working directories/clones or explicitly reinitialize the backend when switching environments; confirm the target state before any apply. Separate AWS accounts are preferable for production isolation.

From the project root for development:

```powershell
terraform init -backend-config="environments/dev.s3.tfbackend"
terraform fmt -recursive
terraform validate
terraform plan -var-file="environments/dev.tfvars"
```

Only after reviewing the plan:

```powershell
terraform apply -var-file="environments/dev.tfvars"
```

If migrating already-deployed local state, first back it up securely, then use `terraform init -migrate-state -backend-config="environments/dev.s3.tfbackend"` and carefully verify the migration. Do not do this for a new empty state.

## 3. Before applying

- Replace the documentation-only `203.0.113.10/32` public API CIDR with your trusted public IPv4 address or network. Never open `0.0.0.0/0` casually.
- Confirm `eks_version` is supported in your AWS region and matches compatible add-ons.
- Confirm subnet CIDRs do not overlap, and at least two AZs are available.
- Confirm IAM permission to create EKS, EC2, IAM, ECR, RDS, S3 and Pod Identity resources.
- Validate add-on installation and node readiness after apply; an add-on may require upgrade/conflict resolution depending on cluster defaults.
- The EKS cluster API has private access enabled; public access is CIDR restricted. Private nodes need working NAT/endpoint connectivity.
- `aws_eks_pod_identity_association.backend` expects a future Kubernetes namespace `app` and service account `backend`. Terraform does not create them here.
- RDS ingress from the EKS cluster SG is broad **node-level** access, not backend-Pod-only isolation. Improve for production.
- RDS managed **master** secret is granted to backend for learning. Production should use a separate least-privileged database user/secret and enforce TLS.
- EKS Pod Identity Agent and VPC CNI Pod Identity are configured. Validate agent/CNI behavior and IMDS restrictions.
- Production example uses Multi-AZ RDS but **still uses one zonal NAT**; add a NAT per AZ with separate private route tables for production HA.
- Add CloudWatch control-plane logs, RDS logs, backups/restore testing, audit controls, ALB/controller, DNS/TLS, scaling, alerting, and CI/CD before production.

## 4. Useful commands

```powershell
terraform output
terraform state list
aws eks update-kubeconfig --region us-east-1 --name dev-myeks
kubectl get nodes
```

## Files
- `bootstrap/`: separate S3 state bucket bootstrap
- `providers.tf`, `backend.tf`, `variables.tf`, `locals.tf`: Terraform setup
- `vpc.tf`, `subnets.tf`, `internet-gateway.tf`, `nat.tf`, `routes.tf`: networking
- `iam.tf`, `eks.tf`: cluster, node roles, Pod Identity and add-ons
- `security-groups.tf`, `rds.tf`: private PostgreSQL
- `ecr.tf`: frontend/backend registries
- `outputs.tf`: useful IDs, endpoints and URLs
- `environments/`: example input values and backend configurations

## GitHub hygiene
Do not commit `terraform.tfstate`, `.terraform/`, AWS credentials, secret values, or saved plans. The included `*.tfvars` contain only non-secret example values; review them before committing. Commit `.terraform.lock.hcl` after `terraform init` for reproducible provider selection.

## Cleanup
Terraform-managed infrastructure incurs charges until destroyed. For a dev environment, review `terraform plan -destroy` before `terraform destroy -var-file="environments/dev.tfvars"`. The state bucket is intentionally protected and separate; retain its state/versions securely. ECR images and protected RDS settings may require planned cleanup changes.
