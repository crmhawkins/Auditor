#!/bin/bash

# Script para crear todos los archivos necesarios directamente en el servidor
# Útil si no tienes acceso SCP o prefieres crear los archivos directamente

echo "============================================================"
echo "CREANDO ARCHIVOS DEL SISTEMA DE AUDITORÍA"
echo "============================================================"
echo ""

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR"

# Verificar si estamos en el directorio correcto
if [ ! -f "requirements.txt" ]; then
    echo "⚠️  No se encontró requirements.txt. Asegúrate de estar en el directorio correcto."
    exit 1
fi

echo "Este script creará los archivos principales del sistema."
echo "Los archivos se crearán en: $SCRIPT_DIR"
echo ""
read -p "¿Continuar? (s/N): " respuesta
if [ "$respuesta" != "s" ] && [ "$respuesta" != "S" ]; then
    echo "Cancelado."
    exit 0
fi

echo ""
echo "Para crear los archivos, necesitas tener acceso al repositorio Git"
echo "o copiar los archivos manualmente."
echo ""
echo "OPCIÓN RECOMENDADA: Clonar desde Git"
echo ""
echo "Si tienes el repositorio en Git, ejecuta:"
echo "  cd /srv"
echo "  git clone <url-del-repositorio> monitor"
echo "  cd monitor"
echo "  bash setup.sh"
echo ""
echo "Si no tienes Git, copia los archivos usando uno de estos métodos:"
echo ""
echo "1. Desde tu máquina Windows (PowerShell):"
echo "   .\\copiar_al_servidor.ps1 root@serveria:/srv/monitor"
echo ""
echo "2. Usando WinSCP o FileZilla (interfaz gráfica)"
echo ""
echo "3. Crear los archivos manualmente copiando el contenido de cada uno"
echo ""
