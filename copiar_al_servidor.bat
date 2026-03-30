@echo off
REM Script para copiar archivos al servidor desde Windows
REM Uso: copiar_al_servidor.bat usuario@servidor:/ruta/destino

if "%1"=="" (
    echo Uso: copiar_al_servidor.bat usuario@servidor:/ruta/destino
    echo Ejemplo: copiar_al_servidor.bat root@serveria:/srv/monitor
    exit /b 1
)

set DESTINO=%1

echo ============================================================
echo COPIANDO ARCHIVOS AL SERVIDOR
echo ============================================================
echo Destino: %DESTINO%
echo.

echo Copiando archivos principales...
scp auditor.py %DESTINO%/
scp config.py %DESTINO%/
scp email_sender.py %DESTINO%/
scp monitor_ia_local.py %DESTINO%/
scp monitor_ollama.py %DESTINO%/
scp requirements.txt %DESTINO%/

echo.
echo Copiando scripts de ejecucion...
scp run_auditor.sh %DESTINO%/
scp run_service.sh %DESTINO%/
scp run_service.py %DESTINO%/

echo.
echo Copiando archivos de configuracion...
scp env.example %DESTINO%/

echo.
echo Copiando scripts de instalacion...
scp verificar_archivos.sh %DESTINO%/
scp setup.sh %DESTINO%/
scp install.py %DESTINO%/
scp test_install.py %DESTINO%/
scp auditor-ia.service %DESTINO%/

echo.
echo ============================================================
echo ARCHIVOS COPIADOS
echo ============================================================
echo.
echo Ahora en el servidor, ejecuta:
echo   cd /srv/monitor
echo   chmod +x run_auditor.sh run_service.sh verificar_archivos.sh setup.sh
echo   bash setup.sh
