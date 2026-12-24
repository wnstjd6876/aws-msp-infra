# aws-msp-infra
Terraform으로 구축한 AWS 3-Tier 인프라

## 아키텍처
```mermaid
flowchart TD
  U[사용자] --> ALB[ALB / Public 2AZ]
  ALB --> APP[EC2 Auto Scaling / Private 2AZ]
  APP --> DB[(RDS MySQL / Private)]
  APP --> NAT[NAT Gateway]
  ALB -.지표.-> CW[CloudWatch Alarm] --> SNS[이메일]
```

## 구성
- Terraform 모듈: network, security, compute, database, monitoring
- 원격 state: S3 버전 관리, 암호화, 잠금
- 접속: SSH 없이 Session Manager

## 실행
`terraform/environments/dev`에서 init, plan, apply.
비용이 드는 리소스는 enable_nat, enable_compute, enable_db로 켜고 끈다.

## 한계
- NAT 1개, RDS 단일 AZ (비용)
- HTTP만 사용 (HTTPS 미적용)
- 데모 웹 서버는 DB와 연동하지 않음

## 장애 사례
- [001 웹 서비스 중지](docs/incidents/001-unhealthy-host.md)
