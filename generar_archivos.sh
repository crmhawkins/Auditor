#!/bin/bash
# Script para generar archivos del sistema de auditoría

echo "Generando archivos del sistema..."

# Generar config.py
python3 << 'EOF'
import os

def gen_file(name, content):
    if os.path.exists(name):
        print(f"  ✓ {name} ya existe")
        return False
    with open(name, 'w', encoding='utf-8') as f:
        f.write(content)
    print(f"  ✓ {name} generado")
    return True

# Generar config.py
config = '''import os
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
gen_file('config.py', config)

# Verificar archivos requeridos
required = ['monitor_ia_local.py', 'monitor_ollama.py', 'email_sender.py', 'auditor.py', 'run_service.py']
missing = [f for f in required if not os.path.exists(f)]

if missing:
    print(f"\n⚠️  Faltan {len(missing)} archivo(s). Cópialos desde el repositorio:")
    for f in missing:
        print(f"   - {f}")
    print("\n💡 Usa: git clone <url-repositorio> .")
else:
    print("\n✓ Todos los archivos principales están presentes")
EOF

# Crear scripts bash
cat > run_auditor.sh << 'RUNEOF'
#!/bin/bash
cd "$(dirname "$0")"
[ -d venv ] && source venv/bin/activate && python auditor.py && deactivate || (echo "⚠️  Ejecuta setup.sh primero" && exit 1)
RUNEOF

cat > run_service.sh << 'RUNEOF'
#!/bin/bash
cd "$(dirname "$0")"
[ -d venv ] && source venv/bin/activate && python run_service.py && deactivate || (echo "⚠️  Ejecuta setup.sh primero" && exit 1)
RUNEOF

chmod +x run_auditor.sh run_service.sh
echo "✓ Scripts de ejecución creados"
