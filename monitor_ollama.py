import requests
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
        """
        Obtiene la lista de modelos de Ollama
        
        Returns:
            list: Lista de modelos o None si hay error
        """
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
        """
        Verifica si hay modelos en estado 'Deleting' o 'Stopping' que bloquean otros modelos
        
        Returns:
            dict: {
                'estado': 'ok' | 'error',
                'modelos_bloqueados': list,
                'mensaje': str,
                'timestamp': datetime
            }
        """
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
        
        # Método 1: Verificar si hay bloqueos intentando operaciones simples
        # Si Ollama está bloqueado por un modelo en "Deleting" o "Stopping", las operaciones pueden fallar
        bloqueo_detectado = False
        
        # Intentar hacer una operación simple para detectar bloqueos
        try:
            # Intentar listar modelos nuevamente con timeout corto
            # Si está bloqueado, puede tardar mucho o fallar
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
        
        # Método 2: Verificar cada modelo individualmente
        for modelo in modelos:
            nombre_modelo = modelo.get('name', '')
            try:
                # Intentar obtener información del modelo
                url_show = f"{self.url}/api/show"
                response = requests.post(
                    url_show,
                    json={'name': nombre_modelo},
                    headers=headers,
                    timeout=5
                )
                
                # Si el modelo está en proceso de eliminación o detención, puede que no responda
                # o que devuelva un error específico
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
                # Si un modelo tarda mucho en responder, puede estar bloqueado (Deleting o Stopping)
                modelos_bloqueados.append({
                    'nombre': nombre_modelo,
                    'estado': 'Posiblemente Deleting/Stopping (Timeout)',
                    'error': 'Timeout al intentar acceder al modelo',
                    'codigo_error': 'TIMEOUT'
                })
                bloqueo_detectado = True
            except Exception as e:
                logger.warning(f"Error al verificar modelo {nombre_modelo}: {str(e)}")
        
        # Método 3: Intentar una operación de prueba para detectar bloqueos globales
        if modelos and not bloqueo_detectado:
            try:
                # Intentar hacer una operación simple con el primer modelo disponible
                primer_modelo = modelos[0].get('name', '')
                if primer_modelo:
                    url_show = f"{self.url}/api/show"
                    response_test = requests.post(
                        url_show,
                        json={'name': primer_modelo},
                        headers=headers,
                        timeout=5
                    )
                    
                    # Si la operación tarda mucho o falla sin razón aparente,
                    # puede haber un bloqueo global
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
