"""Empaqueta o código + dependencias nun zip para Lambda (build/lambda.zip).

Uso:  uv run scripts/build.py

Pillow ten código nativo: aínda que esteades en Windows/macOS hai que descargar
a versión para Linux (a que corre dentro do contedor Lambda), non a vosa.
"""
import platform
import shutil
import subprocess
import time
import zipfile
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
BUILD = RAIZ / "build"
PAQUETE = BUILD / "package"

# Floci executa as Lambdas en contedores Docker coa arquitectura da máquina
# (arm64 en Mac con Apple Silicon, x86_64 en PCs Intel/AMD): Pillow debe
# descargarse para esa mesma arquitectura ou fallará ao importar PIL._imaging.
ARQ = "aarch64" if platform.machine().lower() in ("arm64", "aarch64") else "x86_64"

# En Windows, OneDrive/antivirus poden bloquear ficheiros asi que reintentamos.
for _ in range(10):
    try:
        shutil.rmtree(BUILD)
        break
    except FileNotFoundError:
        break
    except PermissionError:
        time.sleep(1)
else:
    raise SystemExit("Non se puido borrar build/. Pechade o que o estea usando e probade de novo.")
PAQUETE.mkdir(parents=True)

subprocess.run(
    [
        "uv", "pip", "install", "pillow",
        "--target", str(PAQUETE),
        "--python-platform", f"{ARQ}-manylinux2014",
        "--python-version", "3.13",
        "--only-binary", ":all:",
    ],
    check=True,
)
shutil.copytree(RAIZ / "src" / "imaxes", PAQUETE / "imaxes",
                ignore=shutil.ignore_patterns("__pycache__"))

destino = BUILD / "lambda.zip"
with zipfile.ZipFile(destino, "w", zipfile.ZIP_DEFLATED) as z:
    for f in PAQUETE.rglob("*"):
        if f.is_file() and "__pycache__" not in f.parts:
            z.write(f, f.relative_to(PAQUETE))
print(f"OK: {destino} ({destino.stat().st_size / 1e6:.1f} MB)")
