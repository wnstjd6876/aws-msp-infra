output "vpc_id" {                        # 실행 후 화면에 표시
  value = module.network.vpc_id
}
output "subnet_ids" {
  value = module.network.subnet_ids
}
output "alb_dns" {
  value = var.enable_compute ? module.compute[0].alb_dns : null
}
output "db_endpoint" {
  value = var.enable_db ? module.database[0].endpoint : null
}
output "db_secret_arn" {
  value = var.enable_db ? module.database[0].secret_arn : null
}
