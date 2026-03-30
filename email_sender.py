import smtplib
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
        """
        Envía alerta cuando la IA local se cae
        
        Args:
            detalle_error: Información del error detectado
        """
        # Evitar spam: solo enviar si no se ha enviado recientemente (últimos 30 minutos)
        if self.ultimo_envio_ia:
            tiempo_desde_ultimo = (datetime.now() - self.ultimo_envio_ia).total_seconds()
            if tiempo_desde_ultimo < 1800:  # 30 minutos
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
        """
        Envía alerta cuando hay modelos bloqueados en Ollama
        
        Args:
            detalle_error: Información de los modelos bloqueados
        """
        # Evitar spam: solo enviar si no se ha enviado recientemente (últimos 30 minutos)
        if self.ultimo_envio_ollama:
            tiempo_desde_ultimo = (datetime.now() - self.ultimo_envio_ollama).total_seconds()
            if tiempo_desde_ultimo < 1800:  # 30 minutos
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
        self.ultimo_envio_ia = None  # Reset para permitir nuevas alertas
    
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
        self.ultimo_envio_ollama = None  # Reset para permitir nuevas alertas
