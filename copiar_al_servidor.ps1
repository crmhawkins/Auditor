# Script PowerShell para copiar archivos al servidor
# Uso: .\copiar_al_servidor.ps1 root@serveria:/srv/monitor

param(
    [Parameter(Mandatory=$true)]
    [string]$Destino
)

Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "COPIANDO ARCHIVOS AL SERVIDOR" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "Destino: $Destino" -ForegroundColor Yellow
Write-Host ""

$archivos = @(
    "auditor.py",
    "config.py",
    "email_sender.py",
    "monitor_ia_local.py",
    "monitor_ollama.py",
    "requirements.txt",
    "run_auditor.sh",
    "run_service.sh",
    "run_service.py",
    "env.example",
    "verificar_archivos.sh",
    "setup.sh",
    "install.py",
    "test_install.py",
    "auditor-ia.service"
)

Write-Host "Copiando archivos..." -ForegroundColor Green
foreach ($archivo in $archivos) {
    if (Test-Path $archivo) {
        Write-Host "  Copiando $archivo..." -ForegroundColor Gray
        scp $archivo $Destino/
    } else {
        Write-Host "  ⚠️  $archivo no encontrado (saltando)" -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "✓ Archivos copiados" -ForegroundColor Green
Write-Host ""
Write-Host "Ahora en el servidor, ejecuta:" -ForegroundColor Cyan
Write-Host "  cd /srv/monitor" -ForegroundColor White
Write-Host "  chmod +x run_auditor.sh run_service.sh verificar_archivos.sh setup.sh" -ForegroundColor White
Write-Host "  bash setup.sh" -ForegroundColor White
