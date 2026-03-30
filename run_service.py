"""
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
            # Ejecutar el script de auditoría
            process = subprocess.Popen(
                [sys.executable, str(auditor_script)],
                cwd=str(script_dir),
                stdout=subprocess.PIPE,
                stderr=subprocess.STDOUT,
                text=True,
                bufsize=1
            )
            
            # Monitorear el proceso
            for line in process.stdout:
                print(line, end='')
            
            # Esperar a que termine
            return_code = process.wait()
            
            if return_code == 0:
                print("\nSistema de auditoría detenido correctamente.")
                break
            else:
                intentos_reinicio += 1
                if intentos_reinicios >= max_reinicios:
                    print(f"\n⚠️  Demasiados reinicios ({intentos_reinicios}). Deteniendo.")
                    break
                
                print(f"\n⚠️  El sistema se detuvo inesperadamente (código: {return_code})")
                print(f"Reiniciando en 10 segundos... (intento {intentos_reinicios}/{max_reinicios})")
                time.sleep(10)
                intentos_reinicio = 0  # Reset si se reinicia exitosamente
                
        except KeyboardInterrupt:
            print("\n\nDeteniendo sistema de auditoría...")
            if 'process' in locals():
                process.terminate()
                try:
                    process.wait(timeout=5)
                except:
                    process.kill()
            break
        except Exception as e:
            print(f"\n❌ Error inesperado: {str(e)}")
            print("Reiniciando en 10 segundos...")
            time.sleep(10)

if __name__ == "__main__":
    main()
