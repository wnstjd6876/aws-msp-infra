provider "aws" {
  region = "ap-northeast-2"        # 서울
  default_tags {                   # 공통 태그
    tags = {
      Project     = "aws-msp-infra"
      Environment = "dev"
      ManagedBy   = "terraform"
    }
  }
}
