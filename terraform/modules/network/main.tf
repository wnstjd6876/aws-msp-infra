resource "aws_vpc" "this" {                 # VPC 생성
  cidr_block           = var.vpc_cidr       # IP 범위
  enable_dns_support   = true               # VPC 안에서 DNS 사용
  enable_dns_hostnames = true               # DNS 호스트 이름 부여
  tags = { Name = "${var.name}-vpc" }       # 콘솔에 보일 이름
}

resource "aws_internet_gateway" "this" {    # 인터넷 출입구
  vpc_id = aws_vpc.this.id                  # 연결할 VPC
  tags   = { Name = "${var.name}-igw" }
}

resource "aws_subnet" "this" {
  for_each          = var.subnets           # 목록 개수만큼 반복 생성
  vpc_id            = aws_vpc.this.id
  cidr_block        = each.value.cidr       # 현재 항목의 CIDR
  availability_zone = each.value.az         # 현재 항목의 AZ
  tags = { Name = "${var.name}-${each.key}" }
}

resource "aws_route_table" "this" {
  for_each = toset(["public", "app", "db"]) # 계층별 1개
  vpc_id   = aws_vpc.this.id
  tags     = { Name = "${var.name}-${each.key}-rt" }
}

resource "aws_route" "public_internet" {    # public에만 인터넷 경로
  route_table_id         = aws_route_table.this["public"].id
  destination_cidr_block = "0.0.0.0/0"      # VPC 밖의 모든 IPv4
  gateway_id             = aws_internet_gateway.this.id
}

resource "aws_route_table_association" "this" {  # 서브넷과 길 안내 연결
  for_each       = var.subnets
  subnet_id      = aws_subnet.this[each.key].id
  route_table_id = aws_route_table.this[each.value.tier].id
}
