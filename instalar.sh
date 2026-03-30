#!/bin/bash
# Script único de instalación completa - TODO embebido
# No requiere repositorio, genera todos los archivos automáticamente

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

# Generar TODOS los archivos con contenido completo embebido
echo ""
echo "Generando archivos del sistema..."

python3 << 'PYGEN_EOF'
import os

def wf(name, content):
    if os.path.exists(name):
        print(f"  ✓ {name} ya existe")
        return False
    with open(name, 'w', encoding='utf-8') as f:
        f.write(content)
    print(f"  ✓ {name} generado")
    return True

# config.py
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

# monitor_ia_local.py
wf('monitor_ia_local.py', '''import subprocess
import json
import logging
from datetime import datetime
from config import TIMEOUT_REQUEST

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)


class MonitorIALocal:
    """Monitor para verificar el estado de la IA local mediante ollama ps"""
    
    def __init__(self):
        self.timeout = TIMEOUT_REQUEST
        self.ultimo_estado = None
        self.ultima_verificacion = None
        self.procesos_activos = []
    
    def ejecutar_ollama_ps(self):
        """Ejecuta el comando 'ollama ps' y devuelve la salida parseada"""
        try:
            logger.info("Ejecutando 'ollama ps' para verificar procesos de Ollama")
            result = subprocess.run(
                ['ollama', 'ps'],
                capture_output=True,
                text=True,
                timeout=self.timeout,
                check=False
            )
            
            if result.returncode != 0:
                error_msg = result.stderr.strip() if result.stderr else result.stdout.strip()
                logger.error(f"Error al ejecutar 'ollama ps': {error_msg}")
                return {
                    'exito': False,
                    'procesos': [],
                    'error': error_msg or f"Código de salida: {result.returncode}"
                }
            
            output = result.stdout.strip()
            try:
                data = json.loads(output)
                procesos = data.get('processes', []) if isinstance(data, dict) else data
                return {
                    'exito': True,
                    'procesos': procesos if isinstance(procesos, list) else [],
                    'error': None
                }
            except json.JSONDecodeError:
                procesos = self._parsear_tabla_ollama_ps(output)
                return {
                    'exito': True,
                    'procesos': procesos,
                    'error': None
                }
                
        except subprocess.TimeoutExpired:
            logger.error("Timeout al ejecutar 'ollama ps'")
            return {
                'exito': False,
                'procesos': [],
                'error': 'Timeout al ejecutar comando ollama ps'
            }
        except FileNotFoundError:
            logger.error("Comando 'ollama' no encontrado. ¿Está instalado Ollama?")
            return {
                'exito': False,
                'procesos': [],
                'error': 'Comando ollama no encontrado en el sistema'
            }
        except Exception as e:
            logger.error(f"Error inesperado al ejecutar 'ollama ps': {str(e)}")
            return {
                'exito': False,
                'procesos': [],
                'error': f'Error inesperado: {str(e)}'
            }
    
    def _parsear_tabla_ollama_ps(self, output):
        """Parsea la salida de texto de 'ollama ps' cuando no es JSON"""
        procesos = []
        lineas = output.split('\\n')
        
        if len(lineas) < 2:
            return procesos
        
        for linea in lineas[1:]:
            linea = linea.strip()
            if not linea:
                continue
            
            partes = linea.split()
            if len(partes) >= 2:
                proceso = {
                    'id': partes[0] if len(partes) > 0 else '',
                    'model': partes[1] if len(partes) > 1 else '',
                    'raw': linea
                }
                procesos.append(proceso)
        
        return procesos
    
    def verificar_estado(self):
        """Verifica si la IA local está funcionando correctamente mediante ollama ps"""
        self.ultima_verificacion = datetime.now()
        resultado_ps = self.ejecutar_ollama_ps()
        
        if not resultado_ps['exito']:
            self.ultimo_estado = 'error'
            return {
                'estado': 'error',
                'mensaje': f"Error al verificar procesos de Ollama: {resultado_ps['error']}",
                'timestamp': self.ultima_verificacion,
                'procesos': []
            }
        
        procesos = resultado_ps['procesos']
        self.procesos_activos = procesos
        
        procesos_problematicos = []
        
        if len(procesos) == 0:
            try:
                result = subprocess.run(
                    ['ollama', 'list'],
                    capture_output=True,
                    text=True,
                    timeout=5,
                    check=False
                )
                if result.returncode != 0:
                    self.ultimo_estado = 'error'
                    return {
                        'estado': 'error',
                        'mensaje': f"Ollama no responde correctamente. Error al ejecutar 'ollama list': {result.stderr or result.stdout}",
                        'timestamp': self.ultima_verificacion,
                        'procesos': [],
                        'total_procesos': 0
                    }
            except Exception as e:
                logger.warning(f"Error al verificar con 'ollama list': {str(e)}")
        
        for proceso in procesos:
            proceso_str = str(proceso).lower()
            proceso_dict = proceso if isinstance(proceso, dict) else {'raw': str(proceso)}
            
            indicadores_problema = ['deleting', 'stopping', 'error', 'failed', 'stuck', 'timeout', 'hang']
            tiene_problema = any(palabra in proceso_str for palabra in indicadores_problema)
            
            if tiene_problema:
                procesos_problematicos.append(proceso_dict)
        
        if procesos_problematicos:
            self.ultimo_estado = 'error'
            nombres_problemas = [p.get('model', p.get('nombre', p.get('raw', 'Desconocido'))) for p in procesos_problematicos]
            return {
                'estado': 'error',
                'mensaje': f"Se detectaron {len(procesos_problematicos)} proceso(s) problemático(s) en Ollama: {', '.join(nombres_problemas)}",
                'timestamp': self.ultima_verificacion,
                'procesos': procesos_problematicos,
                'total_procesos': len(procesos)
            }
        
        self.ultimo_estado = 'ok'
        return {
            'estado': 'ok',
            'mensaje': f"Ollama funcionando correctamente. {len(procesos)} proceso(s) activo(s)",
            'timestamp': self.ultima_verificacion,
            'procesos': procesos,
            'total_procesos': len(procesos)
        }
    
    def esta_caida(self):
        """Verifica si la IA está caída basándose en el último estado"""
        resultado = self.verificar_estado()
        return resultado['estado'] == 'error'
''')

