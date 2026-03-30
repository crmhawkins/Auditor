@echo off
echo ============================================================
echo INSTALACION DEL SISTEMA DE AUDITORIA IA
echo ============================================================
echo.

REM Verificar Python
python --version >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Python no encontrado. Por favor instalalo primero.
    exit /b 1
)
echo [OK] Python encontrado
python --version

REM Verificar Ollama
ollama --version >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Ollama no encontrado. Por favor instalalo primero.
    exit /b 1
)
echo [OK] Ollama encontrado
ollama --version

echo.
echo Instalando dependencias de Python...
python -m pip install -r requirements.txt
if errorlevel 1 (
    echo [ERROR] Error al instalar dependencias
    exit /b 1
)
echo [OK] Dependencias instaladas

REM Crear archivo .env si no existe
if not exist .env (
    if exist env.example (
        copy env.example .env
        echo [OK] Archivo .env creado desde env.example
        echo [IMPORTANTE] Edita el archivo .env con tus configuraciones
    ) else (
        echo [ADVERTENCIA] No se encontro env.example. Crea el archivo .env manualmente
    )
) else (
    echo [OK] El archivo .env ya existe
)

echo.
echo ============================================================
echo INSTALACION COMPLETADA
echo ============================================================
echo.
echo Proximos pasos:
echo 1. Edita el archivo .env con tus configuraciones
echo 2. Prueba el sistema: python auditor.py
echo 3. Para ejecutar como servicio: python run_service.py
echo    O usa el Task Scheduler de Windows para ejecutarlo al inicio
echo.
pause
