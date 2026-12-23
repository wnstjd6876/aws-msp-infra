provider "aws" {      # AWS 연결 설정
  region = var.region # 리소스를 만들 리전
  default_tags {      # 모든 리소스에 붙일 태그
    tags = {
      Project   = "aws-msp-infra" # 비용을 구분할 프로젝트명
      ManagedBy = "terraform"     # 코드로 관리한다는 표시
    }
  }
}
