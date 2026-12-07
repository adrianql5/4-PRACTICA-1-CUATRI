"""Genera las fuentes heterogéneas que lee la ETL de PDI a partir de los CSV
originales del dataset.

El enunciado permite transformar o dividir las fuentes para simular que
vienen de sistemas distintos. Este script SOLO cambia el formato: los
valores se copian tal cual vienen en los originales, con sus defectos
(espacio no separable en una categoría, espacios sobrantes en nombres y
tasas de merma…). La limpieza la hace la ETL de PDI.

    datos/originales/productos.csv           -> datos/fuentes/productos.xml
    datos/originales/mermas.csv              -> datos/fuentes/mermas.xlsx
    datos/originales/precios_mayoristas.csv  -> datos/fuentes/precios_mayoristas.csv (copia)
    datos/originales/ventas.csv              -> datos/fuentes/ventas/ventas_AAAA_MM.csv (36 ficheros)

datos/fuentes/festivos_china.csv no se toca (lo genera generar_festivos.py).

Es repetible: borra y vuelve a crear los ficheros que genera, y al final
comprueba que las fuentes contienen exactamente lo mismo que los originales.

Uso (desde la raíz de la práctica):
    pip install openpyxl
    python scripts/generar_fuentes.py
"""

from __future__ import annotations

import csv
import io
import shutil
import sys
from collections import OrderedDict
from pathlib import Path
from xml.etree import ElementTree as ET

from openpyxl import Workbook, load_workbook

RAIZ = Path(__file__).resolve().parent.parent
ORIGINALES = RAIZ / "datos" / "originales"
FUENTES = RAIZ / "datos" / "fuentes"
DIR_VENTAS = FUENTES / "ventas"


def leer_csv(fichero: Path, encoding: str = "utf-8") -> list[list[str]]:
    with open(fichero, encoding=encoding, newline="") as f:
        return list(csv.reader(f))


# ----------------------------------------------------------------- productos

def generar_productos_xml() -> int:
    """Catálogo en XML, agrupado por categoría:

    <catalogo>
      <categoria codigo="1011010101" nombre="Flower/Leaf Vegetables">
        <producto><codigo>102900005115168</codigo><nombre>Niushou Shengcai</nombre></producto>
        ...
    """
    filas = leer_csv(ORIGINALES / "productos.csv")
    cabecera, datos = filas[0], filas[1:]
    assert cabecera == ["Item Code", "Item Name", "Category Code", "Category Name"], cabecera

    categorias: OrderedDict[tuple[str, str], list[tuple[str, str]]] = OrderedDict()
    for codigo, nombre, cod_cat, nom_cat in datos:
        categorias.setdefault((cod_cat, nom_cat), []).append((codigo, nombre))

    raiz = ET.Element("catalogo", {"origen": "productos.csv (annex1.csv)"})
    for (cod_cat, nom_cat), productos in categorias.items():
        cat = ET.SubElement(raiz, "categoria", {"codigo": cod_cat, "nombre": nom_cat})
        for codigo, nombre in productos:
            prod = ET.SubElement(cat, "producto")
            ET.SubElement(prod, "codigo").text = codigo
            ET.SubElement(prod, "nombre").text = nombre
    ET.indent(raiz, space="  ")
    ET.ElementTree(raiz).write(FUENTES / "productos.xml", encoding="utf-8", xml_declaration=True)
    return len(datos)


# -------------------------------------------------------------------- mermas

def generar_mermas_xlsx() -> int:
    """Tasas de merma en Excel: una hoja "mermas" con las columnas originales.

    Todas las celdas son texto, con el valor exacto del CSV: el código no se
    convierte en número (Excel lo mostraría en notación científica) y la tasa
    conserva el espacio final que trae el original. El BOM del CSV es parte de
    la codificación del fichero, no un dato, y no pasa al Excel.
    """
    filas = leer_csv(ORIGINALES / "mermas.csv", encoding="utf-8-sig")
    assert filas[0] == ["Item Code", "Item Name", "Loss Rate (%)"], filas[0]

    libro = Workbook()
    hoja = libro.active
    hoja.title = "mermas"
    for fila in filas:
        hoja.append(fila)
    for celda in hoja["A"] + hoja["B"] + hoja["C"]:
        celda.number_format = "@"  # formato texto
    hoja.column_dimensions["A"].width = 20
    hoja.column_dimensions["B"].width = 42
    hoja.column_dimensions["C"].width = 14
    hoja.freeze_panes = "A2"
    libro.save(FUENTES / "mermas.xlsx")
    return len(filas) - 1


