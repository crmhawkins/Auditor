"""
Script para probar la instalación del sistema de auditoría
"""
import sys
import subprocess
from pathlib import Path

# Verificar si estamos en un entorno virtual o usar el del proyecto
script_dir = Path(__file__).parent
venv_python = script_dir / "venv" / "bin" / "python"
if sys.platform == 'win32':
    venv_python = script_dir / "venv" / "Scripts" / "python.exe"

# Si existe el venv, usarlo
if venv_python.exists():
    print(f"Usando Python del entorno virtual: {venv_python}")
    # Re-ejecutar el script con el Python del venv
    import os
    os.execv(str(venv_python), [str(venv_python)] + sys.argv)

def test_ollama_ps():
    """Prueba el comando ollama ps"""
    print("Probando 'ollama ps'...")
    try:
        result = subprocess.run(
            ['ollama', 'ps'],
            capture_output=True,
            text=True,
            timeout=10
        )
        if result.returncode == 0:
            print("✓ 'ollama ps' funciona correctamente")
            print(f"Salida: {result.stdout[:200]}...")
            return True
        else:
            print(f"✗ 'ollama ps' falló: {result.stderr}")
            return False
    except Exception as e:
        print(f"✗ Error al ejecutar 'ollama ps': {str(e)}")
        return False

def test_imports():
    """Prueba que se puedan importar los módulos"""
    print("\nProbando imports de módulos...")
    try:
        from monitor_ia_local import MonitorIALocal
        from monitor_ollama import MonitorOllama
        from email_sender import EmailSender
        from config import INTERVALO_AUDITORIA
        print("✓ Todos los módulos se importan correctamente")
        return True
    except Exception as e:
        print(f"✗ Error al importar módulos: {str(e)}")
        return False

def test_config():
    """Prueba la configuración"""
    print("\nProbando configuración...")
    try:
        from config import INTERVALO_AUDITORIA, TIMEOUT_REQUEST
        print(f"✓ Configuración cargada: Intervalo={INTERVALO_AUDITORIA}s, Timeout={TIMEOUT_REQUEST}s")
        return True
    except Exception as e:
        print(f"✗ Error al cargar configuración: {str(e)}")
        return False

def test_monitor_ia():
    """Prueba el monitor de IA"""
    print("\nProbando monitor de IA local...")
    try:
        from monitor_ia_local import MonitorIALocal
        monitor = MonitorIALocal()
        resultado = monitor.verificar_estado()
        if resultado['estado'] == 'ok':
            print(f"✓ Monitor de IA funciona: {resultado['mensaje']}")
        else:
            print(f"⚠ Monitor de IA detectó problema: {resultado['mensaje']}")
        return True
    except Exception as e:
        print(f"✗ Error al probar monitor de IA: {str(e)}")
        return False

def main():
    print("=" * 60)
    print("PRUEBA DE INSTALACIÓN DEL SISTEMA DE AUDITORÍA")
    print("=" * 60)
    print()
    
    resultados = []
    
    resultados.append(("ollama ps", test_ollama_ps()))
    resultados.append(("Imports", test_imports()))
    resultados.append(("Configuración", test_config()))
    resultados.append(("Monitor IA", test_monitor_ia()))
    
    print("\n" + "=" * 60)
    print("RESUMEN DE PRUEBAS")
    print("=" * 60)
    
    for nombre, resultado in resultados:
        estado = "✓ OK" if resultado else "✗ FALLO"
        print(f"{nombre}: {estado}")
    
    todos_ok = all(r[1] for r in resultados)
    
    if todos_ok:
        print("\n✓ Todas las pruebas pasaron. El sistema está listo para usar.")
        print("\nPara iniciar el sistema:")
        print("  python auditor.py")
    else:
        print("\n⚠ Algunas pruebas fallaron. Revisa los errores arriba.")
        sys.exit(1)

if __name__ == "__main__":
    main()