# monitor_ollama.py
wf('monitor_ollama.py', '''import requests
import logging
from datetime import datetime
from config import OLLAMA_URL, OLLAMA_API_KEY, TIMEOUT_REQUEST

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)


class MonitorOllama:
    """Monitor para verificar modelos bloqueados en estado 'Deleting' o 'Stopping' en Ollama"""
    
    def __init__(self):
        self.url = OLLAMA_URL
        self.api_key = OLLAMA_API_KEY
        self.timeout = TIMEOUT_REQUEST
        self.modelos_bloqueados = []
        self.ultima_verificacion = None
    
    def obtener_lista_modelos(self):
        """Obtiene la lista de modelos de Ollama"""
        try:
            headers = {}
            if self.api_key:
                headers['Authorization'] = f'Bearer {self.api_key}'
            
            url = f"{self.url}/api/tags"
            logger.info(f"Obteniendo lista de modelos de Ollama en {url}")
            
            response = requests.get(
                url,
                headers=headers,
                timeout=self.timeout
            )
            
            if response.status_code == 200:
                data = response.json()
                return data.get('models', [])
            else:
                logger.error(f"Error al obtener modelos: {response.status_code} - {response.text}")
                return None
                
        except requests.exceptions.Timeout:
            logger.error(f"Timeout al conectar con Ollama ({self.url})")
            return None
        except requests.exceptions.ConnectionError:
            logger.error(f"Error de conexión con Ollama ({self.url})")
            return None
        except Exception as e:
            logger.error(f"Error inesperado al obtener modelos de Ollama: {str(e)}")
            return None
    
    def verificar_modelos_bloqueados(self):
        """Verifica si hay modelos en estado 'Deleting' o 'Stopping' que bloquean otros modelos"""
        self.ultima_verificacion = datetime.now()
        
        modelos = self.obtener_lista_modelos()
        
        if modelos is None:
            return {
                'estado': 'error',
                'modelos_bloqueados': [],
                'mensaje': 'No se pudo conectar con Ollama para verificar modelos',
                'timestamp': self.ultima_verificacion
            }
        
        modelos_bloqueados = []
        headers = {}
        if self.api_key:
            headers['Authorization'] = f'Bearer {self.api_key}'
        
        bloqueo_detectado = False
        
        try:
            url_tags = f"{self.url}/api/tags"
            response_test = requests.get(url_tags, headers=headers, timeout=5)
            
            if response_test.status_code != 200:
                bloqueo_detectado = True
                logger.warning("Posible bloqueo detectado: respuesta anómala al listar modelos")
        except requests.exceptions.Timeout:
            bloqueo_detectado = True
            logger.warning("Posible bloqueo detectado: timeout al listar modelos")
        except Exception as e:
            logger.warning(f"Error al verificar bloqueo: {str(e)}")
        
        for modelo in modelos:
            nombre_modelo = modelo.get('name', '')
            try:
                url_show = f"{self.url}/api/show"
                response = requests.post(
                    url_show,
                    json={'name': nombre_modelo},
                    headers=headers,
                    timeout=5
                )
                
                if response.status_code != 200:
                    error_text = response.text.lower()
                    estado_detectado = None
                    if 'delet' in error_text or 'deleting' in error_text:
                        estado_detectado = 'Deleting'
                    elif 'stop' in error_text or 'stopping' in error_text:
                        estado_detectado = 'Stopping'
                    
                    if estado_detectado:
                        modelos_bloqueados.append({
                            'nombre': nombre_modelo,
                            'estado': estado_detectado,
                            'error': response.text,
                            'codigo_error': response.status_code
                        })
                        bloqueo_detectado = True
                
            except requests.exceptions.Timeout:
                modelos_bloqueados.append({
                    'nombre': nombre_modelo,
                    'estado': 'Posiblemente Deleting/Stopping (Timeout)',
                    'error': 'Timeout al intentar acceder al modelo',
                    'codigo_error': 'TIMEOUT'
                })
                bloqueo_detectado = True
            except Exception as e:
                logger.warning(f"Error al verificar modelo {nombre_modelo}: {str(e)}")
        
        if modelos and not bloqueo_detectado:
            try:
                primer_modelo = modelos[0].get('name', '')
                if primer_modelo:
                    url_show = f"{self.url}/api/show"
                    response_test = requests.post(
                        url_show,
                        json={'name': primer_modelo},
                        headers=headers,
                        timeout=5
                    )
                    
                    if response_test.status_code != 200:
                        error_text = response_test.text.lower()
                        estado_global = None
                        if 'lock' in error_text or 'busy' in error_text:
                            estado_global = 'Bloqueo detectado'
                        elif 'delet' in error_text or 'deleting' in error_text:
                            estado_global = 'Deleting (Bloqueo detectado)'
                        elif 'stop' in error_text or 'stopping' in error_text:
                            estado_global = 'Stopping (Bloqueo detectado)'
                        
                        if estado_global:
                            bloqueo_detectado = True
                            modelos_bloqueados.append({
                                'nombre': 'Sistema (Bloqueo Global)',
                                'estado': estado_global,
                                'error': f"Bloqueo global detectado: {response_test.text}",
                                'codigo_error': response_test.status_code
                            })
            except requests.exceptions.Timeout:
                bloqueo_detectado = True
                modelos_bloqueados.append({
                    'nombre': 'Sistema (Bloqueo Global)',
                    'estado': 'Deleting/Stopping (Timeout Global)',
                    'error': 'Timeout al realizar operaciones en Ollama - posible bloqueo por modelo en Deleting o Stopping',
                    'codigo_error': 'TIMEOUT'
                })
            except Exception as e:
                logger.warning(f"Error en verificación de bloqueo global: {str(e)}")
        
        self.modelos_bloqueados = modelos_bloqueados
        
        if modelos_bloqueados or bloqueo_detectado:
            estados = set([m.get('estado', 'Desconocido') for m in modelos_bloqueados])
            estados_str = '/'.join(estados) if estados else 'Deleting/Stopping'
            return {
                'estado': 'error',
                'modelos_bloqueados': modelos_bloqueados,
                'mensaje': f"Se detectó bloqueo en Ollama. {len(modelos_bloqueados)} modelo(s) posiblemente en estado '{estados_str}'",
                'timestamp': self.ultima_verificacion
            }
        else:
            return {
                'estado': 'ok',
                'modelos_bloqueados': [],
                'mensaje': 'No se encontraron modelos bloqueados',
                'timestamp': self.ultima_verificacion
            }
    
    def hay_modelos_bloqueados(self):
        """Verifica si hay modelos bloqueados"""
        resultado = self.verificar_modelos_bloqueados()
        return resultado['estado'] == 'error' and len(resultado['modelos_bloqueados']) > 0
''')

