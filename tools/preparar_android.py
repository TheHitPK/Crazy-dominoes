"""Restaura las librerías de Godot en la plantilla de Android (android/build/libs).

    python tools/preparar_android.py

La APK se compila con Gradle (export_presets.cfg: gradle_build/use_gradle_build)
porque la plantilla de android/build lleva cambios propios: los enlaces de
invitación en src/main/AndroidManifest.xml y src/main/java/com/godot/game/GodotApp.java.

Esa plantilla se sube a GitHub, pero sus librerías (libs/*.aar, más de 100 MB
cada una) no caben: GitHub las rechaza. Tras clonar el proyecto en otro PC,
este script las saca de la plantilla de exportación de Godot instalada
(%APPDATA%/Godot/export_templates/<versión>/android_source.zip). No toca nada más
de android/build, así que los cambios propios se conservan.
"""
import os
import sys
import zipfile

VERSION = "4.7.2.stable"
ROOT = os.path.join(os.path.dirname(__file__), "..")
DEST = os.path.join(ROOT, "android", "build")


def main():
    appdata = os.environ.get("APPDATA", os.path.expanduser("~/.local/share"))
    source = os.path.join(appdata, "Godot", "export_templates", VERSION, "android_source.zip")
    if not os.path.exists(source):
        sys.exit("No encuentro %s: instala las plantillas de exportación de Godot %s." % (source, VERSION))
    if not os.path.isdir(DEST):
        sys.exit("No existe android/build: la plantilla debería venir en el repositorio.")
    with zipfile.ZipFile(source) as z:
        for name in z.namelist():
            if name.startswith("libs/") and not name.endswith("/"):
                out = os.path.join(DEST, name)
                os.makedirs(os.path.dirname(out), exist_ok=True)
                with z.open(name) as src, open(out, "wb") as dst:
                    dst.write(src.read())
                print("restaurado", name)


if __name__ == "__main__":
    main()
