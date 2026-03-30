import logging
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
                    # Solo enviar email si antes estaba funcionando
                    self.email_sender.enviar_alerta_ia_caida(resultado)
                self.ia_estaba_caida = True
            else:
                logger.info(f"IA Local OK: {resultado['mensaje']}")
                if self.ia_estaba_caida:
                    # Si estaba caída y ahora está bien, enviar alerta de recuperación
                    self.email_sender.enviar_alerta_recuperacion_ia()
                self.ia_estaba_caida = False
        except Exception as e:
            logger.error(f"Error al ejecutar auditoría de IA: {str(e)}")
            # No cambiar el estado si hay error en la verificación
    
    def ejecutar_auditoria_ollama(self):
        """Ejecuta la auditoría de Ollama"""
        try:
            logger.info("=== Ejecutando auditoría de Ollama ===")
            resultado = self.monitor_ollama.verificar_modelos_bloqueados()
            
            if resultado['estado'] == 'error' and len(resultado['modelos_bloqueados']) > 0:
                logger.error(f"Modelos bloqueados en Ollama: {resultado['mensaje']}")
                logger.error(f"Modelos afectados: {[m['nombre'] for m in resultado['modelos_bloqueados']]}")
                if not self.ollama_estaba_bloqueado:
                    # Solo enviar email si antes no estaba bloqueado
                    self.email_sender.enviar_alerta_modelos_bloqueados(resultado)
                self.ollama_estaba_bloqueado = True
            else:
                logger.info("Ollama OK: No hay modelos bloqueados")
                if self.ollama_estaba_bloqueado:
                    # Si estaba bloqueado y ahora está bien, enviar alerta de recuperación
                    self.email_sender.enviar_alerta_recuperacion_ollama()
                self.ollama_estaba_bloqueado = False
        except Exception as e:
            logger.error(f"Error al ejecutar auditoría de Ollama: {str(e)}")
            # No cambiar el estado si hay error en la verificación
    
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
        
        # Ejecutar auditoría inmediatamente al iniciar
        self.ejecutar_auditoria_completa()
        
        # Programar ejecución periódica
        schedule.every(INTERVALO_AUDITORIA).seconds.do(self.ejecutar_auditoria_completa)
        
        logger.info("Sistema de auditoría iniciado. Presiona Ctrl+C para detener.")
        logger.info("El sistema se ejecutará continuamente y se reiniciará automáticamente en caso de error.")
        
        intentos_fallidos = 0
        max_intentos = 5
        
        while True:
            try:
                schedule.run_pending()
                time.sleep(1)
                # Resetear contador de intentos si todo va bien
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
                    # Enviar alerta de error crítico
                    try:
                        self.email_sender._enviar_email(
                            "🚨 ERROR CRÍTICO: Sistema de Auditoría",
                            f"El sistema de auditoría ha encontrado múltiples errores y se está reiniciando.<br><br>Último error: {str(e)}<br>Intentos fallidos: {intentos_fallidos}"
                        )
                    except:
                        pass
                    
                    # Esperar antes de reiniciar
                    time.sleep(30)
                    intentos_fallidos = 0
                    logger.info("Reiniciando sistema de auditoría...")
                else:
                    # Esperar un poco antes de continuar
                    time.sleep(10)


if __name__ == "__main__":
    auditor = Auditor()
    auditor.iniciar()
