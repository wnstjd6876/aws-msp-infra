variable "name" { type = string }
variable "topic_arn" { type = string }       # 알림 보낼 SNS
variable "alb_arn_suffix" { type = string }
variable "tg_arn_suffix" { type = string }
variable "asg_name" { type = string }

resource "aws_cloudwatch_metric_alarm" "unhealthy" {
  alarm_name          = "${var.name}-unhealthy-host"
  namespace           = "AWS/ApplicationELB"      # 지표 분류
  metric_name         = "UnHealthyHostCount"      # 비정상 서버 수
  dimensions          = { LoadBalancer = var.alb_arn_suffix, TargetGroup = var.tg_arn_suffix }
  statistic           = "Maximum"                 # 구간 내 최댓값
  period              = 60                        # 60초 단위
  evaluation_periods  = 2                         # 2번 연속
  threshold           = 0
  comparison_operator = "GreaterThanThreshold"    # 0보다 크면
  alarm_actions       = [var.topic_arn]           # 장애 알림
  ok_actions          = [var.topic_arn]           # 복구 알림
}

resource "aws_cloudwatch_metric_alarm" "alb_5xx" {
  alarm_name          = "${var.name}-alb-5xx"
  namespace           = "AWS/ApplicationELB"
  metric_name         = "HTTPCode_ELB_5XX_Count"  # ALB가 만든 5xx 수
  dimensions          = { LoadBalancer = var.alb_arn_suffix }
  statistic           = "Sum"
  period              = 60
  evaluation_periods  = 1
  threshold           = 5                         # 1분에 5건 초과
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "notBreaching"            # 데이터 없음은 정상
  alarm_actions       = [var.topic_arn]
}

resource "aws_cloudwatch_metric_alarm" "cpu" {
  alarm_name          = "${var.name}-asg-cpu"
  namespace           = "AWS/EC2"
  metric_name         = "CPUUtilization"
  dimensions          = { AutoScalingGroupName = var.asg_name }
  statistic           = "Average"
  period              = 300                       # EC2 기본 지표는 5분
  evaluation_periods  = 2                         # 10분 지속
  threshold           = 70                        # 확장 목표 50%를 넘어 계속 높을 때
  comparison_operator = "GreaterThanThreshold"
  alarm_actions       = [var.topic_arn]
}
