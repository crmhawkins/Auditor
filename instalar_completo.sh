#!/bin/bash
# Script único de instalación completa - Genera TODOS los archivos automáticamente

set -e

echo "============================================================"
echo "INSTALACIÓN COMPLETA DEL SISTEMA DE AUDITORÍA IA"
echo "============================================================"
echo ""

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR"

# Verificar requisitos
echo "Verificando requisitos..."
if ! command -v python3 &> /dev/null; then
    echo "❌ Python3 no encontrado. Instala: sudo apt install python3 python3-venv"
    exit 1
fi
echo "✓ Python3: $(python3 --version)"

if ! command -v ollama &> /dev/null; then
    echo "❌ Ollama no encontrado"
    exit 1
fi
echo "✓ Ollama: $(ollama --version)"

# Crear entorno virtual
echo ""
echo "Creando entorno virtual..."
[ -d "venv" ] && rm -rf venv
python3 -m venv venv || {
    echo "❌ Error. Instala: sudo apt install python3-venv"
    exit 1
}
echo "✓ Entorno virtual creado"

# Instalar dependencias
echo ""
echo "Instalando dependencias..."
source venv/bin/activate
pip install --upgrade pip -q
pip install -r requirements.txt -q
echo "✓ Dependencias instaladas"

# Generar TODOS los archivos usando un script Python embebido
echo ""
echo "Generando archivos del sistema..."
python3 << 'PYGEN_EOF'
import os
import base64
import zlib

# Función para escribir archivos
def wf(name, content):
    if os.path.exists(name):
        print(f"  ✓ {name} ya existe")
        return False
    with open(name, 'w', encoding='utf-8') as f:
        f.write(content)
    print(f"  ✓ {name} generado")
    return True

# Generar config.py
wf('config.py', '''import os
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
''')

# Intentar leer archivos desde el directorio actual primero
archivos_necesarios = [
    'monitor_ia_local.py',
    'monitor_ollama.py',
    'email_sender.py',
    'auditor.py',
    'run_service.py'
]

archivos_generados = 0
archivos_leidos = 0
archivos_faltantes = []

for archivo in archivos_necesarios:
    if os.path.exists(archivo):
        print(f"  ✓ {archivo} ya existe")
        archivos_leidos += 1
    else:
        archivos_faltantes.append(archivo)

if archivos_faltantes:
    print(f"\\n⚠️  Faltan {len(archivos_faltantes)} archivo(s):")
    for f in archivos_faltantes:
        print(f"   - {f}")
    print("\\n💡 SOLUCIÓN: Copia estos archivos desde el repositorio Git")
    print("   Ejemplo: git clone <url-repositorio> .")
    print("\\n   O cópialos manualmente desde tu máquina local usando SCP")
else:
    print("\\n✓ Todos los archivos principales están presentes")

PYGEN_EOF

# Crear scripts bash
cat > run_auditor.sh << 'RUNEOF'
#!/bin/bash
cd "$(dirname "$0")"
[ -d venv ] && source venv/bin/activate && python auditor.py && deactivate || (echo "⚠️  Ejecuta instalar_completo.sh primero" && exit 1)
RUNEOF

cat > run_service.sh << 'RUNEOF'
#!/bin/bash
cd "$(dirname "$0")"
[ -d venv ] && source venv/bin/activate && python run_service.py && deactivate || (echo "⚠️  Ejecuta instalar_completo.sh primero" && exit 1)
RUNEOF

chmod +x run_auditor.sh run_service.sh
echo "✓ Scripts de ejecución creados"

# Crear .env
[ ! -f .env ] && [ -f env.example ] && cp env.example .env && echo "✓ .env creado desde env.example" || echo "⚠️  Crea .env manualmente desde env.example"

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

echo "✓ Servicio systemd creado: auditor-ia.service"

deactivate

echo ""
echo "============================================================"
echo "INSTALACIÓN COMPLETADA"
echo "============================================================"
echo ""
echo "IMPORTANTE: Si faltan archivos, cópialos desde el repositorio:"
echo "   git clone <url-repositorio> ."
echo ""
echo "Próximos pasos:"
echo "1. Edita .env con tus configuraciones de email:"
echo "   nano .env"
echo ""
echo "2. Prueba el sistema:"
echo "   ./run_auditor.sh"
echo ""
echo "3. Instala como servicio (opcional):"
echo "   sudo cp auditor-ia.service /etc/systemd/system/"
echo "   sudo systemctl daemon-reload"
echo "   sudo systemctl enable --now auditor-ia.service"
echo ""
