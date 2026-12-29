# Supply bucket, key and region with -backend-config at terraform init.
# Create the bucket using bootstrap/ first.
terraform {
  backend "s3" {
    encrypt      = true
    use_lockfile = true
  }
}
