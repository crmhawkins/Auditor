#!/bin/bash

# Script para ejecutar el auditor con el entorno virtual activado

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR"

# Activar entorno virtual
if [ -d "venv" ]; then
    source venv/bin/activate
    echo "Entorno virtual activado"
else
    echo "⚠️  No se encontró el entorno virtual. Ejecuta setup.sh primero."
    exit 1
fi

# Ejecutar el auditor
python auditor.py

# Desactivar entorno virtual al salir
deactivate
