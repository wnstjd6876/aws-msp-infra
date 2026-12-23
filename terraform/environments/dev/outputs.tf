output "vpc_id" {                        # 실행 후 화면에 표시
  value = module.network.vpc_id
}
output "subnet_ids" {
  value = module.network.subnet_ids
}
