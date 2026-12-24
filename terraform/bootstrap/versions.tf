terraform {                     # Terraform 자체 설정
  required_version = ">= 1.11"  # 1.11 이상만 실행 (S3 잠금 기능)
  required_providers {          # 필요한 플러그인 목록
    aws = {                     # AWS provider
      source  = "hashicorp/aws" # 내려받을 곳
      version = "~> 6.0"        # 6.x만 허용, 7.0은 제외
    }
  }
}
