terraform {
  required_version = ">= 1.11"     # S3 잠금 지원 버전
  required_providers {
    aws = {
      source  = "hashicorp/aws"    # 공식 AWS provider
      version = "~> 6.0"           # 6.x 사용
    }
  }
  backend "s3" {}                  # state는 S3, 세부값은 backend.hcl
}