# email_sender.py
wf('email_sender.py', '''import smtplib
import logging
from email.mime.text import MIMEText
from email.mime.multipart import MIMEMultipart
from datetime import datetime
from config import SMTP_SERVER, SMTP_PORT, SMTP_USER, SMTP_PASSWORD, EMAIL_FROM, EMAIL_TO

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)


class EmailSender:
    """Clase para enviar emails de alerta"""
    
    def __init__(self):
        self.smtp_server = SMTP_SERVER
        self.smtp_port = SMTP_PORT
        self.smtp_user = SMTP_USER
        self.smtp_password = SMTP_PASSWORD
        self.email_from = EMAIL_FROM
        self.email_to = EMAIL_TO
        self.ultimo_envio_ia = None
        self.ultimo_envio_ollama = None
    
    def _crear_mensaje(self, asunto, cuerpo):
        """Crea un mensaje de email"""
        msg = MIMEMultipart()
        msg['From'] = self.email_from
        msg['To'] = self.email_to
        msg['Subject'] = asunto
        
        msg.attach(MIMEText(cuerpo, 'html'))
        return msg
    
    def _enviar_email(self, asunto, cuerpo):
        """Envía un email"""
        if not all([self.smtp_server, self.email_from, self.email_to]):
            logger.warning("Configuración de email incompleta. No se puede enviar el email.")
            return False
        
        try:
            msg = self._crear_mensaje(asunto, cuerpo)
            
            with smtplib.SMTP(self.smtp_server, self.smtp_port) as server:
                if self.smtp_user and self.smtp_password:
                    server.starttls()
                    server.login(self.smtp_user, self.smtp_password)
                
                text = msg.as_string()
                server.sendmail(self.email_from, self.email_to, text)
            
            logger.info(f"Email enviado exitosamente: {asunto}")
            return True
            
        except Exception as e:
            logger.error(f"Error al enviar email: {str(e)}")
            return False
    
    def enviar_alerta_ia_caida(self, detalle_error):
        """Envía alerta cuando la IA local se cae"""
        if self.ultimo_envio_ia:
            tiempo_desde_ultimo = (datetime.now() - self.ultimo_envio_ia).total_seconds()
            if tiempo_desde_ultimo < 1800:
                logger.info("Alerta de IA caída ya enviada recientemente. Omitiendo envío.")
                return
        
        procesos = detalle_error.get('procesos', [])
        total_procesos = detalle_error.get('total_procesos', 0)
        
        info_procesos = ""
        if procesos:
            info_procesos = "<p><strong>Procesos Problemáticos Detectados:</strong></p><ul>"
            for proceso in procesos:
                if isinstance(proceso, dict):
                    modelo = proceso.get('model', proceso.get('nombre', 'Desconocido'))
                    proceso_id = proceso.get('id', 'N/A')
                    raw = proceso.get('raw', str(proceso))
                    info_procesos += f"<li><strong>Modelo:</strong> {modelo} | <strong>ID:</strong> {proceso_id}<br><small>{raw}</small></li>"
                else:
                    info_procesos += f"<li>{str(proceso)}</li>"
            info_procesos += "</ul>"
        else:
            info_procesos = f"<p>Total de procesos activos: {total_procesos}</p>"
        
        asunto = "🚨 ALERTA: IA Local Caída"
        cuerpo = f"""
        <html>
        <body>
            <h2>Alerta de Auditoría - IA Local</h2>
            <p><strong>Estado:</strong> IA Local Caída o con Problemas</p>
            <p><strong>Fecha/Hora:</strong> {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}</p>
            <p><strong>Detalles del Error:</strong></p>
            <pre>{detalle_error.get('mensaje', 'Error desconocido')}</pre>
            {info_procesos}
            <p><strong>Timestamp:</strong> {detalle_error.get('timestamp', 'N/A')}</p>
            <p><strong>Método de Verificación:</strong> ollama ps (comando local)</p>
            <hr>
            <p><small>Sistema de Auditoría - Generado automáticamente</small></p>
        </body>
        </html>
        """
        
        if self._enviar_email(asunto, cuerpo):
            self.ultimo_envio_ia = datetime.now()
    
    def enviar_alerta_modelos_bloqueados(self, detalle_error):
        """Envía alerta cuando hay modelos bloqueados en Ollama"""
        if self.ultimo_envio_ollama:
            tiempo_desde_ultimo = (datetime.now() - self.ultimo_envio_ollama).total_seconds()
            if tiempo_desde_ultimo < 1800:
                logger.info("Alerta de modelos bloqueados ya enviada recientemente. Omitiendo envío.")
                return
        
        modelos = detalle_error.get('modelos_bloqueados', [])
        lista_modelos = ""
        for modelo in modelos:
            lista_modelos += f"<li><strong>{modelo.get('nombre', 'Desconocido')}</strong> - Estado: {modelo.get('estado', 'N/A')}</li>"
        
        asunto = "⚠️ ALERTA: Modelos Bloqueados en Ollama"
        cuerpo = f"""
        <html>
        <body>
            <h2>Alerta de Auditoría - Ollama</h2>
            <p><strong>Estado:</strong> Modelos Bloqueados en Estado 'Deleting' o 'Stopping'</p>
            <p><strong>Fecha/Hora:</strong> {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}</p>
            <p><strong>Número de Modelos Bloqueados:</strong> {len(modelos)}</p>
            <p><strong>Modelos Afectados:</strong></p>
            <ul>
                {lista_modelos if lista_modelos else '<li>No se pudo obtener información detallada</li>'}
            </ul>
            <p><strong>Mensaje:</strong> {detalle_error.get('mensaje', 'N/A')}</p>
            <p><strong>Timestamp:</strong> {detalle_error.get('timestamp', 'N/A')}</p>
            <hr>
            <p><small>Sistema de Auditoría - Generado automáticamente</small></p>
        </body>
        </html>
        """
        
        if self._enviar_email(asunto, cuerpo):
            self.ultimo_envio_ollama = datetime.now()
    
    def enviar_alerta_recuperacion_ia(self):
        """Envía alerta cuando la IA se recupera después de estar caída"""
        asunto = "✅ RECUPERACIÓN: IA Local Funcionando"
        cuerpo = f"""
        <html>
        <body>
            <h2>Alerta de Auditoría - IA Local</h2>
            <p><strong>Estado:</strong> IA Local Recuperada</p>
            <p><strong>Fecha/Hora:</strong> {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}</p>
            <p>La IA local ha vuelto a funcionar correctamente.</p>
            <hr>
            <p><small>Sistema de Auditoría - Generado automáticamente</small></p>
        </body>
        </html>
        """
        
        self._enviar_email(asunto, cuerpo)
        self.ultimo_envio_ia = None
    
    def enviar_alerta_recuperacion_ollama(self):
        """Envía alerta cuando los modelos de Ollama se recuperan"""
        asunto = "✅ RECUPERACIÓN: Modelos de Ollama Sin Bloqueos"
        cuerpo = f"""
        <html>
        <body>
            <h2>Alerta de Auditoría - Ollama</h2>
            <p><strong>Estado:</strong> Modelos de Ollama Sin Bloqueos</p>
            <p><strong>Fecha/Hora:</strong> {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}</p>
            <p>Ya no hay modelos bloqueados en estado 'Deleting' o 'Stopping'.</p>
            <hr>
            <p><small>Sistema de Auditoría - Generado automáticamente</small></p>
        </body>
        </html>
        """
        
        self._enviar_email(asunto, cuerpo)
        self.ultimo_envio_ollama = None
''')

