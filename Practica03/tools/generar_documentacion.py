#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Genera la documentacion tecnica de la Practica 03 a partir de la base real:

  docs/DICCIONARIO_DATOS.md          Diccionario de datos legible
  docs/archify/diccionario_datos.json Diccionario en formato maquina
  docs/archify/archify_modelo.json    Modelo MERE (esquema Archify)
  docs/archify/archify_nativo.html    Visor MERE autocontenido + diccionario

Uso:
  python tools/generar_documentacion.py
  python tools/generar_documentacion.py --database db_test_doc
  python tools/generar_documentacion.py --archify-base   # tambien sobrescribe Archify

Por omision solo escribe docs/DICCIONARIO_DATOS.md. Los archivos Archify
(diccionario_datos.json, archify_modelo.json y archify_nativo.html) los genera
tools/generar_diccionario_interactivo.py; usa --archify-base solo si necesitas
la version base de respaldo.

Requiere PyMySQL y una instancia MySQL (por omision 127.0.0.1:40107 / db_test).
"""

from __future__ import annotations

import argparse
import html
import json
import os
from collections import OrderedDict
from datetime import datetime
from decimal import Decimal

import pymysql

HOST = os.environ.get("MYSQL_HOST", "127.0.0.1")
PORT = int(os.environ.get("MYSQL_PORT", "40107"))
USER = os.environ.get("MYSQL_USER", "root")
PASSWORD = os.environ.get("MYSQL_PWD", "")
DATABASE = os.environ.get("MYSQL_DATABASE", "db_test")
DISPLAY_NAME = DATABASE
SERVER_VERSION = ""

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DOCS = os.path.join(ROOT, "docs")
ARCHIFY = os.path.join(DOCS, "archify")

# ---------------------------------------------------------------------------
# Descripciones de negocio
# ---------------------------------------------------------------------------

TABLE_DESCRIPTIONS = {
    "tb_addresses": "Direcciones de envío y facturación registradas por los usuarios.",
    "tb_carriers": "Paqueterías que trasladan los envíos a domicilio.",
    "tb_carts": "Carritos de compra; cada usuario posee como máximo uno activo.",
    "tb_countries": "Catálogo de países con su región geográfica.",
    "tb_coupons": "Cupones de descuento aplicables al total de una orden.",
    "tb_inventory": "Existencias de cada producto por almacén, con stock reservado y punto de reorden.",
    "tb_logs": "Bitácora central de auditoría. Almacena las operaciones realizadas por los 72 triggers.",
    "tb_orders": "Órdenes de compra generadas por los usuarios.",
    "tb_payments": "Pago asociado a cada orden (relación 1:1).",
    "tb_people": "Datos personales del usuario (relación 1:1 con tb_users).",
    "tb_products": "Catálogo de productos publicados por los vendedores remotos.",
    "tb_reviews": "Reseñas y calificaciones de productos escritas por los usuarios.",
    "tb_roles": "Catálogo de los siete roles del sistema.",
    "tb_shipments": "Envíos y guías de rastreo asociados a las órdenes pagadas.",
    "tb_suppliers": "Proveedores que abastecen el catálogo de productos.",
    "tb_transactions": "Transacciones procesadas por la pasarela de pagos.",
    "tb_users": "Cuentas de acceso al sistema (credenciales y estado).",
    "tb_warehouses": "Almacenes físicos donde se resguarda el inventario.",
    "tbc_categories": "Categorías y subcategorías del catálogo; jerarquía por autorreferencia.",
    "tbd_carts_products": "Detalle N:M de productos agregados a cada carrito.",
    "tbd_orders_products": "Detalle N:M de productos incluidos en cada orden.",
    "tbd_products_categories": "Relación N:M entre productos y categorías/subcategorías.",
    "tbd_products_users_providers": "Relación N:M producto–vendedor con el tipo de propiedad.",
    "tbd_users_roles": "Asignación N:M de roles a usuarios e indicador de rol predeterminado.",
    "tbd_users_wishlist_products": "Lista de deseos N:M entre usuarios y productos.",
}

COLUMN_DESCRIPTIONS = {
    "ID": "Identificador único autoincremental del registro (llave primaria).",
    "user_ID": "Usuario al que pertenece el registro (FK a tb_users).",
    "country_ID": "País asociado al registro (FK a tb_countries).",
    "address_type": "Tipo de dirección: Envio o Facturacion.",
    "street": "Calle, número y datos de ubicación de la dirección.",
    "city": "Ciudad de la dirección.",
    "state": "Estado o provincia de la dirección.",
    "postal_code": "Código postal de la dirección.",
    "is_default": "Indica si es la dirección predeterminada del usuario (b'1' = sí).",
    "status": "Estado lógico del registro (b'1' activo / b'0' inactivo).",
    "creation_date": "Fecha y hora de creación del registro.",
    "last_update": "Fecha y hora de la última actualización.",
    "name": "Nombre del registro.",
    "tracking_url": "URL de rastreo del envío en el sitio de la paquetería.",
    "phone": "Teléfono de contacto.",
    "iso_code": "Código ISO del país (tres letras).",
    "region": "Región o continente al que pertenece el país.",
    "code": "Código único del cupón.",
    "description": "Descripción del registro.",
    "discount_type": "Tipo de descuento: Porcentaje o Monto.",
    "discount_value": "Valor del descuento aplicado.",
    "valid_from": "Fecha de inicio de vigencia del cupón.",
    "valid_to": "Fecha de fin de vigencia del cupón.",
    "usage_limit": "Número máximo de usos permitidos.",
    "used_count": "Número de veces que se ha utilizado el cupón.",
    "product_ID": "Producto relacionado (FK a tb_products).",
    "warehouse_ID": "Almacén donde se resguarda la existencia (FK a tb_warehouses).",
    "stock": "Cantidad de unidades disponibles.",
    "reserved_stock": "Unidades reservadas por órdenes en proceso.",
    "reorder_level": "Nivel mínimo de existencias que dispara el reabastecimiento.",
    "last_restock": "Fecha y hora del último reabastecimiento.",
    "table_name": "Nombre de la tabla auditada.",
    "table_operation": "Tipo de operación auditada: Create, Read, Update o Delete.",
    "db_user": "Usuario de conexión que ejecutó la operación (USER()).",
    "entity_id": "Identificador del registro afectado en la tabla auditada.",
    "operation_description": "Descripción textual del cambio realizado.",
    "operation_date": "Fecha y hora en que se registró la operación.",
    "operation_status": "Resultado de la operación (b'1' exitosa).",
    "order_ID": "Orden relacionada (FK a tb_orders).",
    "order_number": "Folio único de la orden.",
    "shipping_address_ID": "Dirección de envío de la orden (FK opcional).",
    "coupon_ID": "Cupón aplicado a la orden (FK opcional).",
    "subtotal": "Importe antes de impuestos y envío.",
    "tax": "Importe de impuestos de la orden.",
    "shipping_cost": "Costo de envío de la orden.",
    "total": "Importe total de la orden.",
    "method": "Método de pago utilizado.",
    "amount": "Monto de la operación.",
    "reference": "Referencia única del pago.",
    "paid_at": "Fecha y hora en que se confirmó el pago.",
    "first_name": "Nombre(s) de la persona.",
    "last_name": "Apellido(s) de la persona.",
    "birth_date": "Fecha de nacimiento.",
    "gender": "Género de la persona: M, F u Otro.",
    "document_number": "Número de documento de identidad (opcional).",
    "sku": "Código SKU único del producto.",
    "price": "Precio unitario de venta.",
    "supplier_ID": "Proveedor del producto (FK a tb_suppliers).",
    "rating": "Calificación del producto de 1 a 5.",
    "comment": "Comentario de la reseña.",
    "role_ID": "Rol asignado (FK a tb_roles).",
    "tracking_number": "Número de guía único del envío.",
    "shipped_at": "Fecha y hora de salida del envío.",
    "delivered_at": "Fecha y hora de entrega del envío.",
    "address_ID": "Dirección de entrega del envío (FK opcional).",
    "tax_id": "Identificación fiscal (RFC) del proveedor.",
    "transaction_code": "Código único de la transacción.",
    "gateway": "Pasarela de pago que procesó la transacción.",
    "response_code": "Código de respuesta devuelto por la pasarela.",
    "created_at": "Fecha y hora de creación de la transacción.",
    "payment_ID": "Pago relacionado (FK a tb_payments).",
    "nick": "Alias único del usuario en el sistema.",
    "password": "Hash seguro de la contraseña (nunca en texto plano).",
    "last_login": "Fecha y hora del último inicio de sesión.",
    "location": "Ubicación física del almacén.",
    "capacity": "Capacidad máxima de almacenamiento.",
    "sup_id_category": "Categoría padre (autorreferencia a tbc_categories.ID).",
    "cart_ID": "Carrito relacionado (FK a tb_carts).",
    "quantity": "Cantidad de unidades.",
    "unit_price": "Precio unitario al momento de la operación.",
    "added_at": "Fecha y hora en que se agregó el producto.",
    "discount": "Descuento aplicado a la línea.",
    "category_ID": "Categoría relacionada (FK a tbc_categories).",
    "type_ownership": "Tipo de relación del vendedor con el producto: Owner, Reseller o Distributor.",
    "avalaible_date": "Fecha desde la que el producto está disponible para el vendedor.",
    "carrier_ID": "Paquetería del envío (FK a tb_carriers).",
}

TABLE_COLUMN_OVERRIDES = {
    ("tb_carriers", "name"): "Nombre de la paquetería.",
    ("tb_countries", "name"): "Nombre oficial del país.",
    ("tb_products", "name"): "Nombre comercial del producto.",
    ("tb_suppliers", "name"): "Razón social del proveedor.",
    ("tb_warehouses", "name"): "Nombre del almacén.",
    ("tb_roles", "name"): "Nombre del rol: superadmin, admin, support, seller, buyer, common_user o user_not_registered.",
    ("tbc_categories", "name"): "Nombre de la categoría o subcategoría.",
    ("tb_users", "email"): "Correo electrónico único del usuario.",
    ("tb_suppliers", "email"): "Correo de contacto del proveedor.",
    ("tb_roles", "description"): "Responsabilidades y alcance del rol.",
    ("tb_coupons", "description"): "Descripción o campaña del cupón.",
    ("tb_products", "description"): "Descripción comercial del producto.",
    ("tbc_categories", "description"): "Descripción de la categoría o subcategoría.",
    ("tb_reviews", "comment"): "Comentario escrito por el usuario.",
    ("tb_orders", "status"): "Estado de la orden: Pendiente, Pagada, Enviada, Entregada o Cancelada.",
    ("tb_payments", "status"): "Estado del pago: Pendiente, Aprobado, Rechazado o Reembolsado.",
    ("tb_transactions", "status"): "Estado de la transacción: Aprobada, Rechazada o Pendiente.",
    ("tb_shipments", "status"): "Estado del envío: Preparando, EnTransito, Entregado o Devuelto.",
    ("tb_products", "status"): "Disponibilidad del producto (b'1' activo, b'0' descontinuado).",
    ("tb_users", "status"): "Estado de la cuenta (b'1' activa, b'0' inactiva).",
    ("tb_addresses", "status"): "Vigencia de la dirección (b'1' activa, b'0' inactiva).",
    ("tbd_products_categories", "status"): "Vigencia de la asignación producto–categoría.",
    ("tbd_products_users_providers", "status"): "Vigencia de la relación producto–vendedor.",
    ("tbd_carts_products", "status"): "Vigencia de la línea dentro del carrito.",
    ("tbd_users_roles", "status"): "Vigencia de la asignación del rol.",
    ("tbd_users_wishlist_products", "status"): "Vigencia del producto en la lista de deseos.",
    ("tb_logs", "table_operation"): "Tipo de operación auditada: Create, Read, Update o Delete.",
    ("tb_logs", "operation_status"): "Resultado de la operación auditada (b'1' exitosa).",
    ("tb_roles", "ID"): "Identificador del rol (llave primaria).",
    ("tb_logs", "ID"): "Identificador del registro de auditoría.",
    ("tbd_carts_products", "added_at"): "Fecha y hora en que se agregó la línea al carrito.",
    ("tbd_orders_products", "unit_price"): "Precio unitario congelado al momento de la venta.",
    ("tb_payments", "amount"): "Monto cobrado en el pago.",
    ("tb_transactions", "amount"): "Monto procesado por la pasarela.",
    ("tb_shipments", "address_ID"): "Dirección de entrega del envío (FK opcional).",
    ("tb_inventory", "stock"): "Existencia física disponible en el almacén.",
    ("tb_products", "stock"): "Existencias totales del producto.",
    ("tbd_users_roles", "is_default"): "Indica si el rol se activa por omisión al iniciar sesión.",
}

LANES = [
    ("Identidad y acceso", "#58a6ff", [
        "tb_users", "tb_people", "tb_roles", "tbd_users_roles",
        "tb_countries", "tb_addresses",
    ]),
    ("Catálogo y productos", "#3fb950", [
        "tbc_categories", "tb_products", "tbd_products_categories",
        "tb_suppliers", "tbd_products_users_providers",
        "tb_inventory", "tb_warehouses",
    ]),
    ("Comercio y clientes", "#d29922", [
        "tb_carts", "tbd_carts_products", "tb_orders", "tbd_orders_products",
        "tb_coupons", "tb_reviews", "tbd_users_wishlist_products",
    ]),
    ("Pagos y logística", "#bc8cff", [
        "tb_payments", "tb_transactions", "tb_shipments", "tb_carriers",
    ]),
    ("Auditoría", "#f85149", ["tb_logs"]),
]

CARD_W = 340
GAP_X = 132
GAP_Y = 38
HEADER_H = 52
ROW_H = 22
MARGIN_X = 62
MARGIN_TOP = 122


# ---------------------------------------------------------------------------
# Extraccion del esquema
# ---------------------------------------------------------------------------

def fetch_all(cur, sql, args=None):
    cur.execute(sql, args or ())
    return cur.fetchall()


def load_schema(conn):
    cur = conn.cursor()

    tables = [r[0] for r in fetch_all(cur, """
        SELECT TABLE_NAME FROM information_schema.TABLES
        WHERE TABLE_SCHEMA = %s AND TABLE_TYPE = 'BASE TABLE'
        ORDER BY TABLE_NAME
    """, (DATABASE,))]

    triggers = {}
    for table, event, timing in fetch_all(cur, """
        SELECT EVENT_OBJECT_TABLE, EVENT_MANIPULATION, ACTION_TIMING
        FROM information_schema.TRIGGERS
        WHERE TRIGGER_SCHEMA = %s
        ORDER BY EVENT_OBJECT_TABLE, ACTION_TIMING, EVENT_MANIPULATION
    """, (DATABASE,)):
        triggers.setdefault(table, []).append(f"{timing} {event}")

    views = {r[0] for r in fetch_all(cur, """
        SELECT TABLE_NAME FROM information_schema.VIEWS WHERE TABLE_SCHEMA = %s
    """, (DATABASE,))}

    schema = OrderedDict()
    for table in tables:
        cur.execute(f"SELECT COUNT(*) FROM `{table}`")
        row_count = cur.fetchone()[0]

        columns = []
        for (name, ctype, nullable, default, extra, comment) in fetch_all(cur, """
            SELECT COLUMN_NAME, COLUMN_TYPE, IS_NULLABLE, COLUMN_DEFAULT, EXTRA, COLUMN_COMMENT
            FROM information_schema.COLUMNS
            WHERE TABLE_SCHEMA = %s AND TABLE_NAME = %s
            ORDER BY ORDINAL_POSITION
        """, (DATABASE, table)):
            columns.append({
                "name": name,
                "type": ctype,
                "nullable": nullable == "YES",
                "default": default,
                "extra": extra,
                "comment": comment,
            })

        indexes = OrderedDict()
        for idx_name, non_unique, col in fetch_all(cur, """
            SELECT INDEX_NAME, NON_UNIQUE, COLUMN_NAME
            FROM information_schema.STATISTICS
            WHERE TABLE_SCHEMA = %s AND TABLE_NAME = %s
            ORDER BY INDEX_NAME, SEQ_IN_INDEX
        """, (DATABASE, table)):
            entry = indexes.setdefault(idx_name, {"unique": non_unique == 0, "columns": []})
            entry["columns"].append(col)

        fks = []
        for (constraint, col, ref_table, ref_col, upd, dele) in fetch_all(cur, """
            SELECT k.CONSTRAINT_NAME, k.COLUMN_NAME, k.REFERENCED_TABLE_NAME,
                   k.REFERENCED_COLUMN_NAME, r.UPDATE_RULE, r.DELETE_RULE
            FROM information_schema.KEY_COLUMN_USAGE k
            JOIN information_schema.REFERENTIAL_CONSTRAINTS r
              ON r.CONSTRAINT_SCHEMA = k.CONSTRAINT_SCHEMA
             AND r.CONSTRAINT_NAME = k.CONSTRAINT_NAME
            WHERE k.TABLE_SCHEMA = %s AND k.TABLE_NAME = %s
              AND k.REFERENCED_TABLE_NAME IS NOT NULL
            ORDER BY k.CONSTRAINT_NAME, k.ORDINAL_POSITION
        """, (DATABASE, table)):
            fks.append({
                "constraint": constraint,
                "column": col,
                "ref_table": ref_table,
                "ref_column": ref_col,
                "on_update": upd,
                "on_delete": dele,
            })

        pk_cols = set(indexes.get("PRIMARY", {}).get("columns", []))
        unique_single = {}
        for idx in indexes.values():
            if idx["unique"] and len(idx["columns"]) == 1:
                unique_single[idx["columns"][0]] = True

        fk_cols = {fk["column"] for fk in fks}
        for col in columns:
            keys = []
            if col["name"] in pk_cols:
                keys.append("pk")
            if col["name"] in unique_single and col["name"] not in pk_cols:
                keys.append("uk")
            if col["name"] in fk_cols:
                keys.append("fk")
            col["keys"] = keys

        schema[table] = {
            "name": table,
            "description": TABLE_DESCRIPTIONS.get(table, ""),
            "row_count": row_count,
            "columns": columns,
            "indexes": indexes,
            "foreign_keys": fks,
            "triggers": triggers.get(table, []),
            "trace_view": f"vw_trazabilidad_{table}" if f"vw_trazabilidad_{table}" in views else None,
        }

    routines = fetch_all(cur, """
        SELECT ROUTINE_TYPE, ROUTINE_NAME
        FROM information_schema.ROUTINES
        WHERE ROUTINE_SCHEMA = %s
        ORDER BY ROUTINE_TYPE, ROUTINE_NAME
    """, (DATABASE,))
    events = fetch_all(cur, """
        SELECT EVENT_NAME, STATUS, INTERVAL_VALUE, INTERVAL_FIELD
        FROM information_schema.EVENTS
        WHERE EVENT_SCHEMA = %s ORDER BY EVENT_NAME
    """, (DATABASE,))
    roles = [r[0] for r in fetch_all(cur, "SELECT name FROM tb_roles ORDER BY ID")]

    stats = {
        "tables": len(tables),
        "triggers": sum(len(v) for v in triggers.values()),
        "views": len(views),
        "procedures": sum(1 for t, _ in routines if t == "PROCEDURE"),
        "functions": sum(1 for t, _ in routines if t == "FUNCTION"),
        "events": len(events),
        "foreign_keys": sum(len(t["foreign_keys"]) for t in schema.values()),
        "users": fetch_all(cur, "SELECT COUNT(*) FROM tb_users")[0][0],
        "simulated_users": fetch_all(cur, "SELECT COUNT(*) FROM tb_users WHERE nick LIKE 'sim%%'")[0][0],
        "products": fetch_all(cur, "SELECT COUNT(*) FROM tb_products")[0][0],
        "discontinued": fetch_all(cur, "SELECT COUNT(*) FROM tb_products WHERE status = b'0'")[0][0],
        "logs": fetch_all(cur, "SELECT COUNT(*) FROM tb_logs")[0][0],
        "categories": fetch_all(cur, "SELECT COUNT(*) FROM tbc_categories")[0][0],
    }

    cur.close()
    return schema, routines, events, roles, stats


def describe_column(table, col):
    key = (table, col["name"])
    if key in TABLE_COLUMN_OVERRIDES:
        return TABLE_COLUMN_OVERRIDES[key]
    if col["name"] in COLUMN_DESCRIPTIONS:
        return COLUMN_DESCRIPTIONS[col["name"]]
    return "Atributo del registro."


def reference_for(table, schema, col_name):
    for fk in schema[table]["foreign_keys"]:
        if fk["column"] == col_name:
            return f"{fk['ref_table']}.{fk['ref_column']}"
    return None


# ---------------------------------------------------------------------------
# Modelo Archify
# ---------------------------------------------------------------------------

def build_model(schema, stats):
    entities = []
    positions = {}
    for col_idx, (lane, color, table_names) in enumerate(LANES):
        y = MARGIN_TOP
        x = MARGIN_X + col_idx * (CARD_W + GAP_X)
        for row_idx, table in enumerate(table_names):
            data = schema[table]
            n = len(data["columns"])
            h = HEADER_H + n * ROW_H + 14
            positions[table] = {
                "x": x, "y": y, "w": CARD_W, "h": h,
                "row": row_idx, "col": col_idx, "color": color, "lane": lane,
            }
            attributes = []
            for col in data["columns"]:
                attr = {"name": col["name"], "type": col["type"]}
                if col["keys"]:
                    attr["key"] = col["keys"]
                ref = reference_for(table, schema, col["name"])
                if ref:
                    attr["references"] = ref
                attributes.append(attr)
            entities.append({
                "id": table,
                "label": table,
                "sublabel": f"{data['row_count']:,} registros \u00b7 {n} columnas",
                "tag": lane,
                "row": row_idx,
                "col": col_idx,
                "attributes": attributes,
            })
            y += h + GAP_Y

    relationships = []
    for table, data in schema.items():
        for fk in data["foreign_keys"]:
            child_col = next(c for c in data["columns"] if c["name"] == fk["column"])
            unique_single = any(
                idx["unique"] and idx["columns"] == [fk["column"]]
                for idx in data["indexes"].values()
            )
            relationships.append({
                "id": f"rel_{table}_{fk['column']}_{fk['ref_table']}",
                "from": table,
                "to": fk["ref_table"],
                "fromCardinality": "one" if unique_single else "many",
                "toCardinality": "one",
                "fromOptional": child_col["nullable"],
                "toOptional": False,
                "column": fk["column"],
                "refColumn": fk["ref_column"],
                "on_delete": fk["on_delete"],
            })

    model = {
        "schema_version": 1,
        "diagram_type": "erd",
        "meta": {
            "title": DISPLAY_NAME + " \u2014 Modelo Entidad-Relaci\u00f3n Extendido",
            "locale": "es",
            "output": "archify_nativo.html",
            "quality_profile": "standard",
            "student": "Rene David Cabrera Gonzalez",
            "student_id": "240107",
            "engine": "MySQL " + SERVER_VERSION,
            "generated_at": datetime.now().isoformat(timespec="seconds"),
        },
        "layout": {
            "mode": "grid",
            "gapX": GAP_X,
            "gapY": GAP_Y,
            "entityW": CARD_W,
            "rowH": ROW_H,
        },
        "stats": stats,
        "entities": entities,
        "relationships": relationships,
        "cards": [
            {
                "dot": "cyan",
                "title": "Autorreferencia declarada",
                "items": [
                    "tbc_categories.sup_id_category -> tbc_categories.ID "
                    "(fk_superior_category). Categorías padre opcionales con 0..N subcategorías."
                ],
            },
            {
                "dot": "gold",
                "title": "Auditoría centralizada",
                "items": [
                    f"{stats['triggers']} triggers AFTER INSERT/UPDATE/DELETE escriben en tb_logs "
                    f"({stats['logs']:,} registros). tb_logs no se audita a sí misma."
                ],
            },
            {
                "dot": "green",
                "title": "Cobertura documentada",
                "items": [
                    f"{stats['tables']} tablas, {stats['foreign_keys']} llaves foráneas, "
                    f"{stats['views']} vistas y {stats['triggers']} triggers verificados contra MySQL."
                ],
            },
        ],
        "positions": positions,
    }
    return model


# ---------------------------------------------------------------------------
# Diccionario Markdown
# ---------------------------------------------------------------------------

def md_escape(value):
    return str(value).replace("|", "\\|")


def render_markdown(schema, routines, events, roles, stats):
    now = datetime.now().strftime("%d/%m/%Y %H:%M")
    out = []
    add = out.append

    add(f"# Diccionario de Datos — `{DISPLAY_NAME}`")
    add("")
    add("**Práctica 03 · Manipulación de Datos, Relaciones, Procedimientos, Funciones y Eventos en Conexiones Remotas**")
    add("")
    add("| Dato | Valor |")
    add("|---|---|")
    add("| Alumno | Rene David Cabrera Gonzalez |")
    add("| Matrícula | 240107 |")
    add(f"| Motor | MySQL {SERVER_VERSION} |")
    add(f"| Instancia | `{HOST}:{PORT}` |")
    add(f"| Base de datos | `{DISPLAY_NAME}` |")
    add("| Generado | " + now + " |")
    add("")
    add("Documento generado automáticamente desde `information_schema` con "
        "`tools/generar_documentacion.py`. Refleja la estructura **real** de la base implementada.")
    add("")
    add("## 1. Resumen estructural")
    add("")
    add("| Métrica | Valor |")
    add("|---|---:|")
    for label, value in [
        ("Tablas operativas + bitácora", stats["tables"]),
        ("Triggers de auditoría", stats["triggers"]),
        ("Vistas (24 trazabilidad + 1 productos por categoría)", stats["views"]),
        ("Procedimientos almacenados", stats["procedures"]),
        ("Funciones auxiliares", stats["functions"]),
        ("Eventos programados", stats["events"]),
        ("Llaves foráneas", stats["foreign_keys"]),
        ("Roles del sistema", len(roles)),
        ("Usuarios totales", stats["users"]),
        ("Usuarios simulados (3 tests)", stats["simulated_users"]),
        ("Productos", stats["products"]),
        ("Productos descontinuados (status = b'0')", stats["discontinued"]),
        ("Registros de auditoría", stats["logs"]),
        ("Categorías y subcategorías", stats["categories"]),
    ]:
        add(f"| {label} | {value:,} |")
    add("")
    add("## 2. Inventario de tablas")
    add("")
    add("| # | Tabla | Descripción | Registros | Columnas | PK | FK | Triggers | Vista de trazabilidad |")
    add("|---:|---|---|---:|---:|---|---:|---:|---|")
    for i, (table, data) in enumerate(schema.items(), 1):
        pk = ", ".join(data["indexes"].get("PRIMARY", {}).get("columns", [])) or "—"
        view = f"`{data['trace_view']}`" if data["trace_view"] else "—"
        add(f"| {i} | `{table}` | {md_escape(data['description'])} | {data['row_count']:,} | "
            f"{len(data['columns'])} | `{pk}` | {len(data['foreign_keys'])} | "
            f"{len(data['triggers'])} | {view} |")
    add("")
    add("## 3. Diccionario por tabla")
    add("")

    for table, data in schema.items():
        add(f"### 3.{list(schema).index(table) + 1} `{table}`")
        add("")
        add(f"**Descripción:** {data['description']}")
        add("")
        add(f"**Registros:** {data['row_count']:,} · **Columnas:** {len(data['columns'])} · "
            f"**Triggers:** {len(data['triggers'])} · "
            f"**Vista:** `{data['trace_view'] or '—'}`")
        add("")
        add("| Columna | Tipo | Nulo | Llave | Default | Descripción |")
        add("|---|---|:---:|---|---|---|")
        for col in data["columns"]:
            keys = ", ".join(k.upper() for k in col["keys"]) or "—"
            nullable = "Sí" if col["nullable"] else "No"
            default = "" if col["default"] is None else str(col["default"])
            extra = " (auto_increment)" if "auto_increment" in col["extra"] else ""
            add(f"| `{md_escape(col['name'])}` | `{md_escape(col['type'])}` | {nullable} | "
                f"{keys} | `{md_escape(default)}`{extra} | {md_escape(describe_column(table, col))} |")
        add("")
        if data["foreign_keys"]:
            add("**Llaves foráneas**")
            add("")
            add("| Restricción | Columna | Referencia | ON UPDATE | ON DELETE |")
            add("|---|---|---|---|---|")
            for fk in data["foreign_keys"]:
                add(f"| `{fk['constraint']}` | `{fk['column']}` | "
                    f"`{fk['ref_table']}.{fk['ref_column']}` | {fk['on_update']} | {fk['on_delete']} |")
            add("")
        add("**Índices**")
        add("")
        add("| Índice | Único | Columnas |")
        add("|---|:---:|---|")
        for idx_name, idx in data["indexes"].items():
            add(f"| `{idx_name}` | {'Sí' if idx['unique'] else 'No'} | "
                f"{', '.join('`' + c + '`' for c in idx['columns'])} |")
        add("")
        if data["triggers"]:
            add("**Triggers:** " + ", ".join(f"`{t}`" for t in data["triggers"]))
            add("")

    add("## 4. Matriz de relaciones (llaves foráneas)")
    add("")
    add("| # | Tabla hija | Columna | Cardinalidad | Tabla padre | Columna padre | ON DELETE |")
    add("|---:|---|---|---|---|---|---|")
    n = 0
    for table, data in schema.items():
        for fk in data["foreign_keys"]:
            n += 1
            unique_single = any(
                idx["unique"] and idx["columns"] == [fk["column"]]
                for idx in data["indexes"].values()
            )
            card = "1 : 1" if unique_single else "N : 1"
            add(f"| {n} | `{table}` | `{fk['column']}` | {card} | `{fk['ref_table']}` | "
                f"`{fk['ref_column']}` | {fk['on_delete']} |")
    add("")
    add("## 5. Rutinas, eventos y roles")
    add("")
    add("### 5.1 Procedimientos almacenados")
    add("")
    for rtype, name in routines:
        if rtype == "PROCEDURE":
            add(f"- `{name}`")
    add("")
    add("### 5.2 Funciones auxiliares")
    add("")
    for rtype, name in routines:
        if rtype == "FUNCTION":
            add(f"- `{name}`")
    add("")
    add("### 5.3 Eventos programados")
    add("")
    add("| Evento | Estado | Intervalo |")
    add("|---|---|---|")
    for name, status, value, field in events:
        add(f"| `{name}` | {status} | Cada {value} {field} |")
    add("")
    add("### 5.4 Roles del sistema")
    add("")
    add("| # | Rol |")
    add("|---:|---|")
    for i, role in enumerate(roles, 1):
        add(f"| {i} | `{role}` |")
    add("")
    add("## 6. Vistas de trazabilidad")
    add("")
    add("| # | Vista | Tabla auditada |")
    add("|---:|---|---|")
    trace_views = [(t, d["trace_view"]) for t, d in schema.items() if d["trace_view"]]
    for i, (table, view) in enumerate(trace_views, 1):
        add(f"| {i} | `{view}` | `{table}` |")
    add("| 25 | `vw_productos_por_categoria` | Productos, categorías y subcategorías |")
    add("")
    add("---")
    add("")
    add(f"Generado el {now} desde `{DISPLAY_NAME}` · MySQL {SERVER_VERSION} · "
        "`tools/generar_documentacion.py`.")
    add("")
    return "\n".join(out)


# ---------------------------------------------------------------------------
# Visor HTML autocontenido
# ---------------------------------------------------------------------------

CSS = """
:root{
  --bg:#0b0f17; --panel:#111827; --card:#151d2b; --card-head:#1b2639;
  --border:#26324a; --text:#e6edf3; --muted:#8b98ab; --dim:#5d6b80;
  --accent:#58a6ff; --green:#3fb950; --gold:#d29922; --purple:#bc8cff; --red:#f85149;
}
*{box-sizing:border-box}
html,body{margin:0;padding:0;background:var(--bg);color:var(--text);
  font-family:'Segoe UI',system-ui,-apple-system,sans-serif}
