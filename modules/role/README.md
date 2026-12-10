# Role IAM reutilizável

## Propósito

Criar uma role IAM, definir quem pode assumi-la e configurar suas permissões. A conta de destino é determinada pelo provider recebido pelo módulo.

## Uso pretendido

Roles de serviço e acesso entre contas com confiança em ARNs exatos de roles IAM. O exemplo consumidor está em `terraform-management/management-security/examples/roles`, em outro repositório. As chamadas remotas desse exemplo dependem da publicação da versão ampliada.

## Recursos e comportamento

- `aws_iam_role.role`: role com path configurável e statements de confiança separados para serviços e roles AWS.
- `aws_iam_policy.policy[0]`: policy customizada opcional, criada apenas quando há statements.
- `aws_iam_role_policy_attachment.policy[0]`: anexo dessa policy customizada.
- `aws_iam_role_policy_attachment.managed`: anexos das policies existentes informadas por ARN.

Não configura OIDC, não assume roles, não cria contas e não altera as permissões do provider chamador. Policies inline específicas de um serviço podem ser declaradas pelo caller usando o output `role_name`. As permissões anexadas não determinam quem pode assumir a role; isso é definido pelos inputs de confiança.

## Inputs

| Nome | Tipo | Padrão / obrigatoriedade | Finalidade |
| --- | --- | --- | --- |
| `role_name` | `string` | Obrigatório | Nome da role. |
| `role_path` | `string` | `/` | Path da role; deve começar e terminar com `/`. |
| `trusted_services` | `set(string)` | `[]` | Serviços AWS autorizados a usar `sts:AssumeRole`. |
| `trusted_role_arns` | `set(string)` | `[]` | ARNs exatos de roles IAM; não aceita root ou curingas. |
| `managed_policy_arns` | `set(string)` | `[]` | Policies gerenciadas existentes para anexar. |
| `policy_name` | `string` | `null` | Nome da policy customizada, obrigatório quando há statements. |
| `policy_description` | `string` | `null` | Descrição da policy customizada. |
| `statements` | Lista de objetos | `[]` | Cada objeto tem `actions`, `resources`, `effect` opcional com padrão Allow e `sid` opcional. |

É necessário informar ao menos um serviço ou ARN de role na confiança. `policy_name` e `statements` devem ser fornecidos juntos ou ambos omitidos. Cada statement deve ter actions e resources não vazios e effect Allow ou Deny. Uma role pode ser criada sem policy de permissões para receber policies inline no caller, como no exemplo StackSet.

## Outputs

| Nome | Conteúdo | Consumidor |
| --- | --- | --- |
| `role_name` | Nome da role criada | Policies inline e referências do caller. |
| `role_arn` | ARN da role criada | Trust policies e configuração de acesso. |
| `policy_arn` | ARN da policy customizada ou null | Outros recursos que precisem da policy. |
| `managed_policy_arns` | Conjunto dos ARNs configurados | Revisão e verificação do contrato; não é uma consulta de todos os anexos existentes na AWS. |

## Dependências e premissas

Requer Terraform >= 1.9 para validações entre variáveis e provider `hashicorp/aws`. O provider é fornecido pelo caller; um alias com AssumeRole pode direcionar a criação para outra conta. A identidade chamadora precisa ter as permissões IAM correspondentes. Os serviços, roles confiadas e policies devem existir/ser válidos quando exigidos pela AWS.

O módulo não aplica condições SourceArn/SourceAccount à confiança de serviços nem oferece federação OIDC. Não há concessão automática de AdministratorAccess. IAM é global na conta, mas a autenticação do provider continua necessária.

## Exemplos

A partir da raiz deste repositório, uma role de serviço com path específico e policy gerenciada:

```hcl
module "controltower_cloudtrail" {
  source = "./modules/role"

  role_name           = "AWSControlTowerCloudTrailRole"
  role_path           = "/service-role/"
  trusted_services    = ["cloudtrail.amazonaws.com"]
  managed_policy_arns = ["arn:aws:iam::aws:policy/service-role/AWSControlTowerCloudTrailRolePolicy"]
}
```

Uma role de leitura que confia somente na role da management:

```hcl
module "workflow_readonly" {
  source = "./modules/role"

  role_name           = "TerraformAuditReadOnly"
  trusted_role_arns   = ["arn:aws:iam::058283627890:role/TerraformManagement"]
  managed_policy_arns = ["arn:aws:iam::aws:policy/ReadOnlyAccess"]
}
```

O segundo exemplo cria na conta do provider padrão. Para criar na Audit, o caller deve passar `providers = { aws = aws.audit_bootstrap }`, com esse alias assumindo a OrganizationAccountAccessRole existente na Audit.

## Compatibilidade e limitações

O uso anterior com role_name, trusted_services, policy_name e statements continua aceito. O usuário confirmou que nenhuma instância deste módulo havia sido aplicada; por isso não há blocos moved nem migração de endereços de state. Os índices `[0]` continuam necessários para os recursos opcionais com count. Não houve apply nesta preparação.

Alterar o path de uma role existente pode exigir substituição; revise o plan antes de aplicar. Remover os statements de uma policy customizada já gerenciada faz o Terraform propor sua exclusão e de seu attachment. Anexos gerenciados por este módulo não representam gestão exclusiva de todas as policies da role.

Para consumo por Git, publique primeiro uma tag ou commit contendo esta versão e use a referência fixa. As chamadas em exemplos não confirmam pré-requisitos do Control Tower nem criam a landing zone. A criação das roles AWSControlTowerExecution nas contas membro é uma responsabilidade diferente das roles de leitura do workflow.

## Validação local — 13/11/2026

O módulo e o exemplo multiaccount passaram no terraform validate com provider AWS 6.64.0, em cópias temporárias sem backend. Sete cenários do módulo e um de integração passaram com provider mock e command=plan, sem credenciais ou chamadas AWS. Eles cobrem uso anterior, managed-only, confiança mista e rejeição de confiança vazia, root, curinga e policy customizada sem nome; a integração confere os nomes de serviço e as policies de leitura das contas membro.

Os testes temporários não publicam o módulo e não validam a existência de principals/policies na AWS. O formato das políticas de serviço foi conferido na [documentação do Control Tower](https://docs.aws.amazon.com/controltower/latest/userguide/access-control-managing-permissions.html).
