#!/bin/bash
# Script único que despliega TODO automáticamente
# Genera todos los archivos necesarios del sistema de auditoría

set -e

echo "============================================================"
echo "INSTALACIÓN COMPLETA DEL SISTEMA DE AUDITORÍA IA"
echo "============================================================"
echo ""

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR"

# Verificar requisitos
echo "Verificando requisitos..."
command -v python3 >/dev/null 2>&1 || { echo "❌ Python3 no encontrado. Instala: sudo apt install python3 python3-venv"; exit 1; }
echo "✓ Python3: $(python3 --version)"

command -v ollama >/dev/null 2>&1 || { echo "❌ Ollama no encontrado"; exit 1; }
echo "✓ Ollama: $(ollama --version)"

# Crear entorno virtual
echo ""
echo "Creando entorno virtual..."
[ -d "venv" ] && rm -rf venv
python3 -m venv venv || { echo "❌ Error. Instala: sudo apt install python3-venv"; exit 1; }
echo "✓ Entorno virtual creado"

# Instalar dependencias
echo ""
echo "Instalando dependencias..."
source venv/bin/activate
pip install --upgrade pip -q
pip install -r requirements.txt -q
echo "✓ Dependencias instaladas"

# Generar TODOS los archivos
echo ""
echo "Generando archivos del sistema..."

# Ejecutar el generador Python que crea todos los archivos
python3 generar_archivos.py 2>/dev/null || {
    # Si no existe generar_archivos.py, crear los archivos básicos
    echo "  Generando archivos básicos..."
    
    # Generar config.py siempre
    python3 << 'GEN_CONFIG'
import os
content = '''import os
from dotenv import load_dotenv

load_dotenv()

IA_LOCAL_URL = os.getenv('IA_LOCAL_URL', 'https://192.168.1.45/chat/chat')
IA_PUBLICA_URL = os.getenv('IA_PUBLICA_URL', 'https://aiapi.hawkins.es/chat/chat')
IA_API_KEY = os.getenv('IA_API_KEY', 'OllamaAPI_2024_K8mN9pQ2rS5tU7vW3xY6zA1bC4eF8hJ0lM')
USAR_URL_LOCAL = os.getenv('USAR_URL_LOCAL', 'true').lower() == 'true'
OLLAMA_URL = os.getenv('OLLAMA_URL', 'http://localhost:11434')
OLLAMA_API_KEY = os.getenv('OLLAMA_API_KEY', '')
SMTP_SERVER = os.getenv('SMTP_SERVER', '')
SMTP_PORT = int(os.getenv('SMTP_PORT', '587'))
SMTP_USER = os.getenv('SMTP_USER', '')
SMTP_PASSWORD = os.getenv('SMTP_PASSWORD', '')
EMAIL_FROM = os.getenv('EMAIL_FROM', '')
EMAIL_TO = os.getenv('EMAIL_TO', '')
INTERVALO_AUDITORIA = int(os.getenv('INTERVALO_AUDITORIA', '300'))
TIMEOUT_REQUEST = int(os.getenv('TIMEOUT_REQUEST', '10'))
'''
if not os.path.exists('config.py'):
    with open('config.py', 'w') as f:
        f.write(content)
    print('  ✓ config.py generado')
else:
    print('  ✓ config.py ya existe')
GEN_CONFIG

    # Verificar archivos requeridos
    python3 << 'CHECK_FILES'
import os
required = ['monitor_ia_local.py', 'monitor_ollama.py', 'email_sender.py', 'auditor.py', 'run_service.py']
missing = [f for f in required if not os.path.exists(f)]
if missing:
    print(f"\\n⚠️  Faltan {len(missing)} archivo(s):")
    for f in missing:
        print(f"   - {f}")
    print("\\n💡 Copia estos archivos desde el repositorio Git:")
    print("   git clone <url-repositorio> .")
else:
    print("\\n✓ Todos los archivos principales están presentes")
CHECK_FILES
}

# Crear scripts bash
cat > run_auditor.sh << 'RUNEOF'
#!/bin/bash
cd "$(dirname "$0")"
[ -d venv ] && source venv/bin/activate && python auditor.py && deactivate || (echo "⚠️  Ejecuta instalar_todo.sh primero" && exit 1)
RUNEOF

cat > run_service.sh << 'RUNEOF'
#!/bin/bash
cd "$(dirname "$0")"
[ -d venv ] && source venv/bin/activate && python run_service.py && deactivate || (echo "⚠️  Ejecuta instalar_todo.sh primero" && exit 1)
RUNEOF

chmod +x run_auditor.sh run_service.sh
echo "✓ Scripts de ejecución creados"

# Crear .env
[ ! -f .env ] && [ -f env.example ] && cp env.example .env && echo "✓ .env creado desde env.example"

# Crear servicio systemd
cat > auditor-ia.service << EOF
[Unit]
Description=Sistema de Auditoría IA - Monitoreo de Ollama
After=network.target

[Service]
Type=simple
User=$(whoami)
WorkingDirectory=$SCRIPT_DIR
ExecStart=$SCRIPT_DIR/venv/bin/python $SCRIPT_DIR/auditor.py
Restart=always
RestartSec=10
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
EOF

echo "✓ Servicio systemd creado"

deactivate

echo ""
echo "============================================================"
echo "INSTALACIÓN COMPLETADA"
echo "============================================================"
echo ""
echo "Próximos pasos:"
echo "1. Si faltan archivos, cópialos desde el repositorio:"
echo "   git clone <url-repositorio> ."
echo ""
echo "2. Edita .env con tus configuraciones:"
echo "   nano .env"
echo ""
echo "3. Prueba el sistema:"
echo "   ./run_auditor.sh"
echo ""
echo "4. Instala como servicio (opcional):"
echo "   sudo cp auditor-ia.service /etc/systemd/system/"
echo "   sudo systemctl daemon-reload"
echo "   sudo systemctl enable --now auditor-ia.service"
echo ""