body{min-height:100vh}
header.top{position:sticky;top:0;z-index:30;display:flex;align-items:center;gap:18px;
  padding:14px 26px;background:rgba(11,15,23,.92);backdrop-filter:blur(10px);
  border-bottom:1px solid var(--border)}
.brand{display:flex;align-items:center;gap:12px;min-width:0}
.logo{width:36px;height:36px;border-radius:9px;display:grid;place-items:center;
  background:linear-gradient(135deg,#1f6feb,#8957e5);font-weight:800;font-size:15px;color:#fff}
.brand h1{font-size:16px;margin:0;font-weight:650;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.brand p{margin:2px 0 0;font-size:11.5px;color:var(--muted)}
.top .spacer{flex:1}
.search{display:flex;align-items:center;gap:8px;background:var(--panel);
  border:1px solid var(--border);border-radius:9px;padding:8px 12px}
.search input{background:transparent;border:0;outline:0;color:var(--text);font-size:13px;width:190px}
.search svg{opacity:.55}
.toolbar{display:flex;gap:6px}
.toolbar button{background:var(--panel);border:1px solid var(--border);color:var(--text);
  border-radius:8px;width:34px;height:34px;cursor:pointer;font-size:15px;line-height:1}
.toolbar button:hover{border-color:var(--accent);color:var(--accent)}

.stats{display:grid;grid-template-columns:repeat(8,1fr);gap:10px;padding:16px 26px 4px}
.stat{background:var(--panel);border:1px solid var(--border);border-radius:11px;padding:10px 13px}
.stat b{display:block;font-size:19px;font-weight:700;letter-spacing:.2px}
.stat span{font-size:10.5px;text-transform:uppercase;letter-spacing:.6px;color:var(--muted)}

.workspace{position:relative;margin:14px 26px 0;border:1px solid var(--border);
  border-radius:14px;background:radial-gradient(1200px 600px at 20% 0%,#0f1724 0%,#0b0f17 60%);
  overflow:hidden}
#erd{display:block;width:100%;height:74vh;min-height:560px;cursor:grab;touch-action:none}
#erd.panning{cursor:grabbing}
.hint{position:absolute;left:14px;bottom:12px;font-size:11px;color:var(--dim);
  background:rgba(11,15,23,.7);border:1px solid var(--border);border-radius:7px;padding:5px 9px}
.legend{position:absolute;right:14px;bottom:12px;display:flex;gap:14px;flex-wrap:wrap;
  font-size:11px;color:var(--muted);background:rgba(11,15,23,.75);border:1px solid var(--border);
  border-radius:8px;padding:6px 11px}
.legend i{display:inline-block;width:9px;height:9px;border-radius:2px;margin-right:5px}
.legend .pk{background:#d29922}.legend .fk{background:#58a6ff}.legend .uk{background:#bc8cff}

svg .lane-band{fill:#0e1521;stroke:#1b2639;stroke-width:1}
svg .lane-title{font-size:11px;font-weight:700;letter-spacing:.9px;text-transform:uppercase}
svg .lane-count{font-size:10px;fill:var(--dim)}

svg .entity{cursor:pointer}
svg .entity .box{fill:var(--card);stroke:var(--border);stroke-width:1.2;transition:stroke .15s,filter .15s}
svg .entity .head{fill:var(--card-head)}
svg .entity .accent{stroke-width:3;fill:none}
svg .entity .tname{font-size:12.5px;font-weight:700;fill:var(--text)}
svg .entity .sub{font-size:9.5px;fill:var(--muted)}
svg .entity .attr{font-size:10.4px;fill:#c9d5e4}
svg .entity .atype{font-size:9.2px;fill:#6d7d94}
svg .entity .row-sep{stroke:#1d2739;stroke-width:1}
svg .entity .badge{font-size:8px;font-weight:800;fill:#0b0f17}
svg .entity .b-pk{fill:#d29922}
svg .entity .b-fk{fill:#58a6ff}
svg .entity .b-uk{fill:#bc8cff}
svg .entity.hit .box{stroke:#e6edf3;filter:drop-shadow(0 0 6px rgba(230,237,243,.45))}
svg .entity.dim{opacity:.16}
svg .entity.rel .box{stroke:#58a6ff;filter:drop-shadow(0 0 8px rgba(88,166,255,.4))}
svg .entity .colhit{fill:rgba(88,166,255,.12)}

svg .edge{fill:none;stroke:#3f5474;stroke-width:1.25;opacity:.62;transition:opacity .15s,stroke .15s}
svg .edge.dim{opacity:.05}
svg .edge.hl{stroke:#58a6ff;stroke-width:2;opacity:.95}
svg .edge-label{font-size:8.5px;fill:#6d7d94;font-weight:700}

.dictionary{max-width:1500px;margin:26px auto 70px;padding:0 26px}
.dictionary h2{font-size:20px;margin:34px 0 6px}
.dictionary .lead{color:var(--muted);font-size:13px;margin:0 0 18px;line-height:1.6}
.dtable{width:100%;border-collapse:collapse;font-size:12.5px;margin:8px 0 22px}
.dtable th,.dtable td{border:1px solid var(--border);padding:7px 10px;text-align:left;vertical-align:top}
.dtable th{background:#162032;color:#b9c7da;font-size:11px;text-transform:uppercase;letter-spacing:.5px}
.dtable tr:nth-child(even) td{background:#0f1623}
.dtable code{color:#9ecbff;background:#101a29;padding:1px 4px;border-radius:4px;font-size:11.5px}
details.tbl{background:var(--panel);border:1px solid var(--border);border-radius:10px;
  margin:9px 0;padding:0;overflow:hidden}
details.tbl summary{cursor:pointer;padding:11px 15px;font-weight:650;font-size:13.5px;
  display:flex;align-items:center;gap:10px;list-style:none}
details.tbl summary::-webkit-details-marker{display:none}
details.tbl summary .tag{font-size:10px;padding:2px 7px;border-radius:99px;background:#1b2639;
  color:var(--muted);font-weight:600}
details.tbl summary .rows{margin-left:auto;color:var(--muted);font-weight:400;font-size:11.5px}
details.tbl .body{padding:2px 15px 14px;border-top:1px solid var(--border)}
.k-pk{color:#d29922;font-weight:700}.k-fk{color:#58a6ff;font-weight:700}.k-uk{color:#bc8cff;font-weight:700}
footer{color:var(--dim);font-size:11.5px;text-align:center;padding:0 26px 34px}
html.present body{overflow:hidden}
html.present header.top,html.present .stats,html.present .hint,html.present .legend,
html.present .dictionary,html.present footer{display:none}
html.present .workspace{margin:0;border:0;border-radius:0}
html.present #erd{height:100vh;min-height:0}
"""

JS = """
(function(){
  const svg = document.getElementById('erd');
  const W = Number(svg.dataset.w), H = Number(svg.dataset.h);
  let vb = {x:0,y:0,w:W,h:H};
  const base = {...vb};
  function apply(){ svg.setAttribute('viewBox', `${vb.x} ${vb.y} ${vb.w} ${vb.h}`); }
  function fit(){ vb = {...base}; apply(); }
  function zoom(factor, px, py){
    const cx = px !== undefined ? px : vb.x + vb.w/2;
    const cy = py !== undefined ? py : vb.y + vb.h/2;
    const nw = Math.max(420, Math.min(W*3, vb.w*factor));
    const nh = Math.max(320, Math.min(H*3, vb.h*factor));
    vb.x = cx - (cx - vb.x) * (nw/vb.w);
    vb.y = cy - (cy - vb.y) * (nh/vb.h);
    vb.w = nw; vb.h = nh; apply();
  }
  document.getElementById('zin').onclick = () => zoom(0.82);
  document.getElementById('zout').onclick = () => zoom(1.22);
  document.getElementById('zfit').onclick = fit;
  svg.addEventListener('wheel', e => {
    e.preventDefault();
    const r = svg.getBoundingClientRect();
    const px = vb.x + (e.clientX-r.left)/r.width*vb.w;
    const py = vb.y + (e.clientY-r.top)/r.height*vb.h;
    zoom(e.deltaY < 0 ? 0.9 : 1.1, px, py);
  }, {passive:false});
  let drag = null;
  svg.addEventListener('pointerdown', e => {
    drag = {x:e.clientX, y:e.clientY, vx:vb.x, vy:vb.y};
    svg.classList.add('panning'); svg.setPointerCapture(e.pointerId);
  });
  svg.addEventListener('pointermove', e => {
    if(!drag) return;
    const r = svg.getBoundingClientRect();
    vb.x = drag.vx - (e.clientX-drag.x)/r.width*vb.w;
    vb.y = drag.vy - (e.clientY-drag.y)/r.height*vb.h;
    apply();
  });
  function endDrag(){ drag=null; svg.classList.remove('panning'); }
  svg.addEventListener('pointerup', endDrag);
  svg.addEventListener('pointercancel', endDrag);

  const entities = [...svg.querySelectorAll('.entity')];
  const edges = [...svg.querySelectorAll('.edge')];
  function clearRel(){
    entities.forEach(el => el.classList.remove('rel','dim'));
    edges.forEach(el => el.classList.remove('hl','dim'));
  }
  entities.forEach(el => {
    el.addEventListener('mouseenter', () => {
      const id = el.dataset.id;
      clearRel();
      const connected = new Set([id]);
      edges.forEach(edge => {
        if(edge.dataset.from === id || edge.dataset.to === id){
          edge.classList.add('hl');
          connected.add(edge.dataset.from); connected.add(edge.dataset.to);
        } else { edge.classList.add('dim'); }
      });
      entities.forEach(other => {
        if(!connected.has(other.dataset.id)) other.classList.add('dim');
      });
    });
    el.addEventListener('mouseleave', clearRel);
  });

  const input = document.getElementById('q');
  const names = entities.map(e => e.dataset.id);
  input.addEventListener('input', () => {
    const q = input.value.trim().toLowerCase();
    entities.forEach(el => {
      el.classList.toggle('dim', !!q && !el.dataset.id.toLowerCase().includes(q));
      el.classList.toggle('hit', !!q && el.dataset.id.toLowerCase().includes(q));
    });
    edges.forEach(edge => {
      const on = !q || edge.dataset.from.includes(q) || edge.dataset.to.includes(q);
      edge.classList.toggle('dim', !on);
    });
  });
  document.addEventListener('keydown', e => {
    if(e.key === 'Escape'){ input.value=''; input.dispatchEvent(new Event('input')); fit(); }
  });
  fit();
})();
"""


def esc(value):
    return html.escape(str(value), quote=True)


def svg_entity(table, data, pos):
    x, y, w, h = pos["x"], pos["y"], pos["w"], pos["h"]
    color = pos["color"]
    parts = []
    parts.append(f'<g class="entity" data-id="{esc(table)}" transform="translate({x},{y})">')
    parts.append(f'<rect class="box" x="0" y="0" width="{w}" height="{h}" rx="9"/>')
    parts.append(f'<path class="accent" d="M 0 9 Q 0 0 9 0 L {w-9} 0 Q {w} 0 {w} 9" stroke="{color}"/>')
    parts.append(f'<rect class="head" x="0" y="0" width="{w}" height="{HEADER_H}" rx="9"/>')
    parts.append(f'<rect class="head" x="0" y="{HEADER_H-10}" width="{w}" height="10"/>')
    parts.append(f'<text class="tname" x="14" y="21">{esc(table)}</text>')
    parts.append(f'<text class="sub" x="14" y="38">{data["row_count"]:,} registros · {len(data["columns"])} columnas</text>')
    # color dot
    parts.append(f'<circle cx="{w-17}" cy="26" r="4" fill="{color}" opacity=".9"/>')
    yrow = HEADER_H + 4
    for col in data["columns"]:
        parts.append(f'<line class="row-sep" x1="10" y1="{yrow}" x2="{w-10}" y2="{yrow}"/>')
        ty = yrow + 15
        badge_x = 14
        for key in col["keys"]:
            cls = {"pk": "b-pk", "fk": "b-fk", "uk": "b-uk"}[key]
            parts.append(f'<rect class="badge {cls}" x="{badge_x}" y="{ty-8}" width="18" height="10" rx="2"/>')
            parts.append(f'<text x="{badge_x+9}" y="{ty}" text-anchor="middle" '
                         f'font-size="6.6" font-weight="800" fill="#0b0f17">{key.upper()}</text>')
            badge_x += 22
        name_color = "#e6edf3" if col["keys"] else "#c9d5e4"
        weight = "700" if "pk" in col["keys"] else "400"
        parts.append(f'<text class="attr" x="{badge_x}" y="{ty}" font-weight="{weight}" '
                     f'fill="{name_color}">{esc(col["name"])}</text>')
        parts.append(f'<text class="atype" x="{w-12}" y="{ty}" text-anchor="end">{esc(col["type"])}</text>')
        yrow += ROW_H
    parts.append("</g>")
    return "\n".join(parts)


def svg_edges(model):
    pos = model["positions"]
    parts = []
    for i, rel in enumerate(model["relationships"]):
        a = pos[rel["from"]]
        b = pos[rel["to"]]
        acx, acy = a["x"] + a["w"] / 2, a["y"] + a["h"] / 2
        bcx, bcy = b["x"] + b["w"] / 2, b["y"] + b["h"] / 2
        if rel["from"] == rel["to"]:
            x1 = a["x"] + a["w"]
            y1 = a["y"] + 34
            x2 = x1
            y2 = a["y"] + 64
            d = f"M {x1} {y1} C {x1+56} {y1}, {x1+56} {y2}, {x2} {y2}"
        elif a["col"] == b["col"]:
            x1 = a["x"] + a["w"]
            y1 = acy
            x2 = x1
            y2 = bcy
            cx = x1 + 58
            d = f"M {x1} {y1} C {cx} {y1}, {cx} {y2}, {x2} {y2}"
        elif b["x"] > a["x"]:
            x1, y1 = a["x"] + a["w"], acy
            x2, y2 = b["x"], bcy
            dx = max(46, (x2 - x1) * 0.46)
            d = f"M {x1} {y1} C {x1+dx} {y1}, {x2-dx} {y2}, {x2} {y2}"
        else:
            x1, y1 = a["x"], acy
            x2, y2 = b["x"] + b["w"], bcy
            dx = max(46, (x1 - x2) * 0.46)
            d = f"M {x1} {y1} C {x1-dx} {y1}, {x2+dx} {y2}, {x2} {y2}"
        card = "1" if rel["fromCardinality"] == "one" else "N"
        parts.append(
            f'<path class="edge" data-from="{esc(rel["from"])}" data-to="{esc(rel["to"])}" '
            f'data-col="{esc(rel["column"])}" d="{d}"/>'
        )
        parts.append(f'<circle cx="{x1}" cy="{y1}" r="2.6" fill="#58a6ff" opacity=".8"/>')
        parts.append(f'<circle cx="{x2}" cy="{y2}" r="2.6" fill="#3fb950" opacity=".8"/>')
        parts.append(f'<text class="edge-label" x="{x1+8}" y="{y1-5}">{card}</text>')
    return "\n".join(parts)


def render_html(schema, model, stats, roles):
    width = MARGIN_X * 2 + len(LANES) * CARD_W + (len(LANES) - 1) * GAP_X
    max_bottom = max(p["y"] + p["h"] for p in model["positions"].values())
    height = max_bottom + 130

    lane_svg = []
    for col_idx, (lane, color, tables) in enumerate(LANES):
        x = MARGIN_X + col_idx * (CARD_W + GAP_X) - 16
        y = MARGIN_TOP - 48
        h = max_bottom - MARGIN_TOP + 78
        lane_svg.append(
            f'<rect class="lane-band" x="{x}" y="{y}" width="{CARD_W+32}" height="{h}" rx="14"/>'
        )
        lane_svg.append(
            f'<text class="lane-title" x="{x+16}" y="{y+22}" fill="{color}">{esc(lane)}</text>'
        )
        lane_svg.append(
            f'<text class="lane-count" x="{x+16}" y="{y+37}">{len(tables)} tablas</text>'
        )
        lane_svg.append(
            f'<line x1="{x+16}" y1="{y+43}" x2="{x+CARD_W+16}" y2="{y+43}" stroke="{color}" opacity=".25"/>'
        )

    entities_svg = "\n".join(
        svg_entity(table, schema[table], model["positions"][table]) for table in schema
    )

    # Fichas resumen
    stats_html = "".join(
        f'<div class="stat"><b>{value:,}</b><span>{label}</span></div>'
        for label, value in [
            ("Tablas", stats["tables"]),
            ("Llaves foráneas", stats["foreign_keys"]),
            ("Triggers", stats["triggers"]),
            ("Vistas", stats["views"]),
            ("Rutinas", stats["procedures"] + stats["functions"]),
            ("Usuarios", stats["users"]),
            ("Productos", stats["products"]),
            ("Auditoría", stats["logs"]),
        ]
    )

    # Diccionario HTML
    dict_parts = []
    dict_parts.append('<section class="dictionary">')
    dict_parts.append("<h2>Diccionario de datos</h2>")
    dict_parts.append(
        '<p class="lead">Cada ficha se genera desde <code>information_schema</code>: tipos reales, '
        "nulabilidad, valores por omisión, llaves primarias, únicas y foráneas, restricciones "
        "referenciales e inventario de triggers y vistas de trazabilidad.</p>"
    )
    dict_parts.append("<details class=\"tbl\" open><summary>Matriz de llaves foráneas"
                      f"<span class=\"rows\">{stats['foreign_keys']} relaciones</span></summary>"
                      "<div class=\"body\"><table class=\"dtable\"><thead><tr>"
                      "<th>#</th><th>Tabla hija</th><th>Columna</th><th>Card.</th>"
                      "<th>Tabla padre</th><th>Columna padre</th><th>ON DELETE</th>"
                      "</tr></thead><tbody>")
    n = 0
    for table, data in schema.items():
        for fk in data["foreign_keys"]:
            n += 1
            unique_single = any(
                idx["unique"] and idx["columns"] == [fk["column"]]
                for idx in data["indexes"].values()
            )
            card = "1 : 1" if unique_single else "N : 1"
            dict_parts.append(
                f"<tr><td>{n}</td><td><code>{esc(table)}</code></td><td><code>{esc(fk['column'])}</code></td>"
                f"<td>{card}</td><td><code>{esc(fk['ref_table'])}</code></td>"
                f"<td><code>{esc(fk['ref_column'])}</code></td><td>{esc(fk['on_delete'])}</td></tr>"
            )
    dict_parts.append("</tbody></table></div></details>")

    for table, data in schema.items():
        pk = ", ".join(data["indexes"].get("PRIMARY", {}).get("columns", [])) or "—"
        dict_parts.append(
            f'<details class="tbl"><summary><code>{esc(table)}</code>'
            f'<span class="tag">{len(data["foreign_keys"])} FK</span>'
            f'<span class="tag">PK {esc(pk)}</span>'
            f'<span class="rows">{data["row_count"]:,} registros · {len(data["columns"])} columnas</span>'
            "</summary><div class=\"body\">"
            f'<p class="lead">{esc(data["description"])}</p>'
            "<table class=\"dtable\"><thead><tr><th>Columna</th><th>Tipo</th><th>Nulo</th>"
            "<th>Llave</th><th>Default</th><th>Descripción</th></tr></thead><tbody>"
        )
        for col in data["columns"]:
            keys = " ".join(
                f'<span class="k-{k}">{k.upper()}</span>' for k in col["keys"]
            ) or "—"
            default = "" if col["default"] is None else esc(col["default"])
            nullable = "Sí" if col["nullable"] else "No"
            dict_parts.append(
                f"<tr><td><code>{esc(col['name'])}</code></td><td><code>{esc(col['type'])}</code></td>"
                f"<td>{nullable}</td><td>{keys}</td><td><code>{default}</code></td>"
                f"<td>{esc(describe_column(table, col))}</td></tr>"
            )
        dict_parts.append("</tbody></table>")
        if data["foreign_keys"]:
            dict_parts.append("<p class=\"lead\"><b>Llaves foráneas:</b> " + "; ".join(
                f"<code>{esc(fk['column'])}</code> → <code>{esc(fk['ref_table'])}.{esc(fk['ref_column'])}</code>"
                for fk in data["foreign_keys"]
            ) + "</p>")
        dict_parts.append(
            f'<p class="lead"><b>Vista de trazabilidad:</b> <code>{esc(data["trace_view"] or "—")}</code>'
            f' · <b>Triggers:</b> {esc(", ".join(data["triggers"]) or "—")}</p>'
        )
        dict_parts.append("</div></details>")
    dict_parts.append("</section>")

    generated = datetime.now().strftime("%d/%m/%Y %H:%M")
    return f"""<!DOCTYPE html>
<html lang="es" data-theme="dark" data-preset="classic">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<meta name="generator" content="archify 3.1.0 · {DISPLAY_NAME}">
<meta name="archify-reader-contract" content="declared-wide-v1">
<title>{DISPLAY_NAME} — Modelo Entidad-Relación Extendido · Archify</title>
<script>
try{{
  if(new URLSearchParams(location.search).get('present')==='1'){{
    document.documentElement.classList.add('present');
  }}
}}catch(_){{}}
</script>
<style>{CSS}</style>
</head>
<body>
<header class="top">
  <div class="brand">
    <div class="logo">A</div>
    <div>
      <h1>{DISPLAY_NAME} — Modelo Entidad-Relación Extendido</h1>
      <p>Archify · Práctica 03 · Rene David Cabrera Gonzalez · 240107</p>
    </div>
  </div>
  <div class="spacer"></div>
  <label class="search">
    <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
      <circle cx="11" cy="11" r="7"></circle><path d="M20 20l-3.5-3.5"></path>
    </svg>
    <input id="q" type="search" placeholder="Buscar tabla…" autocomplete="off">
  </label>
  <div class="toolbar">
    <button id="zin" title="Acercar">+</button>
    <button id="zout" title="Alejar">−</button>
    <button id="zfit" title="Ajustar a pantalla">⤢</button>
  </div>
</header>

<div class="stats">{stats_html}</div>

<div class="workspace">
  <svg id="erd" data-w="{width}" data-h="{height}" viewBox="0 0 {width} {height}"
       xmlns="http://www.w3.org/2000/svg" role="img"
       aria-label="Modelo entidad-relación de {DISPLAY_NAME}">
    <defs>
      <pattern id="dots" width="26" height="26" patternUnits="userSpaceOnUse">
        <circle cx="1" cy="1" r="1" fill="#1b2639"></circle>
      </pattern>
    </defs>
    <rect x="0" y="0" width="{width}" height="{height}" fill="url(#dots)"></rect>
    {''.join(lane_svg)}
    {svg_edges(model)}
    {entities_svg}
  </svg>
  <div class="hint">Arrastra para mover · rueda para acercar · Esc para restablecer</div>
  <div class="legend">
    <span><i class="pk"></i>PK llave primaria</span>
    <span><i class="fk"></i>FK llave foránea</span>
    <span><i class="uk"></i>UK llave única</span>
  </div>
</div>

<div class="dictionary">
  <h2>Resumen de objetos</h2>
  <p class="lead">Base <code>{DISPLAY_NAME}</code> en MySQL {SERVER_VERSION}, instancia <code>{HOST}:{PORT}</code>.
  {stats['tables']} tablas, {stats['triggers']} triggers, {stats['views']} vistas,
  {stats['procedures']} procedimientos, {stats['functions']} funciones y {stats['events']} eventos.
  Roles del sistema: {', '.join(f'<code>{esc(r)}</code>' for r in roles)}.</p>
</div>

{''.join(dict_parts)}

<footer>Generado el {generated} desde <code>information_schema</code> · esquema Archify v1 ·
archify_modelo.json · {DISPLAY_NAME} · 240107</footer>
<script>{JS}</script>
</body>
</html>
"""


# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------

def main():
    global HOST, PORT, USER, PASSWORD, DATABASE, DISPLAY_NAME, SERVER_VERSION
    parser = argparse.ArgumentParser(description="Genera el diccionario Markdown de la Practica 03.")
    parser.add_argument("--host", default=HOST)
    parser.add_argument("--port", type=int, default=PORT)
    parser.add_argument("--user", default=USER)
    parser.add_argument("--password", default=PASSWORD)
    parser.add_argument("--database", default=DATABASE)
    parser.add_argument("--display-name", default=None,
                        help="Nombre visible de la base (por omision, el mismo --database).")
    parser.add_argument("--archify-base", action="store_true",
                        help="Tambien escribe los archivos Archify base "
                             "(puede sobrescribir el visor interactivo).")
    args = parser.parse_args()
    HOST, PORT, USER, PASSWORD, DATABASE = (
        args.host, args.port, args.user, args.password, args.database)
    DISPLAY_NAME = args.display_name or DATABASE

    os.makedirs(ARCHIFY, exist_ok=True)

    conn = pymysql.connect(
        host=HOST, port=PORT, user=USER, password=PASSWORD,
        database=DATABASE, charset="utf8mb4", cursorclass=pymysql.cursors.Cursor,
    )
    try:
        cur = conn.cursor()
        cur.execute("SELECT VERSION()")
        SERVER_VERSION = cur.fetchone()[0]
        schema, routines, events, roles, stats = load_schema(conn)
    finally:
        conn.close()

    model = build_model(schema, stats)

    dictionary = {
        "base": DATABASE,
        "engine": "MySQL " + SERVER_VERSION,
        "instance": f"{HOST}:{PORT}",
        "generated_at": datetime.now().isoformat(timespec="seconds"),
        "student": {"name": "Rene David Cabrera Gonzalez", "id": "240107"},
        "stats": stats,
        "roles": roles,
        "tables": [],
        "routines": [{"type": t, "name": n} for t, n in routines],
        "events": [
            {"name": n, "status": s, "interval_value": v, "interval_field": f}
            for n, s, v, f in events
        ],
        "foreign_keys": [],
    }
    for table, data in schema.items():
        cols = []
        for col in data["columns"]:
            cols.append({
                "name": col["name"],
                "type": col["type"],
                "nullable": col["nullable"],
                "default": None if col["default"] is None else str(col["default"]),
                "extra": col["extra"],
                "keys": col["keys"],
                "references": reference_for(table, schema, col["name"]),
                "description": describe_column(table, col),
            })
        dictionary["tables"].append({
            "name": table,
            "description": data["description"],
            "row_count": data["row_count"],
            "columns": cols,
            "indexes": [
                {"name": n, "unique": i["unique"], "columns": i["columns"]}
                for n, i in data["indexes"].items()
            ],
            "foreign_keys": [
                {
                    "constraint": fk["constraint"],
                    "column": fk["column"],
                    "references": f"{fk['ref_table']}.{fk['ref_column']}",
                    "on_update": fk["on_update"],
                    "on_delete": fk["on_delete"],
                }
                for fk in data["foreign_keys"]
            ],
            "triggers": data["triggers"],
            "trace_view": data["trace_view"],
        })
        for fk in data["foreign_keys"]:
            dictionary["foreign_keys"].append({
                "from": table,
                "column": fk["column"],
                "to": fk["ref_table"],
                "ref_column": fk["ref_column"],
                "on_update": fk["on_update"],
                "on_delete": fk["on_delete"],
            })

    markdown = render_markdown(schema, routines, events, roles, stats)

    paths = {"markdown": os.path.join(DOCS, "DICCIONARIO_DATOS.md")}
    with open(paths["markdown"], "w", encoding="utf-8", newline="\n") as fh:
        fh.write(markdown)

    if args.archify_base:
        page = render_html(schema, model, stats, roles)
        paths.update({
            "dictionary": os.path.join(ARCHIFY, "diccionario_datos.json"),
            "model": os.path.join(ARCHIFY, "archify_modelo.json"),
            "html": os.path.join(ARCHIFY, "archify_nativo.html"),
        })
        with open(paths["dictionary"], "w", encoding="utf-8", newline="\n") as fh:
            json.dump(dictionary, fh, ensure_ascii=False, indent=2)
            fh.write("\n")
        with open(paths["model"], "w", encoding="utf-8", newline="\n") as fh:
            export_model = {
                "schema_version": model["schema_version"],
                "diagram_type": model["diagram_type"],
                "meta": model["meta"],
                "layout": model["layout"],
                "entities": model["entities"],
                "relationships": [
                    {
                        "id": rel["id"],
                        "from": rel["from"],
                        "to": rel["to"],
                        "fromCardinality": rel["fromCardinality"],
                        "toCardinality": rel["toCardinality"],
                        "fromOptional": rel["fromOptional"],
                        "toOptional": rel["toOptional"],
                    }
                    for rel in model["relationships"]
                ],
                "cards": model["cards"],
            }
            json.dump(export_model, fh, ensure_ascii=False, indent=2)
            fh.write("\n")
        with open(paths["html"], "w", encoding="utf-8", newline="\n") as fh:
            fh.write(page)
    else:
        print("Archify base omitido para no sobrescribir el visor interactivo.")
        print("Usa --archify-base solo si necesitas la version base de respaldo.")

    print("Documentacion generada:")
    for label, path in paths.items():
        size = os.path.getsize(path)
        print(f"  {label:11s} {path}  ({size:,} bytes)")
    print(f"  tablas={stats['tables']} fks={stats['foreign_keys']} triggers={stats['triggers']} "
          f"vistas={stats['views']} usuarios={stats['users']} productos={stats['products']}")


if __name__ == "__main__":
    main()
