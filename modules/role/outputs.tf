output "role_name" {
  value       = aws_iam_role.role.name
  description = "Nome da role criada."
}

output "role_arn" {
  value       = aws_iam_role.role.arn
  description = "ARN da role criada."
}

output "policy_arn" {
  value       = try(aws_iam_policy.policy[0].arn, null)
  description = "ARN da policy customizada, ou null quando não há statements."
}

output "managed_policy_arns" {
  value       = var.managed_policy_arns
  description = "ARNs das policies gerenciadas configuradas para anexar à role."
}
