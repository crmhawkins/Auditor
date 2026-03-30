#!/bin/bash
# Versión completa de setup.sh que genera todos los archivos automáticamente

echo "============================================================"
echo "INSTALACIÓN COMPLETA DEL SISTEMA DE AUDITORÍA IA"
echo "============================================================"
echo ""

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR"

# Verificar Python
if ! command -v python3 &> /dev/null; then
    echo "❌ Python3 no encontrado"
    exit 1
fi

echo "✓ Python3: $(python3 --version)"

# Verificar Ollama
if ! command -v ollama &> /dev/null; then
    echo "❌ Ollama no encontrado"
    exit 1
fi

echo "✓ Ollama: $(ollama --version)"

# Crear venv
echo ""
echo "Creando entorno virtual..."
[ -d "venv" ] && rm -rf venv
python3 -m venv venv || (echo "❌ Instala python3-venv: sudo apt install python3-venv" && exit 1)

source venv/bin/activate
pip install --upgrade pip -q
pip install -r requirements.txt -q
echo "✓ Dependencias instaladas"

# Generar archivos usando Python (lee desde archivos locales si existen)
echo ""
echo "Generando archivos del sistema..."
python3 generar_archivos.py 2>/dev/null || bash generar_archivos.sh 2>/dev/null || {
    echo "⚠️  No se pudo generar archivos automáticamente"
    echo "   Copia los archivos desde el repositorio Git"
}

# Crear scripts
cat > run_auditor.sh << 'EOF'
#!/bin/bash
cd "$(dirname "$0")" && [ -d venv ] && source venv/bin/activate && python auditor.py && deactivate
EOF

cat > run_service.sh << 'EOF'
#!/bin/bash
cd "$(dirname "$0")" && [ -d venv ] && source venv/bin/activate && python run_service.py && deactivate
EOF

chmod +x run_auditor.sh run_service.sh

# Crear .env
[ ! -f .env ] && [ -f env.example ] && cp env.example .env && echo "✓ .env creado"

# Crear servicio systemd
cat > auditor-ia.service << EOF
[Unit]
Description=Sistema de Auditoría IA
After=network.target
[Service]
Type=simple
User=$(whoami)
WorkingDirectory=$SCRIPT_DIR
ExecStart=$SCRIPT_DIR/venv/bin/python $SCRIPT_DIR/auditor.py
Restart=always
RestartSec=10
[Install]
WantedBy=multi-user.target
EOF

deactivate

echo ""
echo "============================================================"
echo "INSTALACIÓN COMPLETADA"
echo "============================================================"
echo ""
echo "1. Edita .env con tus configuraciones"
echo "2. Prueba: ./run_auditor.sh"
echo "3. Instala servicio: sudo cp auditor-ia.service /etc/systemd/system/ && sudo systemctl enable --now auditor-ia.service"
