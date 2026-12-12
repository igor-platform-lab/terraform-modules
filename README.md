# terraform-modules

Consulte o [guia de Release Please para módulos Terraform](docs/release-please.md) para configurar o versionamento, preparar releases e consumir os módulos por tag.

O contrato do módulo de IAM Identity Center está em [permission_set](modules/permission_set/README.md).

O contrato da regra organizacional do AWS Config está em [config](modules/config/README.md).

O contrato de roles IAM está em [role](modules/role/README.md), com confiança por serviço ou role, path e policies gerenciadas.

O [root registry](registry/README.md) cadastra os módulos no HCP Terraform Private Registry; o HCP importa as versões pelas tags publicadas pelo Release Please.

## Licença e uso

Copyright (c) 2026 IgorPeli. Todos os direitos reservados. O código e a documentação de autoria do titular não são disponibilizados sob licença open source; sua reutilização exige autorização prévia por escrito, ressalvados os direitos legais e os previstos nos Termos de Serviço do GitHub. Consulte o [aviso de direitos reservados](LICENSE.md).

A publicação do repositório permite visualizar e fazer fork nos termos do GitHub, mas não concede uma autorização geral para reutilizar o conteúdo. O aviso não impede tecnicamente cópias de código público. Componentes de terceiros permanecem sujeitos às respectivas licenças.
