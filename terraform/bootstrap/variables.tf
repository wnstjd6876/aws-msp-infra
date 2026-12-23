variable "region" {              # 입력 변수 선언
  description = "AWS region"     # 변수 설명
  type        = string           # 문자열만 허용
  default     = "ap-northeast-2" # 기본값: 서울
}
