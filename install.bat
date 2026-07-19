@echo off
title Apps Installer
cls
echo =========================================================
echo            INICIANDO INSTALADOR DE APLICATIVOS
echo =========================================================
echo.
echo Verificando permissoes de Administrador...
net session >nul 2>&1
if %errorLevel% == 0 (
    echo [OK] Executando com privilegios administrativos.
) else (
    echo [AVISO] Este script nao esta rodando como Administrador.
    echo Alguns programas podem solicitar confirmacao do UAC durante a instalacao.
    echo Para evitar isso, feche e execute o install.bat como Administrador.
    echo.
)

:: Executa o script do PowerShell contornando as politicas de execucao
powershell -ExecutionPolicy Bypass -File "%~dp0apps.ps1"

echo.
echo =========================================================
echo            PROCESSO FINALIZADO
echo =========================================================
echo Pressione qualquer tecla para fechar esta janela...
pause > nul
