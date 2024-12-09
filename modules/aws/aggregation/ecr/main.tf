module "ecr_kirara_backend" {
  source = "../../ecr"
  name   = "kirara-backend-${var.env}"
}
