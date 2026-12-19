# Terraform infrastructure

The supplied project notes describe provisioning AWS EKS with Terraform and storing state in a private S3 bucket. The uploaded materials did not contain the actual `.tf` module files, so none have been fabricated here.

Add your tested Terraform configuration in this directory, for example:

- `versions.tf`
- `providers.tf`
- `variables.tf`
- `main.tf`
- `outputs.tf`
- `backend.hcl.example` (placeholder values only)

Never commit Terraform state (`*.tfstate`), real `.tfvars`, backend credentials, or access keys. Use an encrypted private remote backend with restricted access and state locking. Review `terraform plan` before applying or destroying infrastructure.
