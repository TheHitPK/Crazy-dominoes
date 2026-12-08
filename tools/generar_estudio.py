"""Genera la marca del estudio Super Yoggos a partir de su logo (Python 3 + Pillow + numpy).

    python tools/generar_estudio.py

Fuente: marca_estudio/logo_original.jpg (el logo del estudio: cartel con
"SUPER YOGGOS", el personaje con corona y capa asomando por detrás, sobre un
degradado de cielo a arena). Si cambia el logo, se sustituye esa imagen y se
vuelve a ejecutar este script. Cuanta más resolución tenga, más nítido sale.

El recorte se hace por partes, sin librerías de visión:
- el cartel: todo lo que encierra su contorno azul oscuro, más el borde crema;
- el personaje: arriba el fondo es celeste, así que lo que no es celeste
  (canal azul bajo u oscuro) y queda encima del cartel es el personaje.

Deja en assets/brand/ las capas de la animación de entrada (scripts/intro.gd):
- intro_fondo.png: el degradado con el resplandor (también es la pantalla de
  arranque de Godot, project.godot);
- intro_cartel.png: el cartel sin el personaje;
- intro_mascota.png: solo el personaje, del mismo tamaño que el cartel para
  dibujarlos en el mismo rectángulo.

Y en marca_estudio/ (lleva .gdignore: Godot no las importa):
- logo_512.png / logo_1080.png: icono del desarrollador en Google Play y redes;
- logo_transparente.png: el cartel con el personaje sin fondo;
- banner_4096x2304.png: cabecera de la página del desarrollador en Google Play;
- firma.png: el logo pequeño para la pantalla de carga de cada juego
  (la usa tools/generar_marca.py).
"""
import os

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.join(os.path.dirname(__file__), "..")
OUT = os.path.join(ROOT, "marca_estudio")
SOURCE = os.path.join(OUT, "logo_original.jpg")
BRAND = os.path.join(ROOT, "assets", "brand")

## Colores del degradado del logo (muestreados de la imagen original).
SKY = (148, 217, 249)
SAND = (251, 222, 155)
## Ancho del borde crema alrededor del contorno oscuro del cartel (px en la original).
BORDER = 15
## Corte entre el personaje y el cartel en la imagen original (x, y): por
## encima de y (justo sobre las letras de "SUPER") y a la derecha de x (el
## brazo izquierdo del personaje). Si cambia el logo, hay que volver a medirlo.
CUT = (440, 422)


def _img(mask):
    return Image.fromarray(mask.astype(np.uint8) * 255).copy()


def _fill_outside(mask):
    """Todo lo que no se alcanza desde la esquina sin cruzar `mask` (rellena huecos)."""
    bar = _img(mask)
    ImageDraw.floodfill(bar, (0, 0), 128)
    return np.array(bar) != 128


def _grow(mask, size):
    return np.array(_img(mask).filter(ImageFilter.MaxFilter(size))) > 0


def cut_out():
    """Recorta el logo: devuelve (imagen RGBA del logo entero, máscara del
    personaje), ya encuadrados en el rectángulo del logo."""
    src = Image.open(SOURCE).convert("RGB")
    im = np.asarray(src).astype(float)
    r, g, b = im[..., 0], im[..., 1], im[..., 2]
    lum = im @ [0.299, 0.587, 0.114]
    # Cartel: el contorno oscuro cerrado, relleno, más su borde crema.
    plate = _fill_outside(_grow(lum < 80, 3))
    plate_full = _grow(plate, BORDER * 2 + 1)
    # Personaje: encima del cartel el fondo es celeste o el resplandor (R o G
    # por debajo de 250, azul alto); el borde crema del personaje es casi
    # blanco (R y G >= 250) y el resto de él, de color u oscuro.
    top = (np.minimum(r, g) >= 250) | (b < 208) | (lum < 150)
    # Más abajo del corte ya manda el cartel (y el fondo es arena: no sirve la regla).
    top[CUT[1] + 12:, :] = False
    top = np.array(_img(top).filter(ImageFilter.MedianFilter(5))) > 0
    logo = _fill_outside(plate_full | top)
    logo = np.array(_img(logo).filter(ImageFilter.MedianFilter(7))) > 0
    # Separación personaje / cartel: la capa del personaje tiene el mismo azul
    # marino que el cartel, así que no se separan por color sino por una línea:
    # todo lo que queda por encima de las letras de "SUPER" y a la derecha
    # del brazo izquierdo del personaje es el personaje (ver CUT).
    h, w = logo.shape
    rows = np.arange(h)[:, None]
    cols = np.arange(w)[None, :]
    mascot = (rows < CUT[1]) & (cols >= CUT[0])
    # Borde suave (antialias) y recorte al rectángulo del logo con margen.
    alpha = _img(logo).filter(ImageFilter.GaussianBlur(0.9))
    rgba = src.convert("RGBA")
    rgba.putalpha(alpha)
    box = alpha.getbbox()
    pad = 8
    box = (box[0] - pad, box[1] - pad, box[2] + pad, box[3] + pad)
    mascot_alpha = Image.fromarray(np.minimum(np.array(alpha), mascot.astype(np.uint8) * 255))
    return rgba.crop(box), mascot_alpha.crop(box)


