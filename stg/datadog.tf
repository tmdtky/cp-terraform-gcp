module "datadog_aws" {
  source = "../modules/datadog/aws"

  env                                  = local.env
}
