# Apps Installer Script
# Automatiza a instalação de programas do apps.json com interface gráfica WPF

$ErrorActionPreference = "Continue"

# Carrega assemblies necessários para a interface gráfica (WPF)
try {
    Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase -ErrorAction Stop
} catch {
    Write-Host "Erro ao carregar os componentes gráficos (WPF) do Windows." -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    exit 1
}

# Caminho do arquivo de configuração
$configPath = Join-Path $PSScriptRoot "apps.json"

if (-not (Test-Path $configPath)) {
    Write-Error "Arquivo de configuração 'apps.json' não encontrado em: $configPath"
    exit 1
}

# Carrega e valida o JSON
try {
    $config = Get-Content -Raw -Path $configPath -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop
} catch {
    Write-Host "Erro ao ler ou processar o arquivo 'apps.json':" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    exit 1
}

# Verifica se o winget está instalado
$winget = Get-Command winget -ErrorAction SilentlyContinue
if (-not $winget) {
    Write-Warning "O gerenciador de pacotes 'winget' não foi encontrado neste sistema."
    Write-Warning "Instalações de aplicativos estarão desabilitadas (apenas downloads serão permitidos)."
    $hasWinget = $false
} else {
    $hasWinget = $true
}

# Mensagem de carregamento no console antes de abrir a janela
Clear-Host
Write-Host "=========================================================" -ForegroundColor Cyan
Write-Host "            INSTALADOR DE APLICATIVOS                    " -ForegroundColor Cyan
Write-Host "=========================================================" -ForegroundColor Cyan
Write-Host "Verificando o status atual do sistema..." -ForegroundColor White
Write-Host "Checando programas instalados. Por favor, aguarde..." -ForegroundColor Gray

# Definição do XAML para a Interface Gráfica (moderna, limpa e minimalista)
$xamlString = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        Title="Instalador de Aplicativos" Height="520" Width="460" WindowStartupLocation="CenterScreen" Background="#F8FAFC" ResizeMode="NoResize">
    <Grid Margin="15">
        <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>
        
        <!-- Cabeçalho -->
        <StackPanel Grid.Row="0" Margin="0,0,0,12">
            <TextBlock Text="Apps Installer" FontSize="22" FontWeight="Bold" Foreground="#0F172A"/>
            <TextBlock Text="Marque os softwares que deseja instalar ou baixar no PC." FontSize="12" Foreground="#64748B" Margin="0,2,0,0"/>
        </StackPanel>
        
        <!-- Conteúdo principal (Abas) -->
        <TabControl Grid.Row="1" Background="White" BorderBrush="#E2E8F0" BorderThickness="1">
            <!-- Aba de Aplicativos Winget -->
            <TabItem Header="Aplicativos (Winget)" FontSize="12" Padding="12,5" FontWeight="SemiBold">
                <Grid Margin="10">
                    <ScrollViewer VerticalScrollBarVisibility="Auto">
                        <StackPanel Name="AppListPanel"/>
                    </ScrollViewer>
                </Grid>
            </TabItem>
            
            <!-- Aba de Binários avulsos -->
            <TabItem Header="Binários Avulsos (.exe)" FontSize="12" Padding="12,5" FontWeight="SemiBold">
                <Grid Margin="10">
                    <ScrollViewer VerticalScrollBarVisibility="Auto">
                        <StackPanel Name="BinListPanel"/>
                    </ScrollViewer>
                </Grid>
            </TabItem>
        </TabControl>
        
        <!-- Rodapé (Ações) -->
        <Grid Grid.Row="2" Margin="0,15,0,0">
            <Grid.ColumnDefinitions>
                <ColumnDefinition Width="Auto"/>
                <ColumnDefinition Width="*"/>
                <ColumnDefinition Width="Auto"/>
            </Grid.ColumnDefinitions>
            
            <!-- Seleção em lote -->
            <StackPanel Grid.Column="0" Orientation="Horizontal">
                <Button Name="BtnSelectAll" Content="Marcar Todos" Width="100" Height="30" Background="#F1F5F9" Foreground="#334155" FontWeight="SemiBold" BorderThickness="0" Margin="0,0,6,0" Cursor="Hand"/>
                <Button Name="BtnClearAll" Content="Desmarcar Todos" Width="110" Height="30" Background="#F1F5F9" Foreground="#334155" FontWeight="SemiBold" BorderThickness="0" Cursor="Hand"/>
            </StackPanel>
            
            <!-- Execução e Fechamento -->
            <StackPanel Grid.Column="2" Orientation="Horizontal">
                <Button Name="BtnInstall" Content="Instalar / Baixar" Width="120" Height="30" Background="#2563EB" Foreground="White" FontWeight="Bold" BorderThickness="0" Margin="0,0,6,0" Cursor="Hand" IsDefault="True"/>
                <Button Name="BtnCancel" Content="Cancelar" Width="70" Height="30" Background="#E2E8F0" Foreground="#475569" FontWeight="SemiBold" BorderThickness="0" Cursor="Hand" IsCancel="True"/>
            </StackPanel>
        </Grid>
    </Grid>
