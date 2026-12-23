data "aws_caller_identity" "current" {} # 현재 계정 정보 조회 (생성 아님)

resource "aws_s3_bucket" "state" {                                                # S3 버킷 생성
  bucket = "aws-msp-infra-tfstate-${data.aws_caller_identity.current.account_id}" # 전 세계에서 고유한 이름
  lifecycle {                                                                     # 리소스 수명 규칙
    prevent_destroy = true                                                        # 실수로 삭제하는 것 차단
  }
}

resource "aws_s3_bucket_versioning" "state" { # 버전 관리 설정
  bucket = aws_s3_bucket.state.id             # 대상 버킷 (자동으로 순서 결정)
  versioning_configuration {
    status = "Enabled" # 이전 state 복구 가능
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "state" { # 저장 암호화
  bucket = aws_s3_bucket.state.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256" # S3 관리 키 사용
    }
  }
}

resource "aws_s3_bucket_public_access_block" "state" { # 공개 접근 차단
  bucket                  = aws_s3_bucket.state.id
  block_public_acls       = true # 공개 ACL 새로 설정 차단
  ignore_public_acls      = true # 기존 공개 ACL 무시
  block_public_policy     = true # 공개 버킷 정책 차단
  restrict_public_buckets = true # 공개 정책의 외부 접근 제한
}