# auditor.py
wf('auditor.py', '''import logging
import schedule
import time
from datetime import datetime
from monitor_ia_local import MonitorIALocal
from monitor_ollama import MonitorOllama
from email_sender import EmailSender
from config import INTERVALO_AUDITORIA

logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s'
)
logger = logging.getLogger(__name__)


class Auditor:
    """Sistema principal de auditoría"""
    
    def __init__(self):
        self.monitor_ia = MonitorIALocal()
        self.monitor_ollama = MonitorOllama()
        self.email_sender = EmailSender()
        self.ia_estaba_caida = False
        self.ollama_estaba_bloqueado = False
    
    def ejecutar_auditoria_ia(self):
        """Ejecuta la auditoría de la IA local"""
        try:
            logger.info("=== Ejecutando auditoría de IA Local ===")
            resultado = self.monitor_ia.verificar_estado()
            
            if resultado['estado'] == 'error':
                logger.error(f"IA Local caída: {resultado['mensaje']}")
                if not self.ia_estaba_caida:
                    self.email_sender.enviar_alerta_ia_caida(resultado)
                self.ia_estaba_caida = True
            else:
                logger.info(f"IA Local OK: {resultado['mensaje']}")
                if self.ia_estaba_caida:
                    self.email_sender.enviar_alerta_recuperacion_ia()
                self.ia_estaba_caida = False
        except Exception as e:
            logger.error(f"Error al ejecutar auditoría de IA: {str(e)}")
    
    def ejecutar_auditoria_ollama(self):
        """Ejecuta la auditoría de Ollama"""
        try:
            logger.info("=== Ejecutando auditoría de Ollama ===")
            resultado = self.monitor_ollama.verificar_modelos_bloqueados()
            
            if resultado['estado'] == 'error' and len(resultado['modelos_bloqueados']) > 0:
                logger.error(f"Modelos bloqueados en Ollama: {resultado['mensaje']}")
                logger.error(f"Modelos afectados: {[m['nombre'] for m in resultado['modelos_bloqueados']]}")
                if not self.ollama_estaba_bloqueado:
                    self.email_sender.enviar_alerta_modelos_bloqueados(resultado)
                self.ollama_estaba_bloqueado = True
            else:
                logger.info("Ollama OK: No hay modelos bloqueados")
                if self.ollama_estaba_bloqueado:
                    self.email_sender.enviar_alerta_recuperacion_ollama()
                self.ollama_estaba_bloqueado = False
        except Exception as e:
            logger.error(f"Error al ejecutar auditoría de Ollama: {str(e)}")
    
    def ejecutar_auditoria_completa(self):
        """Ejecuta todas las auditorías"""
        logger.info("=" * 50)
        logger.info(f"Iniciando auditoría completa - {datetime.now()}")
        logger.info("=" * 50)
        
        self.ejecutar_auditoria_ia()
        self.ejecutar_auditoria_ollama()
        
        logger.info("=" * 50)
        logger.info("Auditoría completa finalizada")
        logger.info("=" * 50)
    
    def iniciar(self):
        """Inicia el sistema de auditoría con ejecución periódica y reinicio automático"""
        logger.info("=" * 60)
        logger.info("Iniciando sistema de auditoría continua...")
        logger.info(f"Intervalo de auditoría: {INTERVALO_AUDITORIA} segundos")
        logger.info("=" * 60)
        
        self.ejecutar_auditoria_completa()
        
        schedule.every(INTERVALO_AUDITORIA).seconds.do(self.ejecutar_auditoria_completa)
        
        logger.info("Sistema de auditoría iniciado. Presiona Ctrl+C para detener.")
        logger.info("El sistema se ejecutará continuamente y se reiniciará automáticamente en caso de error.")
        
        intentos_fallidos = 0
        max_intentos = 5
        
        while True:
            try:
                schedule.run_pending()
                time.sleep(1)
                if intentos_fallidos > 0:
                    intentos_fallidos = 0
            except KeyboardInterrupt:
                logger.info("Deteniendo sistema de auditoría...")
                logger.info("Sistema detenido.")
                break
            except Exception as e:
                intentos_fallidos += 1
                logger.error(f"Error inesperado en el sistema de auditoría (intento {intentos_fallidos}/{max_intentos}): {str(e)}")
                
                if intentos_fallidos >= max_intentos:
                    logger.critical("Demasiados errores consecutivos. Reiniciando sistema...")
                    try:
                        self.email_sender._enviar_email(
                            "🚨 ERROR CRÍTICO: Sistema de Auditoría",
                            f"El sistema de auditoría ha encontrado múltiples errores y se está reiniciando.<br><br>Último error: {str(e)}<br>Intentos fallidos: {intentos_fallidos}"
                        )
                    except:
                        pass
                    
                    time.sleep(30)
                    intentos_fallidos = 0
                    logger.info("Reiniciando sistema de auditoría...")
                else:
                    time.sleep(10)


if __name__ == "__main__":
    auditor = Auditor()
    auditor.iniciar()
''')

