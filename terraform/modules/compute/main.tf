variable "name" { type = string }
variable "vpc_id" { type = string }
variable "public_subnet_ids" { type = list(string) }  # ALB 위치
variable "app_subnet_ids" { type = list(string) }     # EC2 위치
variable "alb_sg_id" { type = string }
variable "app_sg_id" { type = string }

data "aws_ssm_parameter" "al2023" {   # 최신 Amazon Linux 2023 이미지 ID 조회
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

resource "aws_iam_role" "app" {
  name = "${var.name}-app-role"
  assume_role_policy = jsonencode({   # 누가 이 Role을 쓸 수 있는가
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }  # EC2만
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ssm" {  # SSM 접속 권한만 부여
  role       = aws_iam_role.app.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "app" {  # Role을 EC2에 붙이는 포장
  name = "${var.name}-app-profile"
  role = aws_iam_role.app.name
}

resource "aws_launch_template" "app" {       # 서버를 찍어낼 틀
  name_prefix            = "${var.name}-app-"
  image_id               = data.aws_ssm_parameter.al2023.value
  instance_type          = "t3.micro"
  vpc_security_group_ids = [var.app_sg_id]
  user_data              = base64encode(file("${path.module}/user_data.sh"))
  iam_instance_profile {
    name = aws_iam_instance_profile.app.name
  }
  metadata_options {
    http_tokens = "required"                 # IMDSv2 강제 (자격 증명 탈취 방어)
  }
}

resource "aws_lb" "this" {
  name               = "${var.name}-alb"
  load_balancer_type = "application"         # HTTP 계층 로드밸런서
  internal           = false                 # 인터넷에 공개
  security_groups    = [var.alb_sg_id]
  subnets            = var.public_subnet_ids
}

resource "aws_lb_target_group" "app" {       # 요청을 받을 서버 묶음
  name     = "${var.name}-app-tg"
  port     = 8080
  protocol = "HTTP"
  vpc_id   = var.vpc_id
  health_check {
    path                = "/"                # 이 경로로 상태 확인
    matcher             = "200"              # 200이면 정상
    interval            = 15                 # 15초 간격
    healthy_threshold   = 2                  # 연속 2회 성공하면 정상
    unhealthy_threshold = 3                  # 연속 3회 실패하면 비정상
  }
}

resource "aws_lb_listener" "http" {          # ALB가 80 포트를 받음
  load_balancer_arn = aws_lb.this.arn
  port              = 80
  protocol          = "HTTP"
  default_action {
    type             = "forward"             # 대상 그룹으로 전달
    target_group_arn = aws_lb_target_group.app.arn
  }
}

resource "aws_autoscaling_group" "app" {
  name                      = "${var.name}-app-asg"
  min_size                  = 2
  desired_capacity          = 2
  max_size                  = 3
  vpc_zone_identifier       = var.app_subnet_ids     # 2개 AZ에 분산
  target_group_arns         = [aws_lb_target_group.app.arn]
  health_check_type         = "ELB"                  # ALB 검사 실패 시 교체
  health_check_grace_period = 120                    # 부팅 대기 시간(초)
  launch_template {
    id      = aws_launch_template.app.id
    version = aws_launch_template.app.latest_version
  }
  tag {
    key                 = "Name"
    value               = "${var.name}-app"
    propagate_at_launch = true                       # EC2에도 태그 복사
  }
}

resource "aws_autoscaling_policy" "cpu" {
  name                   = "${var.name}-cpu"
  autoscaling_group_name = aws_autoscaling_group.app.name
  policy_type            = "TargetTrackingScaling"   # 목표값 유지 방식
  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }
    target_value = 50                                # 평균 CPU 50%
  }
}

output "alb_dns" { value = aws_lb.this.dns_name }    # 접속 주소

output "alb_arn_suffix" { value = aws_lb.this.arn_suffix }             # 지표용 ALB 식별값
output "tg_arn_suffix" { value = aws_lb_target_group.app.arn_suffix }  # 대상 그룹 식별값
output "asg_name" { value = aws_autoscaling_group.app.name }
