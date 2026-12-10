variable "role_name" {
  type        = string
  description = "Nome da IAM role."
}

variable "role_path" {
  type        = string
  description = "Path da role. Roles de serviço do Control Tower usam /service-role/."
  default     = "/"

  validation {
    condition     = startswith(var.role_path, "/") && endswith(var.role_path, "/")
    error_message = "O path deve começar e terminar com /."
  }
}

variable "policy_name" {
  type        = string
  description = "Nome da policy customizada; informar junto com statements."
  default     = null

  validation {
    condition     = var.policy_name == null ? true : length(trimspace(var.policy_name)) > 0
    error_message = "policy_name deve ser null ou um nome não vazio."
  }
}

variable "policy_description" {
  type        = string
  description = "Descrição da policy customizada."
  default     = null
}

variable "statements" {
  description = "Regras da policy customizada. Vazio não cria essa policy."
  default     = []

  type = list(object({
    sid       = optional(string)
    effect    = optional(string, "Allow")
    actions   = list(string)
    resources = list(string)
  }))

  validation {
    condition     = (var.policy_name == null) == (length(var.statements) == 0)
    error_message = "Informe policy_name e statements juntos, ou omita ambos."
  }

  validation {
    condition = alltrue([
      for statement in var.statements :
      contains(["Allow", "Deny"], statement.effect)
    ])
    error_message = "O effect de cada statement deve ser Allow ou Deny."
  }

  validation {
    condition = alltrue([
      for statement in var.statements :
      length(statement.actions) > 0 && length(statement.resources) > 0
    ])
    error_message = "Cada statement deve conter pelo menos uma action e um resource."
  }
}

variable "trusted_services" {
  description = "Serviços AWS autorizados a assumir a role."
  type        = set(string)
  default     = []

  validation {
    condition     = length(var.trusted_services) + length(var.trusted_role_arns) > 0
    error_message = "Informe pelo menos um trusted_service ou trusted_role_arn."
  }
}

variable "trusted_role_arns" {
  description = "ARNs exatos de roles IAM autorizadas a assumir esta role; não aceita root ou curingas."
  type        = set(string)
  default     = []

  validation {
    condition = alltrue([
      for arn in var.trusted_role_arns :
      can(regex("^arn:[a-z0-9-]+:iam::[0-9]{12}:role/[A-Za-z0-9+=,.@_/-]+$", arn))
    ])
    error_message = "Informe ARNs completos de roles IAM, sem curingas."
  }
}

variable "managed_policy_arns" {
  description = "ARNs de policies gerenciadas existentes para anexar à role."
  type        = set(string)
  default     = []
}
