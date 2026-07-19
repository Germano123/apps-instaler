# Apps Installer

Uma ferramenta leve em PowerShell para automatizar a instalação de programas definidos pelo usuário e download direto de arquivos executáveis (binários). Ela utiliza o **Windows Package Manager (`winget`)** para as instalações e downloads HTTP para binários não disponíveis no Winget.

---

## 🚀 Como Funciona

O projeto é composto por um script executor (`apps.ps1`) e um arquivo de configuração (`apps.json`) que mapeia os softwares a serem instalados. 

### Estrutura do Projeto

*   **`apps.ps1`**: Script do PowerShell que lê (ou lerá) a configuração de programas, verifica quais softwares já estão instalados no sistema e inicia a instalação silenciosa daqueles que estão ausentes.
*   **`apps.json`**: Arquivo de dados estruturado onde o usuário define a lista de aplicativos (com IDs do Winget e versões correspondentes) e binários avulsos (com URIs de download direto).
*   **`pop-up-dialogue.ps1`**: Script auxiliar de exemplo que demonstra a criação de caixas de diálogo simples (`MessageBox`) utilizando .NET/WPF para futura confirmação do usuário.

---

## 🛠️ Pré-requisitos

1.  **Sistema Operacional**: Windows 10 (versão 1709 ou posterior) ou Windows 11.
2.  **Powershell**: PowerShell 5.1 ou superior (também compatível com PowerShell Core).
3.  **Winget**: O cliente do Windows Package Manager deve estar instalado e atualizado (geralmente instalado por padrão via App Installer na Microsoft Store).

---

## 📖 Instruções de Uso

### 1. Configurando os Programas (`apps.json`)
Edite o arquivo `apps.json` para adicionar ou remover os softwares de sua preferência. A estrutura aceita dois tipos de instalação:
*   **`apps`**: Instalações via `winget`. Requer o `name`, `id` (ID do pacote no winget) e opcionalmente a `version`.
*   **`binaries`**: Links diretos. Requer o `name` (nome do arquivo local salvo) e a `uri` de download.

### 2. Executando o Instalador (PC Novo/Formatado)
Se você acabou de formatar o computador e baixou o script zipado da internet, o método de execução mais simples é:

1. **Extraia** os arquivos do zip em uma pasta do seu computador.
2. **Clique com o botão direito** sobre o arquivo **`install.bat`** e selecione **"Executar como Administrador"** (recomendado para que as instalações do winget não fiquem solicitando confirmação de privilégios).

O arquivo `.bat` contornará automaticamente as políticas de segurança do PowerShell (`ExecutionPolicy Bypass`) e abrirá a janela gráfica interativa (WPF) para seleção dos programas.

> [!TIP]
> **Execução Manual (via PowerShell)**:
> Se preferir rodar diretamente no terminal do PowerShell, abra-o na pasta do projeto e execute:
> ```powershell
> powershell -ExecutionPolicy Bypass -File .\apps.ps1
> ```

---

## 🗺️ Roadmap de Desenvolvimento

Acompanhe o progresso e planeje as próximas funcionalidades através do [CHANGELOG.md](CHANGELOG.md). As principais prioridades de desenvolvimento são:

1.  **Interface Gráfica Completa (WPF/XAML)**: Transicionar o menu do terminal para uma janela GUI interativa em WPF/XAML, utilizando os conceitos demonstrados em `pop-up-dialogue.ps1` (Concluído).
2.  **Registro de Logs**: Criar logs detalhados das instalações com carimbo de data/hora salvos em um diretório local.
3.  **Tratamento de Exceções**: Adicionar verificações avançadas de rede e tratamento de erros caso o `winget` falhe ao acessar repositórios.