def gradient(w, h, glow_at=0.42, glow=0.55):
    """Degradado de cielo a arena con un resplandor blanco detrás del logo."""
    ys, xs = np.mgrid[0:h, 0:w].astype(float)
    t = np.clip((ys / h - 0.15) / 0.75, 0, 1)[..., None]
    t = t * t * (3 - 2 * t)
    col = np.array(SKY) * (1 - t) + np.array(SAND) * t
    d = np.sqrt(((xs - w * 0.5) / (w * 0.6)) ** 2 + ((ys - h * glow_at) / (w * 0.6)) ** 2)
    g = np.clip(1 - d, 0, 1)[..., None] ** 2 * glow
    col = col + (np.array((255, 255, 240)) - col) * g
    return Image.fromarray(col.clip(0, 255).astype(np.uint8), "RGB")


def ring(img, center, radius, width, alpha):
    """El aro claro del fondo del logo."""
    lay = Image.new("RGBA", img.size, (0, 0, 0, 0))
    ImageDraw.Draw(lay).ellipse((center[0] - radius, center[1] - radius, center[0] + radius, center[1] + radius),
                                outline=(255, 255, 255, alpha), width=width)
    out = img.convert("RGBA")
    out.alpha_composite(lay.filter(ImageFilter.GaussianBlur(width * 0.35)))
    return out.convert("RGB")


def scaled(img, height):
    return img.resize((int(img.width * height / img.height), int(height)), Image.LANCZOS)


def firma(height=64):
    """El logo pequeño (cartel y personaje) para la pantalla de carga de cada juego."""
    logo, _ = cut_out()
    return scaled(logo, int(height * 2.6))


def main():
    logo, mascot_alpha = cut_out()
    # Capas de la entrada: el cartel sin el personaje y el personaje solo.
    a = np.array(logo.getchannel("A"))
    m = np.array(mascot_alpha)
    cartel = logo.copy()
    cartel.putalpha(Image.fromarray(np.where(m > 0, 0, a).astype(np.uint8)))
    mascota = logo.copy()
    mascota.putalpha(mascot_alpha)
    cartel.save(os.path.join(BRAND, "intro_cartel.png"))
    mascota.save(os.path.join(BRAND, "intro_mascota.png"))
    gradient(1080, 1920).save(os.path.join(BRAND, "intro_fondo.png"))

    os.makedirs(OUT, exist_ok=True)
    open(os.path.join(OUT, ".gdignore"), "w").close()
    src = Image.open(SOURCE).convert("RGB")
    big = src.resize((1080, 1080), Image.LANCZOS)
    big.save(os.path.join(OUT, "logo_1080.png"))
    src.resize((512, 512), Image.LANCZOS).save(os.path.join(OUT, "logo_512.png"))
    logo.save(os.path.join(OUT, "logo_transparente.png"))
    w, h = 4096, 2304
    banner = ring(gradient(w, h, glow_at=0.5, glow=0.6), (w // 2, h // 2), int(h * 0.46), 18, 90).convert("RGBA")
    lb = scaled(logo, h * 0.6)
    banner.alpha_composite(lb, ((w - lb.width) // 2, (h - lb.height) // 2))
    banner.convert("RGB").save(os.path.join(OUT, "banner_4096x2304.png"))
    firma().save(os.path.join(OUT, "firma.png"))
    print("marca del estudio generada en", os.path.abspath(OUT))


if __name__ == "__main__":
    main()
