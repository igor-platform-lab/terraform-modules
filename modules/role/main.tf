resource "aws_iam_role" "role" {
  name = var.role_name
  path = var.role_path

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = concat(
      length(var.trusted_services) > 0 ? [{
        Effect    = "Allow"
        Action    = "sts:AssumeRole"
        Principal = { Service = var.trusted_services }
      }] : [],
      length(var.trusted_role_arns) > 0 ? [{
        Effect    = "Allow"
        Action    = "sts:AssumeRole"
        Principal = { AWS = var.trusted_role_arns }
      }] : []
    )
  })
}

resource "aws_iam_policy" "policy" {
  count = length(var.statements) > 0 ? 1 : 0

  name = "${var.role_name}-policy"
  description = var.policy_description
  path        = "/"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      for statement in var.statements : merge(
        {
          Effect   = statement.effect
          Action   = statement.actions
          Resource = statement.resources
        },
        statement.sid != null ? { Sid = statement.sid } : {}
      )
    ]
  })
}

resource "aws_iam_role_policy_attachment" "policy" {
  count = length(var.statements) > 0 ? 1 : 0

  role       = aws_iam_role.role.name
  policy_arn = aws_iam_policy.policy[0].arn
}

resource "aws_iam_role_policy_attachment" "managed" {
  for_each = var.managed_policy_arns

  role       = aws_iam_role.role.name
  policy_arn = each.value
}