# run_service.py
wf('run_service.py', '''"""
Script para ejecutar el sistema de auditoría como servicio en segundo plano
"""
import sys
import os
import subprocess
import time
from pathlib import Path

def main():
    """Ejecuta el sistema de auditoría de forma continua con reinicio automático"""
    script_dir = Path(__file__).parent
    auditor_script = script_dir / "auditor.py"
    
    print("=" * 60)
    print("Sistema de Auditoría - Modo Servicio")
    print("=" * 60)
    print(f"Ejecutando: {auditor_script}")
    print("El sistema se reiniciará automáticamente si se detiene.")
    print("Presiona Ctrl+C para detener completamente.")
    print("=" * 60)
    
    intentos_reinicio = 0
    max_reinicios = 10
    
    while True:
        try:
            process = subprocess.Popen(
                [sys.executable, str(auditor_script)],
                cwd=str(script_dir),
                stdout=subprocess.PIPE,
                stderr=subprocess.STDOUT,
                text=True,
                bufsize=1
            )
            
            for line in process.stdout:
                print(line, end='')
            
            return_code = process.wait()
            
            if return_code == 0:
                print("\\nSistema de auditoría detenido correctamente.")
                break
            else:
                intentos_reinicio += 1
                if intentos_reinicios >= max_reinicios:
                    print(f"\\n⚠️  Demasiados reinicios ({intentos_reinicios}). Deteniendo.")
                    break
                
                print(f"\\n⚠️  El sistema se detuvo inesperadamente (código: {return_code})")
                print(f"Reiniciando en 10 segundos... (intento {intentos_reinicios}/{max_reinicios})")
                time.sleep(10)
                intentos_reinicio = 0
                
        except KeyboardInterrupt:
            print("\\n\\nDeteniendo sistema de auditoría...")
            if 'process' in locals():
                process.terminate()
                try:
                    process.wait(timeout=5)
                except:
                    process.kill()
            break
        except Exception as e:
            print(f"\\n❌ Error inesperado: {str(e)}")
            print("Reiniciando en 10 segundos...")
            time.sleep(10)

if __name__ == "__main__":
    main()
''')