</Window>
"@

# Carrega a Janela WPF a partir do XAML
$window = [System.Windows.Markup.XamlReader]::Parse($xamlString)

# Captura referências dos elementos XAML
$appListPanel = $window.FindName("AppListPanel")
$binListPanel = $window.FindName("BinListPanel")
$btnSelectAll = $window.FindName("BtnSelectAll")
$btnClearAll = $window.FindName("BtnClearAll")
$btnInstall = $window.FindName("BtnInstall")
$btnCancel = $window.FindName("BtnCancel")

# Listas para rastrear os checkboxes criados
$appCheckboxes = @()
$binCheckboxes = @()

# Popula dinamicamente a lista de Aplicativos (Winget)
if ($config.apps) {
    foreach ($app in $config.apps) {
        $cb = New-Object System.Windows.Controls.CheckBox
        $cb.Margin = "4,6,4,6"
        $cb.FontSize = 13
        $cb.Cursor = [System.Windows.Input.Cursors]::Hand
        $cb.Tag = $app
        
        # Formata string de versão se disponível
        $versionStr = ""
        if ($app.version) {
            $versionStr = " (v$($app.version))"
        }
        
        # Checa status de instalação atual
        $isInstalled = $false
        if ($hasWinget) {
            & winget list --exact --id $app.id --accept-source-agreements > $null 2>&1
            $isInstalled = ($LASTEXITCODE -eq 0)
        }
        
        if ($isInstalled) {
            $cb.Content = "$($app.name)$versionStr (Já instalado)"
            $cb.IsChecked = $false
            $cb.Foreground = [System.Windows.Media.Brushes]::Gray
        } else {
            $cb.Content = "$($app.name)$versionStr"
            $cb.IsChecked = $true
            $cb.Foreground = [System.Windows.Media.Brushes]::Black
        }
        
        $appListPanel.Children.Add($cb) | Out-Null
        $appCheckboxes += $cb
    }
}

# Popula dinamicamente a lista de Binários avulsos
if ($config.binaries) {
    foreach ($bin in $config.binaries) {
        $cb = New-Object System.Windows.Controls.CheckBox
        $cb.Margin = "4,6,4,6"
        $cb.FontSize = 13
        $cb.Cursor = [System.Windows.Input.Cursors]::Hand
        $cb.Tag = $bin
        $cb.IsChecked = $true
        
        # Extrai domínio do link de download
        $hostName = ""
        try {
            $uriObj = [System.Uri]$bin.uri
            $hostName = " (de $($uriObj.Host))"
        } catch {}
        
        $cb.Content = "$($bin.name)$hostName"
        $cb.Foreground = [System.Windows.Media.Brushes]::Black
        
        $binListPanel.Children.Add($cb) | Out-Null
        $binCheckboxes += $cb
    }
}

