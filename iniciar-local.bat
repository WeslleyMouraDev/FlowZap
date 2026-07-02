@echo off
setlocal EnableDelayedExpansion

title FlowZapPro - Inicializador local
cd /d "%~dp0"

echo.
echo ========================================
echo  FlowZapPro / WACRM - Inicializador local
echo ========================================
echo.

where node >nul 2>nul
if errorlevel 1 (
  echo [ERRO] Node.js nao foi encontrado no PATH.
  echo Instale Node.js 20 ou superior e execute este arquivo novamente.
  echo https://nodejs.org/
  pause
  exit /b 1
)

for /f "usebackq delims=" %%v in (`node -p "process.versions.node.split('.')[0]"`) do set NODE_MAJOR=%%v
if "%NODE_MAJOR%"=="" (
  echo [ERRO] Nao foi possivel detectar a versao do Node.js.
  pause
  exit /b 1
)

if %NODE_MAJOR% LSS 20 (
  echo [ERRO] Este projeto exige Node.js 20 ou superior.
  echo Versao atual:
  node -v
  pause
  exit /b 1
)

where npm >nul 2>nul
if errorlevel 1 (
  echo [ERRO] npm nao foi encontrado no PATH.
  echo Reinstale Node.js com npm incluso.
  pause
  exit /b 1
)

echo [OK] Node:
node -v
echo [OK] npm:
npm -v
echo.

if not exist "package.json" (
  echo [ERRO] package.json nao encontrado.
  echo Execute este arquivo a partir da pasta raiz do projeto.
  pause
  exit /b 1
)

if not exist ".env.local" (
  echo [INFO] .env.local nao encontrado.
  if exist ".env.local.example" (
    copy ".env.local.example" ".env.local" >nul
    echo [OK] Criado .env.local a partir de .env.local.example.
    echo.
    echo Antes de iniciar, preencha .env.local com Supabase, WhatsApp e chaves necessarias.
    echo.
    set /p START_NOW="Ja configurou o .env.local e quer iniciar agora? Digite S para continuar: "
    if /i not "!START_NOW!"=="S" (
      echo.
      echo Abra .env.local, preencha as variaveis e execute iniciar-local.bat novamente.
      pause
      exit /b 0
    )
  ) else (
    echo [AVISO] .env.local.example nao encontrado. Crie .env.local manualmente.
    pause
    exit /b 1
  )
)

if not exist "node_modules" (
  echo [INFO] Dependencias nao instaladas. Executando npm install...
  echo.
  call npm install
  if errorlevel 1 (
    echo.
    echo [ERRO] npm install falhou.
    pause
    exit /b 1
  )
) else (
  echo [OK] node_modules encontrado. Pulando npm install.
)

echo.
echo [INFO] Iniciando servidor de desenvolvimento...
echo [INFO] Acesse: http://localhost:3000
echo [INFO] Pressione Ctrl+C para parar.
echo.

call npm run dev

echo.
echo [INFO] Servidor encerrado.
pause
