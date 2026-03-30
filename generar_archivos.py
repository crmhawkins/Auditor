#!/usr/bin/env python3
"""
Genera TODOS los archivos del sistema de auditoría automáticamente
Incluye todo el contenido embebido
"""
import os
import sys

def write_file(name, content):
    """Escribe un archivo si no existe"""
    if os.path.exists(name):
        print(f"  ✓ {name} ya existe, manteniendo")
        return False
    with open(name, 'w', encoding='utf-8') as f:
        f.write(content)
    print(f"  ✓ {name} generado")
    return True

def main():
    print("Generando archivos del sistema...")
    
    # config.py
    write_file('config.py', '''import os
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
    
    # Leer archivos desde el directorio actual si existen (para desarrollo)
    # Si no existen, se deben copiar desde el repositorio
    archivos_requeridos = {
        'monitor_ia_local.py': None,
        'monitor_ollama.py': None,
        'email_sender.py': None,
        'auditor.py': None,
        'run_service.py': None
    }
    
    # Intentar leer desde archivos locales
    for archivo in archivos_requeridos.keys():
        if os.path.exists(archivo):
            try:
                with open(archivo, 'r', encoding='utf-8') as f:
                    archivos_requeridos[archivo] = f.read()
                print(f"  ✓ {archivo} leído desde archivo local")
            except:
                pass
    
    # Generar archivos que se leyeron
    for archivo, contenido in archivos_requeridos.items():
        if contenido:
            write_file(archivo, contenido)
    
    # Verificar faltantes
    faltantes = [k for k, v in archivos_requeridos.items() if v is None and not os.path.exists(k)]
    
    if faltantes:
        print(f"\n⚠️  Faltan {len(faltantes)} archivo(s):")
        for f in faltantes:
            print(f"   - {f}")
        print("\n💡 SOLUCIÓN: Copia estos archivos desde el repositorio Git")
        print("   Ejemplo: git clone <url-repositorio> .")
        print("   O cópialos manualmente usando SCP desde tu máquina local")
        return False
    else:
        print("\n✓ Todos los archivos principales están presentes")
        return True

if __name__ == "__main__":
    success = main()
    sys.exit(0 if success else 1)
