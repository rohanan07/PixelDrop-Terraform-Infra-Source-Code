terraform {
  backend "s3" {
    bucket = "terraform-backend-state-file-1234"
    key = "pixeldrop/terraform.tfstate"
    encrypt = true
    use_lockfile = true
    region = "ap-south-1"
  }
}