# Variáveis script para coletar os resultados da seleção
$script:proceed = $false
$script:selectedApps = @()
$script:selectedBinaries = @()

# Eventos dos Botões
$btnSelectAll.Add_Click({
    foreach ($cb in $appCheckboxes) { $cb.IsChecked = $true }
    foreach ($cb in $binCheckboxes) { $cb.IsChecked = $true }
})

$btnClearAll.Add_Click({
    foreach ($cb in $appCheckboxes) { $cb.IsChecked = $false }
    foreach ($cb in $binCheckboxes) { $cb.IsChecked = $false }
})

$btnCancel.Add_Click({
    $window.Close()
})

$btnInstall.Add_Click({
    foreach ($cb in $appCheckboxes) {
        if ($cb.IsChecked -eq $true) {
            $script:selectedApps += $cb.Tag
        }
    }
    foreach ($cb in $binCheckboxes) {
        if ($cb.IsChecked -eq $true) {
            $script:selectedBinaries += $cb.Tag
        }
    }
    $script:proceed = $true
    $window.Close()
})

# Abre a janela gráfica
$window.ShowDialog() | Out-Null

# Processa as instalações no console com base na seleção da interface gráfica
if ($script:proceed) {
    Clear-Host
    Write-Host "=========================================================" -ForegroundColor Cyan
    Write-Host "            EXECUTANDO INSTALACOES SELECIONADAS          " -ForegroundColor Cyan
    Write-Host "=========================================================" -ForegroundColor Cyan
    
    # 1. Aplicativos Winget
    if ($script:selectedApps.Count -gt 0) {
        Write-Host "`n--- Instalando Aplicativos via Winget ($($script:selectedApps.Count) selecionados) ---" -ForegroundColor Cyan
        foreach ($app in $script:selectedApps) {
            Write-Host "Instalando $($app.name) ($($app.id))..." -ForegroundColor Cyan
            
            $installArgs = @("install", "--exact", "--id", $app.id, "--accept-package-agreements", "--accept-source-agreements")
            if ($app.version) {
                $installArgs += @("--version", $app.version)
            }
            $installArgs += @("--silent")
            
            & winget $installArgs
            
            if ($LASTEXITCODE -eq 0) {
                Write-Host "✅ $($app.name) instalado com sucesso!" -ForegroundColor Green
            } else {
                Write-Warning "❌ Falha ao instalar $($app.name). Código de saída: $LASTEXITCODE"
            }
        }
    } else {
        Write-Host "`nNenhum aplicativo Winget foi selecionado para instalacao." -ForegroundColor Gray
    }
    
    # 2. Binários avulsos
    if ($script:selectedBinaries.Count -gt 0) {
        Write-Host "`n--- Baixando Binarios Avulsos ($($script:selectedBinaries.Count) selecionados) ---" -ForegroundColor Cyan
        foreach ($bin in $script:selectedBinaries) {
            Write-Host "Baixando $($bin.name)..." -ForegroundColor Cyan
            $outputPath = Join-Path $PSScriptRoot $bin.name
            
            try {
                Invoke-WebRequest -Uri $bin.uri -OutFile $outputPath -UseBasicParsing -ErrorAction Stop
                Write-Host "✅ Download de $($bin.name) concluido com sucesso!" -ForegroundColor Green
            } catch {
                Write-Warning "❌ Erro ao baixar $($bin.name): $_"
            }
        }
    } else {
        Write-Host "`nNenhum binario avulso foi selecionado para download." -ForegroundColor Gray
    }
    
    Write-Host "`n=========================================================" -ForegroundColor Green
    Write-Host "            PROCESSO CONCLUIDO COM SUCESSO               " -ForegroundColor Green
    Write-Host "=========================================================" -ForegroundColor Green
} else {
    Write-Host "`nInstalacao cancelada pelo usuario. Nenhuma modificacao foi feita." -ForegroundColor Yellow
}
