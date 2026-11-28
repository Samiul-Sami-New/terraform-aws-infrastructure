# State lives in S3 with native S3 locking (use_lockfile), so no DynamoDB table is needed.
# Bucket details come from backend.hcl (kept out of Git): terraform init -backend-config=backend.hcl
terraform {
  required_version = ">= 1.10"

  backend "s3" {
    key          = "terraform-aws-infrastructure/terraform.tfstate"
    encrypt      = true
    use_lockfile = true
  }
}
