terraform {
  backend "gcs" {
    bucket = "cp-terraform-stg"
  }
}