# env.example
wf('env.example', '''# ============================================================
# CONFIGURACIÓN DEL SISTEMA DE AUDITORÍA IA
# ============================================================
# Copia este archivo a .env y edita los valores según tu configuración

# Configuración de la IA local (ya no se usa para el monitor, pero se mantiene por compatibilidad)
IA_LOCAL_URL=https://192.168.1.45/chat/chat
IA_PUBLICA_URL=https://aiapi.hawkins.es/chat/chat
IA_API_KEY=OllamaAPI_2024_K8mN9pQ2rS5tU7vW3xY6zA1bC4eF8hJ0lM
USAR_URL_LOCAL=true

# Configuración de Ollama
# URL de la API de Ollama (normalmente localhost)
OLLAMA_URL=http://localhost:11434
# API Key de Ollama (dejar vacío si no se requiere)
OLLAMA_API_KEY=

# Configuración de email (OBLIGATORIO para recibir alertas)
# Servidor SMTP para enviar emails
SMTP_SERVER=smtp.gmail.com
# Puerto SMTP (587 para TLS, 465 para SSL)
SMTP_PORT=587
# Usuario del servidor SMTP
SMTP_USER=tu_email@gmail.com
# Contraseña del servidor SMTP (o contraseña de aplicación si usas Gmail)
SMTP_PASSWORD=tu_contraseña
# Email desde el que se envían las alertas
EMAIL_FROM=tu_email@gmail.com
# Email al que se envían las alertas
EMAIL_TO=destinatario@example.com

# Configuración de auditoría
# Intervalo entre auditorías en segundos (300 = 5 minutos)
INTERVALO_AUDITORIA=300
# Timeout para las peticiones en segundos
TIMEOUT_REQUEST=10
''')

print("\\n✓ Todos los archivos generados correctamente")

PYGEN_EOF

# Crear scripts bash
cat > run_auditor.sh << 'RUNEOF'
#!/bin/bash
cd "$(dirname "$0")"
[ -d venv ] && source venv/bin/activate && python auditor.py && deactivate || (echo "⚠️  Ejecuta instalar.sh primero" && exit 1)
RUNEOF

cat > run_service.sh << 'RUNEOF'
#!/bin/bash
cd "$(dirname "$0")"
[ -d venv ] && source venv/bin/activate && python run_service.py && deactivate || (echo "⚠️  Ejecuta instalar.sh primero" && exit 1)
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

echo "✓ Servicio systemd creado: auditor-ia.service"

deactivate

echo ""
echo "============================================================"
echo "INSTALACIÓN COMPLETADA"
echo "============================================================"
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
