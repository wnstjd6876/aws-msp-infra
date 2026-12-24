variable "name" {              # 리소스 이름 앞에 붙일 값
  type = string
}
variable "vpc_cidr" {          # VPC 전체 IP 범위
  type = string
}
variable "subnets" {           # 서브넷 목록
  type = map(object({          # 이름(key)마다 아래 값 3개
    tier = string              # public, app, db
    cidr = string              # 서브넷 IP 범위
    az   = string              # 가용 영역
  }))
}
