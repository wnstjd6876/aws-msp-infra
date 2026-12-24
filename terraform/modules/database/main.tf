variable "name" { type = string }
variable "subnet_ids" { type = list(string) }   # DB 서브넷 2개
variable "db_sg_id" { type = string }
variable "multi_az" {
  type    = bool
  default = false                               # 운영은 true
}

resource "aws_db_subnet_group" "this" {
  name       = "${var.name}-db-subnets"
  subnet_ids = var.subnet_ids
}

resource "aws_db_instance" "this" {
  identifier     = "${var.name}-mysql"          # RDS 이름
  engine         = "mysql"
  engine_version = "8.4"                        # 장기 지원 버전
  instance_class = "db.t4g.micro"               # 작은 실습용 사양

  allocated_storage = 20                        # GB
  storage_type      = "gp3"
  storage_encrypted = true                      # 저장 데이터 암호화

  db_name                     = "appdb"         # 처음 만들 DB
  username                    = "admin"         # 관리자 이름
  manage_master_user_password = true            # 암호를 Secrets Manager가 생성

  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = [var.db_sg_id]       # App만 허용
  publicly_accessible    = false                # 공인 접속 차단
  multi_az               = var.multi_az

  backup_retention_period = 1                   # 백업 1일 보관
  skip_final_snapshot     = true                # 삭제 시 스냅샷 안 남김 (실습용)
  deletion_protection     = false               # 삭제 가능 (실습용)
}

output "endpoint" { value = aws_db_instance.this.address }
output "secret_arn" { value = aws_db_instance.this.master_user_secret[0].secret_arn }
