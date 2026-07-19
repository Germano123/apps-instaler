# Changelog

Todas as mudanças notáveis neste projeto serão documentadas neste arquivo.

O formato é baseado no [Keep a Changelog](https://keepachangelog.com/pt-BR/1.0.0/), e este projeto adere ao [Versionamento Semântico](https://semver.org/lang/pt-BR/).

## [Não lançado]

### Planejado
- **Registro de Logs**: Criar logs detalhados das instalações com carimbo de data/hora salvos em um diretório local.
- **Tratamento de Exceções**: Adicionar verificações avançadas de rede e tratamento de erros caso o `winget` falhe ao acessar repositórios.

---

## [0.3.0] - 2026-07-18

### Adicionado
- **Interface Gráfica de Checkbox (WPF/XAML)**: Transicionada a seleção de softwares do console para uma janela moderna com abas (Aplicativos e Binários) contendo checkboxes.
- **Checagem Inteligente de Seleção**: Softwares já detectados no sistema aparecem esmaecidos com o rótulo `(Já instalado)` e vêm desmarcados por padrão. Softwares ausentes vêm marcados por padrão para otimizar a instalação.
- **Lançador install.bat**: Arquivo Batch criado para permitir a execução automatizada com um duplo clique ("Executar como Administrador"), contornando políticas de execução do Windows PowerShell automaticamente.
- **Bypass de STA Thread**: O script do PowerShell é executado com a flag `-STA` via batch para garantir compatibilidade com componentes gráficos WPF.

---

## [0.2.0] - 2026-07-18

### Adicionado
- **Integração Dinâmica com JSON**: O script `apps.ps1` agora carrega as configurações dinamicamente do `apps.json`.
- **Menu de Seleção Interativo**: Interface no terminal PowerShell que lista os softwares disponíveis, permitindo ao usuário escolher o que instalar/baixar através de números ou digitando 'todos'.
- **Checagem de Instalação**: O script verifica via `winget list` se o programa já está instalado antes de exibi-lo no menu.
- **Robustez e Substituição de Aliases**: Substituído o alias `wget` pelo cmdlet nativo `Invoke-WebRequest` e adicionado suporte a tratamento de ausência do Winget.

### Corrigido
- **Sintaxe do JSON**: Correções de sintaxe (como remoção de vírgulas duplicadas e adição de aspas em propriedades) no arquivo `apps.json`.
- **Compatibilidade com Windows PowerShell 5.1**: Substituídos os operadores ternários (`? :`) por condicionais `if` tradicionais no script `apps.ps1`, já que a versão padrão do Windows PowerShell 5.1 não dá suporte nativo a essa sintaxe (introduzida apenas no PowerShell Core 7.0+).

---

## [0.1.0] - 2026-07-18

### Adicionado
- Estrutura inicial do projeto contendo:
  - Script principal `apps.ps1` contendo lógicas rudimentares de instalação via `winget` e download de binários.
  - Arquivo de configuração de amostra `apps.json` com definições de pacotes do winget e URIs de binários.
  - Script de demonstração `pop-up-dialogue.ps1` utilizando .NET/WPF para exibir caixas de mensagem do Windows.
