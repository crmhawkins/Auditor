import subprocess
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
        """
        Ejecuta el comando 'ollama ps' y devuelve la salida parseada
        
        Returns:
            dict: {
                'exito': bool,
                'procesos': list,
                'error': str
            }
        """
        try:
            logger.info("Ejecutando 'ollama ps' para verificar procesos de Ollama")
            
            # Ejecutar el comando ollama ps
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
            
            # Parsear la salida de ollama ps
            # La salida típica es una tabla o JSON dependiendo de la versión
            output = result.stdout.strip()
            
            # Intentar parsear como JSON primero
            try:
                data = json.loads(output)
                procesos = data.get('processes', []) if isinstance(data, dict) else data
                return {
                    'exito': True,
                    'procesos': procesos if isinstance(procesos, list) else [],
                    'error': None
                }
            except json.JSONDecodeError:
                # Si no es JSON, parsear como tabla de texto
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
        """
        Parsea la salida de texto de 'ollama ps' cuando no es JSON
        
        Args:
            output: Salida de texto del comando
            
        Returns:
            list: Lista de procesos parseados
        """
        procesos = []
        lineas = output.split('\n')
        
        if len(lineas) < 2:
            return procesos
        
        # Saltar la línea de encabezado
        for linea in lineas[1:]:
            linea = linea.strip()
            if not linea:
                continue
            
            # Dividir por espacios (formato típico: ID MODEL CREATED ...)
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
        """
        Verifica si la IA local está funcionando correctamente mediante ollama ps
        
        Returns:
            dict: {
                'estado': 'ok' | 'error',
                'mensaje': str,
                'timestamp': datetime,
                'procesos': list
            }
        """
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
        
        # Verificar si hay procesos bloqueados o en estado problemático
        procesos_problematicos = []
        
        # Si no hay procesos, verificar si Ollama está funcionando correctamente
        # ejecutando un comando adicional de verificación
        if len(procesos) == 0:
            # Intentar verificar si Ollama responde con otro comando
            try:
                result = subprocess.run(
                    ['ollama', 'list'],
                    capture_output=True,
                    text=True,
                    timeout=5,
                    check=False
                )
                if result.returncode != 0:
                    # Si ollama list también falla, puede ser un problema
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
        
        # Verificar cada proceso individualmente
        for proceso in procesos:
            proceso_str = str(proceso).lower()
            proceso_dict = proceso if isinstance(proceso, dict) else {'raw': str(proceso)}
            
            # Buscar indicadores de problemas en el proceso
            indicadores_problema = ['deleting', 'stopping', 'error', 'failed', 'stuck', 'timeout', 'hang']
            tiene_problema = any(palabra in proceso_str for palabra in indicadores_problema)
            
            if tiene_problema:
                procesos_problematicos.append(proceso_dict)
        
        # Si hay procesos problemáticos, reportar error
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
        
        # Todo está bien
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
