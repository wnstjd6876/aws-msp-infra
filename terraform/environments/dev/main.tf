module "network" {                        # 모듈 호출
  source   = "../../modules/network"      # 모듈 위치
  name     = "msp-dev"
  vpc_cidr = "10.0.0.0/16"
  subnets = {
    public-a = { tier = "public", cidr = "10.0.0.0/24", az = "ap-northeast-2a" }
    public-c = { tier = "public", cidr = "10.0.1.0/24", az = "ap-northeast-2c" }
    app-a    = { tier = "app", cidr = "10.0.10.0/24", az = "ap-northeast-2a" }
    app-c    = { tier = "app", cidr = "10.0.11.0/24", az = "ap-northeast-2c" }
    db-a     = { tier = "db", cidr = "10.0.20.0/24", az = "ap-northeast-2a" }
    db-c     = { tier = "db", cidr = "10.0.21.0/24", az = "ap-northeast-2c" }
  }
}
