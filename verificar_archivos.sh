#!/bin/bash

echo "============================================================"
echo "VERIFICACIÓN DE ARCHIVOS DEL SISTEMA DE AUDITORÍA"
echo "============================================================"
echo ""

ARCHIVOS_NECESARIOS=(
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
)

ARCHIVOS_FALTANTES=()

for archivo in "${ARCHIVOS_NECESARIOS[@]}"; do
    if [ -f "$archivo" ]; then
        echo "✓ $archivo"
    else
        echo "✗ $archivo (FALTANTE)"
        ARCHIVOS_FALTANTES+=("$archivo")
    fi
done

echo ""
if [ ${#ARCHIVOS_FALTANTES[@]} -eq 0 ]; then
    echo "✓ Todos los archivos necesarios están presentes"
    echo ""
    echo "Asegúrate de que los scripts tengan permisos de ejecución:"
    echo "  chmod +x run_auditor.sh run_service.sh"
else
    echo "⚠️  Faltan los siguientes archivos:"
    for archivo in "${ARCHIVOS_FALTANTES[@]}"; do
        echo "   - $archivo"
    done
    echo ""
    echo "Copia estos archivos desde el repositorio al servidor."
fi

echo ""
echo "Verificando permisos de ejecución..."
if [ -f "run_auditor.sh" ] && [ ! -x "run_auditor.sh" ]; then
    echo "⚠️  run_auditor.sh no tiene permisos de ejecución"
    echo "   Ejecuta: chmod +x run_auditor.sh"
fi
if [ -f "run_service.sh" ] && [ ! -x "run_service.sh" ]; then
    echo "⚠️  run_service.sh no tiene permisos de ejecución"
    echo "   Ejecuta: chmod +x run_service.sh"
fi

echo ""
echo "============================================================"
