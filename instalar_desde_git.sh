#!/bin/bash

# Script para instalar el sistema desde un repositorio Git

echo "============================================================"
echo "INSTALACIÓN DESDE REPOSITORIO GIT"
echo "============================================================"
echo ""

# Solicitar URL del repositorio
if [ -z "$1" ]; then
    echo "Uso: bash instalar_desde_git.sh <url-del-repositorio>"
    echo "Ejemplo: bash instalar_desde_git.sh https://github.com/usuario/repositorio.git"
    echo ""
    read -p "URL del repositorio Git: " REPO_URL
else
    REPO_URL="$1"
fi

if [ -z "$REPO_URL" ]; then
    echo "❌ No se proporcionó URL del repositorio"
    exit 1
fi

INSTALL_DIR="/srv/monitor"

echo "Repositorio: $REPO_URL"
echo "Directorio de instalación: $INSTALL_DIR"
echo ""

# Verificar si el directorio ya existe
if [ -d "$INSTALL_DIR" ]; then
    echo "⚠️  El directorio $INSTALL_DIR ya existe."
    read -p "¿Deseas eliminarlo y empezar de nuevo? (s/N): " respuesta
    if [ "$respuesta" = "s" ] || [ "$respuesta" = "S" ]; then
        echo "Eliminando directorio existente..."
        rm -rf "$INSTALL_DIR"
    else
        echo "Usando directorio existente. Asegúrate de que esté actualizado."
    fi
fi

# Clonar el repositorio
echo "Clonando repositorio..."
if [ -d "$INSTALL_DIR" ]; then
    cd "$INSTALL_DIR"
    if [ -d ".git" ]; then
        echo "Actualizando repositorio existente..."
        git pull
    else
        echo "El directorio existe pero no es un repositorio Git."
        exit 1
    fi
else
    git clone "$REPO_URL" "$INSTALL_DIR"
    if [ $? -ne 0 ]; then
        echo "❌ Error al clonar el repositorio"
        exit 1
    fi
    cd "$INSTALL_DIR"
fi

echo "✓ Repositorio clonado/actualizado"
echo ""

# Ejecutar setup
echo "Ejecutando instalación..."
bash setup.sh

if [ $? -eq 0 ]; then
    echo ""
    echo "============================================================"
    echo "INSTALACIÓN COMPLETADA"
    echo "============================================================"
    echo ""
    echo "Próximos pasos:"
    echo "1. Configura el archivo .env:"
    echo "   cd $INSTALL_DIR"
    echo "   cp env.example .env"
    echo "   nano .env"
    echo ""
    echo "2. Prueba el sistema:"
    echo "   source venv/bin/activate"
    echo "   python auditor.py"
else
    echo "❌ Error durante la instalación"
    exit 1
fi
