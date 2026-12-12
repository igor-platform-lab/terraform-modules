---
title: Módulos no HCP Private Registry
aliases: []
tags: [terraform, hcp, registry]
status: root Terraform validado localmente, aplicação pendente
updated: 2026-12-09
---

# Módulos no HCP Private Registry

O [root registry](../registry/README.md), executado no workspace remoto `terraform-modules-registry`, gerencia os cadastros com o provider `hashicorp/tfe`, lendo os módulos de `.release-please-config.json`. O HCP busca o código nas tags do GitHub pela conexão VCS existente. O Release Please continua responsável por criar tags e releases.

```mermaid
flowchart TD
    A[Configuração de módulos em packages] --> B[Workspace HCP: plan e apply remotos]
    B --> C[Cadastros HCP: pasta e prefixo por módulo]
    D[Merge do PR de release] --> E[Release Please publica tags Git]
    C --> F[HCP acompanha as tags]
    E --> F
    F --> G[HCP importa código e publica versões]
    G --> H[Consumidor usa source do registry e version]
```

## Responsabilidades

| Componente | Responsabilidade |
| --- | --- |
| `registry/` | Criar/gerenciar cadastro, repositório, instalação, pasta e prefixo |
| Release Please | Calcular versão, preparar PR e publicar tag/GitHub Release |
| HCP Private Registry | Importar código da revisão Git e disponibilizar a versão |
| Consumidor | Escolher uma versão e autenticar para baixar o módulo |

O workspace HCP executa Terraform para cadastrar um módulo novo acrescentado ao JSON. O disparo recomendado é por tags de release, de modo que a primeira versão já exista antes do cadastro. Uma nova tag de módulo já cadastrado é importada pelo próprio registry, sem depender de alterações no cadastro. A run disparada pela tag pode resultar em plano sem mudanças para esse módulo; não há workflow adicional de sync. As tags continuam existindo no GitHub; o HCP não calcula o incremento nem cria tags.

O [README do root](../registry/README.md) contém inputs, outputs, autenticação, proteção de cadastros, state separado, comandos, importação de cadastros manuais e exemplo de consumo. Não foram migrados os sources dos outros repositórios, seus pipelines ou estados S3.

## Autenticação e evidência

O workspace remoto recebe `TFE_TOKEN` como variável de ambiente Sensitive, configurada uma vez por um administrador. A equipe trabalha por PRs e pelo painel HCP, sem login local para cadastrar módulos. Execução e state ficam no HCP. O provider ainda precisa de um token de usuário autorizado; a instalação do App sozinha não elimina essa credencial. A instalação do GitHub App é descoberta pelo nome do owner; sua chave privada é gerenciada pela HashiCorp. O token de usuário HCP e a autorização pessoal do App são distintos da instalação organizacional.

O provider 0.84.0 foi baixado e validado. O teste Terraform usa um provider simulado e somente plano, sem criar recursos HCP. A consulta ao GitHub encontrou tags para os 18 componentes atuais. A conexão VCS do workspace, sua variável Sensitive, cadastro/importação reais e permissões HCP continuam sem confirmação; a configuração local do bloco cloud não cria esses objetos por si só. Os campos de monorepo precisam estar disponíveis na organização HCP.

## Histórico: substituição do sync por release

Na preparação inicial foi criado `sync-hcp-registry.yaml`, um script Python e testes simulados de API. Essa implementação foi substituída por solicitação do usuário pelo root Terraform. Foram removidos a chamada/outputs auxiliares do workflow, o sync, o script e seus testes específicos. O Release Please continua com a action e autenticação GitHub App existentes.

As variáveis e o secret HCP com placeholders criados no GitHub foram preservados, mas não são usados pelo fluxo atual. Os logs, inputs `paths_released`/`release_tags`, retries HTTP e execução manual do antigo sync não são mais contratos ativos. O cadastro agora fica registrado no state do workspace remoto; versões são importadas pelo HCP via tags. A proposta intermediária de operação com state local também foi substituída pela execução no HCP.

## Referências

- [Cadastro com o provider TFE](https://registry.terraform.io/providers/hashicorp/tfe/latest/docs/resources/registry_module).
- [Publicação e importação por tags](https://developer.hashicorp.com/terraform/cloud-docs/registry/publish-modules).
- [Release Please](release-please.md).
