output "vpc_id" {                    # 다른 모듈이 쓸 VPC ID
  value = aws_vpc.this.id
}
output "subnet_ids" {                # 이름 => 서브넷 ID
  value = { for k, s in aws_subnet.this : k => s.id }
}
