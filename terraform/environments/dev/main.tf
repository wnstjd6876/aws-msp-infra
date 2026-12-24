variable "enable_nat" {
  type    = bool
  default = false
}

module "network" {
  source     = "../../modules/network"
  name       = "msp-dev"
  vpc_cidr   = "10.0.0.0/16"
  enable_nat = var.enable_nat
  subnets = {
    public-a = { tier = "public", cidr = "10.0.0.0/24", az = "ap-northeast-2a" }
    public-c = { tier = "public", cidr = "10.0.1.0/24", az = "ap-northeast-2c" }
    app-a    = { tier = "app", cidr = "10.0.10.0/24", az = "ap-northeast-2a" }
    app-c    = { tier = "app", cidr = "10.0.11.0/24", az = "ap-northeast-2c" }
    db-a     = { tier = "db", cidr = "10.0.20.0/24", az = "ap-northeast-2a" }
    db-c     = { tier = "db", cidr = "10.0.21.0/24", az = "ap-northeast-2c" }
  }
}

module "security" {
  source = "../../modules/security"
  name   = "msp-dev"
  vpc_id = module.network.vpc_id     # network 출력값 전달
}

variable "enable_compute" {
  type    = bool
  default = false
}

module "compute" {
  source            = "../../modules/compute"
  count             = var.enable_compute ? 1 : 0   # 끄면 생성 안 함
  depends_on        = [module.network]             # NAT 경로 먼저 준비
  name              = "msp-dev"
  vpc_id            = module.network.vpc_id
  public_subnet_ids = [module.network.subnet_ids["public-a"], module.network.subnet_ids["public-c"]]
  app_subnet_ids    = [module.network.subnet_ids["app-a"], module.network.subnet_ids["app-c"]]
  alb_sg_id         = module.security.sg_ids["alb"]
  app_sg_id         = module.security.sg_ids["app"]
}

variable "enable_db" {
  type    = bool
  default = false
}

module "database" {
  source     = "../../modules/database"
  count      = var.enable_db ? 1 : 0
  name       = "msp-dev"
  subnet_ids = [module.network.subnet_ids["db-a"], module.network.subnet_ids["db-c"]]
  db_sg_id   = module.security.sg_ids["db"]
}

variable "alert_email" { type = string }        # 알림 받을 이메일

resource "aws_sns_topic" "alerts" {
  name = "msp-dev-alerts"
}

resource "aws_sns_topic_subscription" "email" {
  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "email"
  endpoint  = var.alert_email
}

module "monitoring" {
  source         = "../../modules/monitoring"
  count          = var.enable_compute ? 1 : 0    # 서버가 있을 때만
  name           = "msp-dev"
  topic_arn      = aws_sns_topic.alerts.arn
  alb_arn_suffix = module.compute[0].alb_arn_suffix
  tg_arn_suffix  = module.compute[0].tg_arn_suffix
  asg_name       = module.compute[0].asg_name
}
