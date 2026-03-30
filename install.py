"""
Script de instalación del sistema de auditoría
"""
import os
import sys
import subprocess
import shutil
from pathlib import Path

def verificar_requisitos():
    """Verifica que se cumplan los requisitos del sistema"""
    print("=" * 60)
    print("Verificando requisitos del sistema...")
    print("=" * 60)
    
    requisitos_ok = True
    
    # Verificar Python
    print(f"✓ Python {sys.version}")
    
    # Verificar ollama
    try:
        result = subprocess.run(['ollama', '--version'], capture_output=True, text=True, timeout=5)
        if result.returncode == 0:
            print(f"✓ Ollama instalado: {result.stdout.strip()}")
        else:
            print("✗ Ollama no responde correctamente")
            requisitos_ok = False
    except FileNotFoundError:
        print("✗ Ollama no encontrado. Asegúrate de que esté instalado y en el PATH")
        requisitos_ok = False
    except Exception as e:
        print(f"✗ Error al verificar Ollama: {str(e)}")
        requisitos_ok = False
    
    # Verificar pip
    try:
        result = subprocess.run([sys.executable, '-m', 'pip', '--version'], capture_output=True, text=True)
        if result.returncode == 0:
            print(f"✓ pip disponible")
        else:
            print("✗ pip no disponible")
            requisitos_ok = False
    except Exception as e:
        print(f"✗ Error al verificar pip: {str(e)}")
        requisitos_ok = False
    
    print("=" * 60)
    return requisitos_ok

def crear_entorno_virtual():
    """Crea un entorno virtual de Python"""
    print("\n" + "=" * 60)
    print("Creando entorno virtual de Python...")
    print("=" * 60)
    
    script_dir = Path(__file__).parent
    venv_dir = script_dir / "venv"
    
    if venv_dir.exists():
        respuesta = input("El entorno virtual ya existe. ¿Deseas recrearlo? (s/N): ").strip().lower()
        if respuesta == 's':
            import shutil
            shutil.rmtree(venv_dir)
        else:
            print("✓ Usando entorno virtual existente")
            return True
    
    try:
        result = subprocess.run(
            [sys.executable, '-m', 'venv', str(venv_dir)],
            check=True
        )
        print("✓ Entorno virtual creado correctamente")
        return True
    except subprocess.CalledProcessError as e:
        print(f"✗ Error al crear entorno virtual: {str(e)}")
        print("   Asegúrate de tener python3-venv instalado:")
        print("   sudo apt install python3-venv")
        return False
    except Exception as e:
        print(f"✗ Error inesperado: {str(e)}")
        return False

def instalar_dependencias():
    """Instala las dependencias de Python en el entorno virtual"""
    print("\n" + "=" * 60)
    print("Instalando dependencias de Python en el entorno virtual...")
    print("=" * 60)
    
    script_dir = Path(__file__).parent
    venv_dir = script_dir / "venv"
    requirements_file = script_dir / "requirements.txt"
    
    if not requirements_file.exists():
        print("✗ No se encontró requirements.txt")
        return False
    
    # Determinar el ejecutable de pip según el sistema operativo
    if sys.platform == 'win32':
        pip_exe = venv_dir / "Scripts" / "pip.exe"
        python_exe = venv_dir / "Scripts" / "python.exe"
    else:
        pip_exe = venv_dir / "bin" / "pip"
        python_exe = venv_dir / "bin" / "python"
    
    try:
        # Actualizar pip primero
        subprocess.run([str(python_exe), '-m', 'pip', 'install', '--upgrade', 'pip'], check=True)
        
        # Instalar dependencias
        result = subprocess.run(
            [str(pip_exe), 'install', '-r', str(requirements_file)],
            check=True
        )
        print("✓ Dependencias instaladas correctamente en el entorno virtual")
        return True
    except subprocess.CalledProcessError as e:
        print(f"✗ Error al instalar dependencias: {str(e)}")
        return False
    except Exception as e:
        print(f"✗ Error inesperado: {str(e)}")
        return False

def crear_archivo_env():
    """Crea el archivo .env si no existe"""
    print("\n" + "=" * 60)
    print("Configurando archivo .env...")
    print("=" * 60)
    
    env_file = Path(__file__).parent / ".env"
    env_example = Path(__file__).parent / "env.example"
    
    if env_file.exists():
        print("✓ El archivo .env ya existe")
        respuesta = input("¿Deseas sobrescribirlo? (s/N): ").strip().lower()
        if respuesta != 's':
            print("Manteniendo archivo .env existente")
            return True
    
    if env_example.exists():
        # Copiar el ejemplo
        shutil.copy(env_example, env_file)
        print("✓ Archivo .env creado desde env.example")
        print("\n⚠️  IMPORTANTE: Edita el archivo .env con tus configuraciones:")
        print(f"   {env_file.absolute()}")
        return True
    else:
        print("✗ No se encontró env.example")
        return False

