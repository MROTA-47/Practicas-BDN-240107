#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Verifica que el MERE y el diccionario correspondan con la base MySQL real."""

from __future__ import annotations

import json
import os
import sys

import pymysql

HOST, PORT, USER, PASSWORD, DATABASE = "127.0.0.1", 40107, "root", "1234", "db_test"
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ARCHIFY = os.path.join(ROOT, "docs", "archify")

checks = []


def check(name, ok, detail=""):
    checks.append((name, bool(ok), detail))
    print(f"[{'PASS' if ok else 'FAIL'}] {name}{(' -> ' + detail) if detail else ''}")


def main():
    with open(os.path.join(ARCHIFY, "archify_modelo.json"), encoding="utf-8") as fh:
        model = json.load(fh)
    with open(os.path.join(ARCHIFY, "diccionario_datos.json"), encoding="utf-8") as fh:
        dictionary = json.load(fh)

    conn = pymysql.connect(host=HOST, port=PORT, user=USER, password=PASSWORD,
                           database=DATABASE, charset="utf8mb4")
    cur = conn.cursor()

    cur.execute("""
        SELECT TABLE_NAME FROM information_schema.TABLES
        WHERE TABLE_SCHEMA=%s AND TABLE_TYPE='BASE TABLE' ORDER BY TABLE_NAME
    """, (DATABASE,))
    db_tables = [r[0] for r in cur.fetchall()]

    cur.execute("""
        SELECT COUNT(*) FROM information_schema.KEY_COLUMN_USAGE
        WHERE TABLE_SCHEMA=%s AND REFERENCED_TABLE_NAME IS NOT NULL
    """, (DATABASE,))
    db_fks = cur.fetchone()[0]

    model_tables = sorted(e["id"] for e in model["entities"])
    dict_tables = sorted(t["name"] for t in dictionary["tables"])

    check("25 tablas en MySQL", len(db_tables) == 25, str(len(db_tables)))
    check("25 entidades en el MERE", len(model_tables) == 25, str(len(model_tables)))
    check("25 tablas en el diccionario", len(dict_tables) == 25, str(len(dict_tables)))
    check("MERE y MySQL coinciden", model_tables == db_tables,
          f"{len(set(model_tables) ^ set(db_tables))} diferencias")
    check("Diccionario y MySQL coinciden", dict_tables == db_tables,
          f"{len(set(dict_tables) ^ set(db_tables))} diferencias")
    check("32 relaciones en el MERE", len(model["relationships"]) == 32,
          str(len(model["relationships"])))
    check("32 llaves foráneas en MySQL", db_fks == 32, str(db_fks))

    # Columna por columna
    mismatched = []
    for table in dictionary["tables"]:
        cur.execute("""
            SELECT COLUMN_NAME, COLUMN_TYPE FROM information_schema.COLUMNS
            WHERE TABLE_SCHEMA=%s AND TABLE_NAME=%s ORDER BY ORDINAL_POSITION
        """, (DATABASE, table["name"]))
        db_cols = [(r[0], r[1]) for r in cur.fetchall()]
        doc_cols = [(c["name"], c["type"]) for c in table["columns"]]
        if db_cols != doc_cols:
            mismatched.append(table["name"])
    check("Columnas y tipos coinciden en las 25 tablas", not mismatched,
          ", ".join(mismatched) if mismatched else "25/25")

    # Conteos reales
    bad_counts = []
    for table in dictionary["tables"]:
        cur.execute(f"SELECT COUNT(*) FROM `{table['name']}`")
        real = cur.fetchone()[0]
        if real != table["row_count"]:
            bad_counts.append(f"{table['name']} ({table['row_count']} != {real})")
    check("Conteos de registros actualizados", not bad_counts,
          ", ".join(bad_counts) if bad_counts else "25/25")

    # Archivos entregables
    for name in ("archify_nativo.html", "archify_modelo.json",
                 "diccionario_datos.json", "README.md"):
        path = os.path.join(ARCHIFY, name)
        check(f"Archivo {name}", os.path.exists(path),
              f"{os.path.getsize(path):,} bytes" if os.path.exists(path) else "faltante")
    md = os.path.join(ROOT, "docs", "DICCIONARIO_DATOS.md")
    check("Diccionario Markdown", os.path.exists(md),
          f"{os.path.getsize(md):,} bytes" if os.path.exists(md) else "faltante")

    cur.close()
    conn.close()

    failed = [c for c in checks if not c[1]]
    print()
    print(f"RESULTADO: {len(checks) - len(failed)}/{len(checks)} verificaciones correctas")
    if failed:
        sys.exit(1)


if __name__ == "__main__":
    main()
