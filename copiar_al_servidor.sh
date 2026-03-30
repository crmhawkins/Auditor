#!/bin/bash

# Script para copiar todos los archivos necesarios al servidor
# Uso: bash copiar_al_servidor.sh usuario@servidor:/ruta/destino

if [ -z "$1" ]; then
    echo "Uso: bash copiar_al_servidor.sh usuario@servidor:/ruta/destino"
    echo "Ejemplo: bash copiar_al_servidor.sh root@serveria:/srv/monitor"
    exit 1
fi

DESTINO="$1"

echo "============================================================"
echo "COPIANDO ARCHIVOS AL SERVIDOR"
echo "============================================================"
echo "Destino: $DESTINO"
echo ""

ARCHIVOS=(
    "auditor.py"
    "config.py"
    "email_sender.py"
    "monitor_ia_local.py"
    "monitor_ollama.py"
    "requirements.txt"
    "run_auditor.sh"
    "run_service.sh"
    "run_service.py"
    "env.example"
    "verificar_archivos.sh"
    "setup.sh"
    "install.py"
    "test_install.py"
    "auditor-ia.service"
)

echo "Copiando archivos..."
for archivo in "${ARCHIVOS[@]}"; do
    if [ -f "$archivo" ]; then
        echo "  Copiando $archivo..."
        scp "$archivo" "$DESTINO/"
    else
        echo "  ⚠️  $archivo no encontrado (saltando)"
    fi
done

echo ""
echo "✓ Archivos copiados"
echo ""
echo "Ahora en el servidor, ejecuta:"
echo "  cd /srv/monitor"
echo "  chmod +x run_auditor.sh run_service.sh verificar_archivos.sh setup.sh"
echo "  bash setup.sh"
