output "state_bucket" {              # 실행 후 보여줄 값
  value = aws_s3_bucket.state.bucket # 버킷 이름
}