def crear_servicio_systemd():
    """Crea un archivo de servicio systemd para Linux"""
    print("\n" + "=" * 60)
    print("Creando servicio systemd...")
    print("=" * 60)
    
    script_dir = Path(__file__).parent.absolute()
    venv_dir = script_dir / "venv"
    python_path = venv_dir / "bin" / "python"
    auditor_script = script_dir / "auditor.py"
    
    servicio_content = f"""[Unit]
Description=Sistema de Auditoría IA - Monitoreo de Ollama
After=network.target

[Service]
Type=simple
User={os.getenv('USER', 'root')}
WorkingDirectory={script_dir}
Environment="PATH={os.getenv('PATH', '')}"
ExecStart={python_path} {auditor_script}
Restart=always
RestartSec=10
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
"""
    
    servicio_file = script_dir / "auditor-ia.service"
    
    try:
        with open(servicio_file, 'w') as f:
            f.write(servicio_content)
        print(f"✓ Archivo de servicio creado: {servicio_file}")
        print("\nPara instalar el servicio, ejecuta:")
        print(f"  sudo cp {servicio_file} /etc/systemd/system/")
        print("  sudo systemctl daemon-reload")
        print("  sudo systemctl enable auditor-ia.service")
        print("  sudo systemctl start auditor-ia.service")
        print("\nPara ver el estado:")
        print("  sudo systemctl status auditor-ia.service")
        return True
    except Exception as e:
        print(f"✗ Error al crear archivo de servicio: {str(e)}")
        return False

def crear_servicio_windows():
    """Crea un script para ejecutar como servicio en Windows"""
    print("\n" + "=" * 60)
    print("Creando script de servicio para Windows...")
    print("=" * 60)
    
    script_dir = Path(__file__).parent.absolute()
    python_path = sys.executable
    service_script = script_dir / "run_service.py"
    
    vbs_content = f'''Set WshShell = CreateObject("WScript.Shell")
WshShell.Run "{python_path} {service_script}", 0
Set WshShell = Nothing
'''
    
    vbs_file = script_dir / "start_auditor.vbs"
    
    try:
        with open(vbs_file, 'w') as f:
            f.write(vbs_content)
        print(f"✓ Script VBS creado: {vbs_file}")
        print("\nPara ejecutar en segundo plano:")
        print(f"  wscript {vbs_file}")
        print("\nO usa el Task Scheduler de Windows para ejecutarlo al inicio")
        return True
    except Exception as e:
        print(f"✗ Error al crear script VBS: {str(e)}")
        return False

def main():
    """Función principal de instalación"""
    print("=" * 60)
    print("INSTALACIÓN DEL SISTEMA DE AUDITORÍA IA")
    print("=" * 60)
    print()
    
    # Verificar requisitos
    if not verificar_requisitos():
        print("\n❌ No se cumplen los requisitos. Por favor, instálalos antes de continuar.")
        sys.exit(1)
    
    # Crear entorno virtual
    if not crear_entorno_virtual():
        print("\n❌ Error al crear entorno virtual")
        sys.exit(1)
    
    # Instalar dependencias
    if not instalar_dependencias():
        print("\n❌ Error al instalar dependencias")
        sys.exit(1)
    
    # Crear archivo .env
    if not crear_archivo_env():
        print("\n⚠️  No se pudo crear el archivo .env. Créalo manualmente.")
    
    # Crear servicios según el sistema operativo
    if sys.platform == 'linux':
        crear_servicio_systemd()
    elif sys.platform == 'win32':
        crear_servicio_windows()
    else:
        print("\n⚠️  Sistema operativo no reconocido. Configura el servicio manualmente.")
    
    print("\n" + "=" * 60)
    print("INSTALACIÓN COMPLETADA")
    print("=" * 60)
    print("\nPróximos pasos:")
    print("1. Edita el archivo .env con tus configuraciones de email y Ollama")
    print("2. Activa el entorno virtual y prueba el sistema:")
    if sys.platform == 'win32':
        print("   venv\\Scripts\\activate")
    else:
        print("   source venv/bin/activate")
    print("   python auditor.py")
    print("3. Si funciona correctamente, configura el servicio para ejecutarse automáticamente")
    print("\nNOTA: El servicio systemd ya está configurado para usar el entorno virtual.")
    print("Para más información, consulta los scripts de inicio:")
    print("  - run_service.py (modo servicio con reinicio automático)")
    print("  - auditor.py (modo normal)")

if __name__ == "__main__":
    main()
