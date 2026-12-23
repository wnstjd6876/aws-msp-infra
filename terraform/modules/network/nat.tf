variable "enable_nat" {                  # NAT 켜기/끄기 스위치
  type    = bool
  default = false                        # 기본은 끔
}

resource "aws_eip" "nat" {               # NAT용 고정 공인 IP
  count  = var.enable_nat ? 1 : 0        # true면 1개, false면 0개
  domain = "vpc"
}

resource "aws_nat_gateway" "this" {
  count         = var.enable_nat ? 1 : 0
  allocation_id = aws_eip.nat[0].id                 # 위 공인 IP 연결
  subnet_id     = aws_subnet.this["public-a"].id    # Public에 배치
  depends_on    = [aws_internet_gateway.this]       # IGW 먼저 생성
}

resource "aws_route" "app_internet" {    # App에서 밖으로 나가는 길
  count                  = var.enable_nat ? 1 : 0
  route_table_id         = aws_route_table.this["app"].id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.this[0].id
}
