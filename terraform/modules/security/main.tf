variable "name" { type = string }      # 이름 접두어
variable "vpc_id" { type = string }    # 소속 VPC

resource "aws_security_group" "this" {
  for_each    = toset(["alb", "app", "db"])   # 3개 생성
  name        = "${var.name}-${each.key}-sg"
  description = "${each.key} security group"  # 영문만 가능
  vpc_id      = var.vpc_id
  tags        = { Name = "${var.name}-${each.key}-sg" }
}

resource "aws_vpc_security_group_ingress_rule" "alb_http" {  # 인터넷 -> ALB
  security_group_id = aws_security_group.this["alb"].id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 80           # 시작 포트
  to_port           = 80           # 끝 포트
}

resource "aws_vpc_security_group_egress_rule" "alb_to_app" { # ALB -> App
  security_group_id            = aws_security_group.this["alb"].id
  referenced_security_group_id = aws_security_group.this["app"].id
  ip_protocol                  = "tcp"
  from_port                    = 8080
  to_port                      = 8080
}

resource "aws_vpc_security_group_ingress_rule" "app_from_alb" {
  security_group_id            = aws_security_group.this["app"].id
  referenced_security_group_id = aws_security_group.this["alb"].id  # ALB만 허용
  ip_protocol                  = "tcp"
  from_port                    = 8080
  to_port                      = 8080
}

resource "aws_vpc_security_group_egress_rule" "app_https" {  # 패치, SSM 접속
  security_group_id = aws_security_group.this["app"].id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
}

resource "aws_vpc_security_group_egress_rule" "app_to_db" {
  security_group_id            = aws_security_group.this["app"].id
  referenced_security_group_id = aws_security_group.this["db"].id
  ip_protocol                  = "tcp"
  from_port                    = 3306
  to_port                      = 3306
}

resource "aws_vpc_security_group_ingress_rule" "db_from_app" {
  security_group_id            = aws_security_group.this["db"].id
  referenced_security_group_id = aws_security_group.this["app"].id  # App만 허용
  ip_protocol                  = "tcp"
  from_port                    = 3306
  to_port                      = 3306
}

output "sg_ids" {                  # 이름 => SG ID
  value = { for k, sg in aws_security_group.this : k => sg.id }
}
