"""Genera datos/fuentes/festivos_china.csv a partir de los avisos oficiales
del Consejo de Estado chino (国务院办公厅) para 2020-2023.

Solo se listan los días especiales; cualquier fecha que no aparezca es un día
normal (laborable de lunes a viernes, descanso en fin de semana).

tipoDia:
  festivo                 -> día de vacaciones oficial (放假)
  laborable_recuperacion  -> sábado o domingo que se trabaja para compensar (调休上班)

Uso: python generar_festivos.py   (escribe el CSV en ../datos/fuentes/)
"""
import csv
from datetime import date, timedelta
from pathlib import Path

DOC_2020 = "国办发明电〔2019〕16号"
DOC_2020_EXT = "国办发明电〔2020〕1号"
DOC_2021 = "国办发明电〔2020〕27号"
DOC_2022 = "国办发明电〔2021〕11号"
DOC_2023 = "国办发明电〔2022〕16号"

NOMBRES = {
    "anio_nuevo": ("Año Nuevo", "元旦"),
    "primavera": ("Año Nuevo chino (Fiesta de la Primavera)", "春节"),
    "qingming": ("Festival de Qingming", "清明节"),
    "trabajo": ("Día del Trabajo", "劳动节"),
    "barco_dragon": ("Festival del Barco del Dragón", "端午节"),
    "medio_otono": ("Festival del Medio Otoño", "中秋节"),
    "nacional": ("Día Nacional", "国庆节"),
    "nacional_medio_otono": ("Día Nacional y Festival del Medio Otoño", "国庆节、中秋节"),
}

# (festivo, inicio, fin, [laborables de recuperación], documento)
CALENDARIO = [
    # 2020
    ("anio_nuevo", date(2020, 1, 1), date(2020, 1, 1), [], DOC_2020),
    # Original: 24-30 ene, con 19 ene y 1 feb laborables. La extensión por la
    # COVID alarga el festivo hasta el 2 feb, así que el 1 feb deja de trabajarse.
    ("primavera", date(2020, 1, 24), date(2020, 1, 30), [date(2020, 1, 19)], DOC_2020),
    ("primavera", date(2020, 1, 31), date(2020, 2, 2), [], DOC_2020_EXT),
    ("qingming", date(2020, 4, 4), date(2020, 4, 6), [], DOC_2020),
    ("trabajo", date(2020, 5, 1), date(2020, 5, 5), [date(2020, 4, 26), date(2020, 5, 9)], DOC_2020),
    ("barco_dragon", date(2020, 6, 25), date(2020, 6, 27), [date(2020, 6, 28)], DOC_2020),
    ("nacional_medio_otono", date(2020, 10, 1), date(2020, 10, 8), [date(2020, 9, 27), date(2020, 10, 10)], DOC_2020),
    # 2021
    ("anio_nuevo", date(2021, 1, 1), date(2021, 1, 3), [], DOC_2021),
    ("primavera", date(2021, 2, 11), date(2021, 2, 17), [date(2021, 2, 7), date(2021, 2, 20)], DOC_2021),
    ("qingming", date(2021, 4, 3), date(2021, 4, 5), [], DOC_2021),
    ("trabajo", date(2021, 5, 1), date(2021, 5, 5), [date(2021, 4, 25), date(2021, 5, 8)], DOC_2021),
    ("barco_dragon", date(2021, 6, 12), date(2021, 6, 14), [], DOC_2021),
    ("medio_otono", date(2021, 9, 19), date(2021, 9, 21), [date(2021, 9, 18)], DOC_2021),
    ("nacional", date(2021, 10, 1), date(2021, 10, 7), [date(2021, 9, 26), date(2021, 10, 9)], DOC_2021),
    # 2022
    ("anio_nuevo", date(2022, 1, 1), date(2022, 1, 3), [], DOC_2022),
    ("primavera", date(2022, 1, 31), date(2022, 2, 6), [date(2022, 1, 29), date(2022, 1, 30)], DOC_2022),
    ("qingming", date(2022, 4, 3), date(2022, 4, 5), [date(2022, 4, 2)], DOC_2022),
    ("trabajo", date(2022, 4, 30), date(2022, 5, 4), [date(2022, 4, 24), date(2022, 5, 7)], DOC_2022),
    ("barco_dragon", date(2022, 6, 3), date(2022, 6, 5), [], DOC_2022),
    ("medio_otono", date(2022, 9, 10), date(2022, 9, 12), [], DOC_2022),
    ("nacional", date(2022, 10, 1), date(2022, 10, 7), [date(2022, 10, 8), date(2022, 10, 9)], DOC_2022),
    # 2023 (el Año Nuevo 2023 empieza el 31/12/2022)
    ("anio_nuevo", date(2022, 12, 31), date(2023, 1, 2), [], DOC_2023),
    ("primavera", date(2023, 1, 21), date(2023, 1, 27), [date(2023, 1, 28), date(2023, 1, 29)], DOC_2023),
    ("qingming", date(2023, 4, 5), date(2023, 4, 5), [], DOC_2023),
    ("trabajo", date(2023, 4, 29), date(2023, 5, 3), [date(2023, 4, 23), date(2023, 5, 6)], DOC_2023),
    ("barco_dragon", date(2023, 6, 22), date(2023, 6, 24), [date(2023, 6, 25)], DOC_2023),
    ("nacional_medio_otono", date(2023, 9, 29), date(2023, 10, 6), [date(2023, 10, 7), date(2023, 10, 8)], DOC_2023),
]


def filas():
    for clave, ini, fin, laborables, doc in CALENDARIO:
        es, zh = NOMBRES[clave]
        d = ini
        while d <= fin:
            yield (d.isoformat(), "festivo", es, zh, doc)
            d += timedelta(days=1)
        for d in laborables:
            yield (d.isoformat(), "laborable_recuperacion", es, zh, doc)


def main():
    salida = Path(__file__).resolve().parent.parent / "datos" / "fuentes" / "festivos_china.csv"
    salida.parent.mkdir(parents=True, exist_ok=True)
    datos = sorted(filas())
    with open(salida, "w", encoding="utf-8", newline="") as f:
        w = csv.writer(f, lineterminator="\n")
        w.writerow(["fecha", "tipoDia", "nombreFestivo", "nombreFestivoZh", "documentoOficial"])
        w.writerows(datos)
    print(f"{len(datos)} filas -> {salida}")


if __name__ == "__main__":
    main()
