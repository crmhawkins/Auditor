#!/bin/bash

echo "============================================================"
echo "INSTALACIÓN DEL SISTEMA DE AUDITORÍA IA"
echo "============================================================"
echo ""

# Verificar que estamos en el directorio correcto
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR"

# Verificar Python
if ! command -v python3 &> /dev/null; then
    echo "❌ Python3 no encontrado. Por favor instálalo primero."
    exit 1
fi

echo "✓ Python3 encontrado: $(python3 --version)"

# Verificar Ollama
if ! command -v ollama &> /dev/null; then
    echo "❌ Ollama no encontrado. Por favor instálalo primero."
    exit 1
fi

echo "✓ Ollama encontrado: $(ollama --version)"

# Crear entorno virtual
echo ""
echo "Creando entorno virtual de Python..."
if [ -d "venv" ]; then
    echo "⚠️  El entorno virtual ya existe. ¿Deseas recrearlo? (s/N)"
    read -r respuesta
    if [ "$respuesta" = "s" ] || [ "$respuesta" = "S" ]; then
        rm -rf venv
        python3 -m venv venv
    fi
else
    python3 -m venv venv
fi

if [ $? -ne 0 ]; then
    echo "❌ Error al crear entorno virtual. ¿Tienes python3-venv instalado?"
    echo "   Instala con: sudo apt install python3-venv"
    exit 1
fi

echo "✓ Entorno virtual creado"

# Activar entorno virtual e instalar dependencias
echo ""
echo "Instalando dependencias de Python en el entorno virtual..."
source venv/bin/activate
pip install --upgrade pip
pip install -r requirements.txt

if [ $? -ne 0 ]; then
    echo "❌ Error al instalar dependencias"
    exit 1
fi

echo "✓ Dependencias instaladas en el entorno virtual"
deactivate

# Crear archivo .env si no existe
if [ ! -f .env ]; then
    if [ -f env.example ]; then
        cp env.example .env
        echo "✓ Archivo .env creado desde env.example"
        echo "⚠️  IMPORTANTE: Edita el archivo .env con tus configuraciones"
    else
        echo "⚠️  No se encontró env.example. Crea el archivo .env manualmente"
    fi
else
    echo "✓ El archivo .env ya existe"
fi

# Crear servicio systemd
echo ""
echo "Creando servicio systemd..."
SERVICE_FILE="auditor-ia.service"
USER=$(whoami)
PYTHON_PATH="$SCRIPT_DIR/venv/bin/python"

cat > "$SERVICE_FILE" << EOF
[Unit]
Description=Sistema de Auditoría IA - Monitoreo de Ollama
After=network.target

[Service]
Type=simple
User=$USER
WorkingDirectory=$SCRIPT_DIR
Environment="PATH=$PATH"
ExecStart=$PYTHON_PATH $SCRIPT_DIR/auditor.py
Restart=always
RestartSec=10
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
EOF

echo "✓ Archivo de servicio creado: $SERVICE_FILE"
echo ""
echo "Para instalar el servicio, ejecuta:"
echo "  sudo cp $SERVICE_FILE /etc/systemd/system/"
echo "  sudo systemctl daemon-reload"
echo "  sudo systemctl enable auditor-ia.service"
echo "  sudo systemctl start auditor-ia.service"
echo ""
echo "Para ver el estado:"
echo "  sudo systemctl status auditor-ia.service"
echo "  sudo journalctl -u auditor-ia.service -f"

echo ""
echo "============================================================"
echo "INSTALACIÓN COMPLETADA"
echo "============================================================"
echo ""
echo "Próximos pasos:"
echo "1. Edita el archivo .env con tus configuraciones"
echo "2. Activa el entorno virtual y prueba el sistema:"
echo "   source venv/bin/activate"
echo "   python auditor.py"
echo "   (o usa: ./run_auditor.sh)"
echo "3. Si funciona, instala el servicio systemd"
echo ""
echo "NOTA: Para ejecutar el sistema, siempre activa el entorno virtual primero:"
echo "   source venv/bin/activate"