# ------------------------------------------------------------------ precios

def copiar_precios() -> int:
    shutil.copyfile(ORIGINALES / "precios_mayoristas.csv", FUENTES / "precios_mayoristas.csv")
    with open(FUENTES / "precios_mayoristas.csv", encoding="utf-8") as f:
        return sum(1 for _ in f) - 1


# ------------------------------------------------------------------- ventas

def generar_ventas_por_mes() -> dict[str, int]:
    """Parte ventas.csv en un fichero por mes, con la cabecera en cada uno.

    Se trabaja con las líneas tal cual (bytes), sin interpretar los números,
    para que cada línea quede idéntica a la original (también los finales de
    línea CRLF y los milisegundos con 0 a 3 cifras).
    """
    with open(ORIGINALES / "ventas.csv", "rb") as f:
        cabecera = f.readline()
        meses: OrderedDict[str, list[bytes]] = OrderedDict()
        for linea in f:
            if not linea.strip():
                continue
            mes = linea[:7].decode("ascii")  # AAAA-MM
            assert len(mes) == 7 and mes[4] == "-", linea
            meses.setdefault(mes, []).append(linea)

    DIR_VENTAS.mkdir(parents=True, exist_ok=True)
    cuenta = {}
    for mes, lineas in meses.items():
        nombre = f"ventas_{mes.replace('-', '_')}.csv"
        with open(DIR_VENTAS / nombre, "wb") as f:
            f.write(cabecera)
            f.writelines(lineas)
        cuenta[nombre] = len(lineas)
    return cuenta


# ------------------------------------------------------------- comprobación

def comprobar() -> None:
    """Relee las fuentes generadas y comprueba que tienen lo mismo que los originales."""
    # Productos
    originales = leer_csv(ORIGINALES / "productos.csv")[1:]
    xml = ET.parse(FUENTES / "productos.xml").getroot()
    leidos = [[p.findtext("codigo"), p.findtext("nombre"), c.get("codigo"), c.get("nombre")]
              for c in xml.findall("categoria") for p in c.findall("producto")]
    assert sorted(leidos) == sorted(originales), "productos.xml no coincide con productos.csv"

    # Mermas
    originales = leer_csv(ORIGINALES / "mermas.csv", encoding="utf-8-sig")
    hoja = load_workbook(FUENTES / "mermas.xlsx", read_only=True)["mermas"]
    leidos = [list(f) for f in hoja.iter_rows(values_only=True)]
    assert leidos == originales, "mermas.xlsx no coincide con mermas.csv"

    # Precios
    assert (FUENTES / "precios_mayoristas.csv").read_bytes() == \
        (ORIGINALES / "precios_mayoristas.csv").read_bytes(), "la copia de precios no coincide"

    # Ventas: la cabecera más las líneas de todos los meses, en orden, tienen
    # que dar exactamente el fichero original.
    original = (ORIGINALES / "ventas.csv").read_bytes()
    cabecera = original.split(b"\n", 1)[0] + b"\n"
    trozos = [cabecera]
    for fichero in sorted(DIR_VENTAS.glob("ventas_*.csv")):
        contenido = fichero.read_bytes()
        assert contenido.startswith(cabecera), f"{fichero.name} sin cabecera"
        trozos.append(contenido[len(cabecera):])
    assert b"".join(trozos) == original, "las ventas por mes no reconstruyen ventas.csv"


# --------------------------------------------------------------------- main

def main() -> int:
    FUENTES.mkdir(parents=True, exist_ok=True)
    # Borrar lo generado en ejecuciones anteriores (nunca festivos_china.csv).
    for viejo in [FUENTES / "productos.xml", FUENTES / "mermas.xlsx", FUENTES / "precios_mayoristas.csv"]:
        viejo.unlink(missing_ok=True)
    if DIR_VENTAS.exists():
        for viejo in DIR_VENTAS.glob("ventas_*.csv"):
            viejo.unlink()

    n_prod = generar_productos_xml()
    n_merm = generar_mermas_xlsx()
    n_prec = copiar_precios()
    ventas = generar_ventas_por_mes()
    comprobar()

    print(f"productos.xml            {n_prod:>9,} productos")
    print(f"mermas.xlsx              {n_merm:>9,} filas")
    print(f"precios_mayoristas.csv   {n_prec:>9,} filas")
    print(f"ventas/ventas_*.csv      {sum(ventas.values()):>9,} líneas en {len(ventas)} ficheros "
          f"({min(ventas)} … {max(ventas)})")
    print("Comprobación: las fuentes contienen exactamente lo mismo que los originales.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
