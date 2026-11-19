#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Genera el Diccionario de Datos Extendido e Interactivo y el MERE de db_test.

Salidas (por omision):
  docs/archify/diccionario_datos.json   Modelo completo en formato maquina
  docs/archify/archify_modelo.json      Modelo Entidad-Relacion Extendido
  docs/archify/archify_nativo.html      Aplicacion autocontenida (sin internet)

Uso:
  python tools/generar_diccionario_interactivo.py --database db_test
  python tools/generar_diccionario_interactivo.py --database db_test_doc --password ****

La contrasena tambien se puede pasar con la variable de entorno MYSQL_PWD.
El script lee information_schema y COUNT(*) reales; ninguna cifra esta escrita
a mano. Las descripciones de negocio son interpretaciones y se marcan como
tales en la interfaz; los tipos, llaves, reglas y conteos son estructura real.
"""

from __future__ import annotations

import argparse
import json
import os
import re
import sys
import unicodedata
from collections import OrderedDict
from datetime import date, datetime, time, timedelta
from decimal import Decimal

try:
    import pymysql
except ImportError:  # pragma: no cover
    sys.exit("Falta PyMySQL. Instala con: python -m pip install pymysql")

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DOCS = os.path.join(ROOT, "docs")
ARCHIFY = os.path.join(DOCS, "archify")
TOOLS = os.path.join(ROOT, "tools")
ASSETS = os.path.join(TOOLS, "diccionario")

sys.path.insert(0, TOOLS)
import generar_documentacion as base  # noqa: E402  (reutiliza el diccionario curado)

# ---------------------------------------------------------------------------
# Metadatos de negocio (interpretaciones revisadas)
# ---------------------------------------------------------------------------

TABLE_META = {
    "tb_addresses": ("Direcciones", "Direcciones postales de envio y facturacion de cada usuario."),
    "tb_carriers": ("Paqueterias", "Empresas de mensajeria que trasladan los pedidos."),
    "tb_carts": ("Carritos", "Carrito de compra vigente de cada usuario."),
    "tb_countries": ("Paises", "Catalogo de paises y regiones usado por personas, proveedores y direcciones."),
    "tb_coupons": ("Cupones", "Cupones de descuento con vigencia y limite de usos."),
    "tb_inventory": ("Inventario", "Existencias de cada producto en cada almacen."),
    "tb_logs": ("Bitacora", "Registro automatico de altas, cambios y bajas de las tablas auditadas."),
    "tb_orders": ("Ordenes", "Pedidos realizados por los usuarios, con importes y estado."),
    "tb_payments": ("Pagos", "Pago asociado a una orden; la relacion es uno a uno."),
    "tb_people": ("Personas", "Datos personales de cada usuario; la relacion es uno a uno."),
    "tb_products": ("Productos", "Catalogo de articulos a la venta con precio, existencias y proveedor."),
    "tb_reviews": ("Resenas", "Calificaciones y comentarios de usuarios sobre productos."),
    "tb_roles": ("Roles", "Catalogo de roles que definen permisos dentro del sistema."),
    "tb_shipments": ("Envios", "Envio y guia de rastreo de una orden; la relacion es uno a uno."),
    "tb_suppliers": ("Proveedores", "Empresas que abastecen el catalogo de productos."),
    "tb_transactions": ("Transacciones", "Respuesta de la pasarela de pagos para cada pago."),
    "tb_users": ("Usuarios", "Cuentas de acceso a la tienda: correo, alias, clave y estado."),
    "tb_warehouses": ("Almacenes", "Ubicaciones fisicas donde se guarda el inventario."),
    "tbc_categories": ("Categorias", "Categorias y subcategorias del catalogo, organizadas en arbol."),
    "tbd_carts_products": ("Productos del carrito", "Detalle de los productos agregados a cada carrito."),
    "tbd_orders_products": ("Detalle de ordenes", "Productos, cantidades y precios de cada orden."),
    "tbd_products_categories": ("Producto - Categoria", "Asignacion de uno o varios productos a categorias."),
    "tbd_products_users_providers": ("Producto - Vendedor", "Relacion entre productos y los usuarios que los ofrecen."),
    "tbd_users_roles": ("Usuarios - Roles", "Asignacion de roles a usuarios y rol predeterminado."),
    "tbd_users_wishlist_products": ("Lista de deseos", "Productos que cada usuario guardo como favoritos."),
}

EXTRA_COLUMN_DESCRIPTIONS = {
    ("tbd_products_categories", "assigned_at"): "Fecha y hora en que se asigno la categoria al producto.",
    ("tbd_users_roles", "assigned_at"): "Fecha y hora en que se asigno el rol al usuario.",
    ("tbd_carts_products", "added_at"): "Fecha y hora en que el producto se agrego al carrito.",
    ("tbd_products_users_providers", "avalaible_date"): "Fecha desde la que el producto quedo disponible para el vendedor.",
    ("tbd_products_users_providers", "creation_date"): "Fecha y hora en que se creo la relacion producto-vendedor.",
    ("tbd_products_users_providers", "last_update"): "Fecha y hora del ultimo cambio en la relacion producto-vendedor.",
    ("tbd_users_wishlist_products", "status"): "Indica si el producto sigue guardado en la lista de deseos.",
}

# ---------------------------------------------------------------------------
# Vistas: metadatos de negocio y columnas de la vista consolidada P04
# ---------------------------------------------------------------------------

VIEW_META = {
    "vw_casos": {
        "friendly": "Casos P04 consolidados",
        "purpose": "Una fila por caso con toda la operacion de la Practica 04.",
        "description": (
            "Vista de consulta publicada en db_test_doc. Reune en una sola fila cada uno de los "
            "cinco casos de la Practica 04: corrida, usuario y roles, orden, direccion, pago, "
            "metodo, productos, cuotas, transacciones, reclamo, reenvio, reembolso, ajustes, "
            "cupon, envio, eventos e inventario. Se apoya en db_test_p04, donde viven los datos."
        ),
        "domain": "Vistas de consulta",
        "icon": "🧾",
        "query": "SELECT * FROM db_test_doc.vw_casos ORDER BY caso_numero;",
    },
}

VIEW_COLUMN_DESCRIPTIONS = {
    "caso_numero": "Numero del caso P04 (1 a 5); identifica el escenario sin repetir la corrida.",
    "caso": "Nombre legible del escenario de compra que representa la fila.",
    "run_code": "Codigo unico de la corrida que genero el caso.",
    "conexion": "Usuario de aplicacion que ejecuto la corrida (AppWeb o AppMobile).",
    "corrida_estado": "Estado de la corrida: EnProceso, Completado o Fallido.",
    "corrida_inicio": "Fecha y hora en que inicio la corrida.",
    "corrida_fin": "Fecha y hora en que termino la corrida; puede ser NULL si sigue en proceso.",
    "corrida_notas": "Nota tecnica o de negocio registrada al cerrar la corrida.",
    "orden_ID": "Identificador interno de la orden creada por el caso.",
    "orden_numero": "Folio visible de la orden.",
    "orden_estado": "Estado de la orden: Pendiente, Pagada, Enviada, Entregada o Cancelada.",
    "orden_fecha": "Fecha y hora de creacion de la orden.",
    "orden_subtotal": "Suma de los productos antes de impuestos y envio.",
    "orden_impuesto": "Impuesto calculado para la orden.",
    "orden_envio_costo": "Costo de envio cobrado en la orden.",
    "orden_total": "Total final de la orden (subtotal + impuesto + envio).",
    "usuario_ID": "Identificador del usuario que realizo la compra.",
    "usuario": "Alias o nick del usuario comprador.",
    "usuario_correo": "Correo electronico del usuario comprador.",
    "usuario_activo": "Indica si la cuenta del usuario esta activa (1) o inactiva (0).",
    "usuario_roles": "Roles asignados al usuario, con marcas de activo y rol predeterminado.",
    "direccion_ID": "Identificador de la direccion usada por la orden.",
    "direccion_etiqueta": "Etiqueta de la direccion, por ejemplo Casa u Oficina.",
    "direccion_tipo": "Tipo de direccion: Envio o Facturacion.",
    "direccion_calle": "Calle y numero de la direccion.",
    "direccion_ciudad": "Ciudad de la direccion.",
    "direccion_estado": "Estado o provincia de la direccion.",
    "direccion_cp": "Codigo postal de la direccion.",
    "pago_ID": "Identificador del pago asociado a la orden.",
    "pago_metodo": "Metodo general del pago: Tarjeta, PayPal, Transferencia, Efectivo o Cupon.",
    "pago_estado": "Estado del pago: Pendiente, Aprobado, Rechazado o Reembolsado.",
    "pago_monto": "Monto cobrado o intentado en el pago.",
    "pago_referencia": "Referencia o folio devuelto por la pasarela.",
    "pago_fecha": "Fecha y hora del pago.",
    "metodo_tipo": "Tipo detallado del metodo: TarjetaDebito, TarjetaCredito, TarjetaDigital, SPEI o CuponRegalo.",
    "metodo_alias": "Alias con el que el usuario identifica su metodo de pago.",
    "cuenta_simulada": "Numero de cuenta simulado del metodo (16 digitos, sin datos reales).",
    "banco": "Banco emisor o receptor asociado al metodo de pago.",
    "productos_lineas": "Cantidad de lineas de producto diferentes en la orden.",
    "productos_piezas": "Cantidad total de piezas compradas.",
    "productos_proveedores": "Cantidad de proveedores distintos que participan en la orden.",
    "productos_subtotal": "Suma del detalle de productos de la orden.",
    "productos_detalle": "Lista legible de productos, cantidades, precios y proveedores.",
    "cuotas_total": "Cantidad de mensualidades registradas para el pago.",
    "cuotas_aprobadas": "Cantidad de mensualidades aprobadas.",
    "cuotas_rechazadas": "Cantidad de mensualidades rechazadas.",
    "cuotas_pendientes": "Cantidad de mensualidades pendientes.",
    "cuotas_detalle": "Detalle de cada mensualidad con numero, monto y estado.",
    "transacciones_detalle": "Respuestas de la pasarela asociadas al pago.",
    "reclamo_numero": "Folio del reclamo asociado al caso, si existe.",
    "reclamo_tipo": "Motivo del reclamo: ProductoDanado, Devolucion, Reembolso o Reenvio.",
    "reclamo_estado": "Estado del reclamo: Abierta, EnRevision, Aprobada, Resuelta o Rechazada.",
    "reclamo_descripcion": "Descripcion del problema reportada por el usuario.",
    "reclamo_resolucion": "Resolucion o respuesta registrada al cerrar el reclamo.",
    "reclamo_fecha_resolucion": "Fecha y hora en que se resolvio el reclamo.",
    "reclamo_productos": "Productos involucrados en el reclamo.",
    "reenvio_guia": "Numero de guia del reenvio, si el caso genera uno.",
    "reenvio_estado": "Estado del reenvio: Preparando, EnTransito, Entregado o Devuelto.",
    "reenvio_fecha_envio": "Fecha y hora en que salio el reenvio.",
    "reenvio_fecha_entrega": "Fecha y hora en que se entrego el reenvio.",
    "reenvio_transportista": "Paqueteria que traslada el reenvio.",
    "reembolso_numero": "Folio del reembolso, si el caso lo genera.",
    "reembolso_monto": "Monto devuelto al usuario.",
    "reembolso_estado": "Estado del reembolso: Pendiente, Aprobado, Reembolsado o Rechazado.",
    "reembolso_motivo": "Motivo por el que se genero el reembolso.",
    "reembolso_fecha": "Fecha y hora del reembolso.",
    "ajustes_total": "Cantidad de ajustes aplicados al pago o a la orden.",
    "ajustes_monto": "Monto total ajustado.",
    "ajustes_detalle": "Detalle de cada ajuste y su motivo.",
    "cupon_codigo": "Codigo del cupon usado por el caso.",
    "cupon_tipo": "Tipo de descuento del cupon: Porcentaje o Monto.",
    "cupon_valor": "Valor del descuento del cupon.",
    "cupon_usos": "Veces que se ha utilizado el cupon.",
    "cupon_activo": "Indica si el cupon sigue activo (1) o inactivo (0).",
    "cupon_canje_estado": "Estado del canje del cupon: Aplicado o Reversado.",
    "cupon_canje_fecha": "Fecha y hora en que se aplico el cupon.",
    "cupon_reversion_fecha": "Fecha y hora en que se reverso el cupon.",
    "envio_guia": "Numero de guia del envio original.",
    "envio_estado": "Estado del envio original: Preparando, EnTransito, Entregado o Devuelto.",
    "envio_fecha_envio": "Fecha y hora en que salio el envio original.",
    "envio_fecha_entrega": "Fecha y hora en que se entrego el envio original.",
    "envio_transportista": "Paqueteria del envio original.",
    "envio_eventos": "Eventos logisticos del envio original.",
    "reenvio_eventos": "Eventos logisticos del reenvio.",
    "inventario_productos": "Stock y reservas de los productos que participan en el caso.",
    "resultado_operativo": "Resumen corto del resultado de orden, pago y total.",
    "resumen_caso": "Conclusion de negocio del caso en una frase.",
}

# Explicaciones redactadas para cada llave foranea (lenguaje cotidiano).
RELATION_TEXT = {
    ("tb_addresses", "country_ID", "tb_countries"): (
        "Cada direccion pertenece a un pais del catalogo. El campo country_ID guarda el numero "
        "de ese pais y evita escribir nombres de paises que no existan."
    ),
    ("tb_addresses", "user_ID", "tb_users"): (
        "Cada direccion le pertenece a un usuario. Si la cuenta se elimina, sus direcciones "
        "tambien se eliminan para no dejar datos huerfanos."
    ),
    ("tb_carts", "user_ID", "tb_users"): (
        "Cada carrito pertenece a una sola persona. Como user_ID es unico, un usuario no puede "
        "tener dos carritos activos al mismo tiempo."
    ),
    ("tb_inventory", "product_ID", "tb_products"): (
        "Cada registro de inventario corresponde a un producto del catalogo. Asi se sabe cuanto "
        "hay de cada articulo en cada almacen."
    ),
    ("tb_inventory", "warehouse_ID", "tb_warehouses"): (
        "Cada existencia esta guardada en un almacen concreto. No se puede borrar un almacen que "
        "todavia tenga inventario registrado."
    ),
    ("tb_orders", "shipping_address_ID", "tb_addresses"): (
        "La orden puede apuntar a la direccion donde se enviara el pedido. Es opcional: si la "
        "direccion se elimina, la orden se conserva y el campo queda vacio."
    ),
    ("tb_orders", "coupon_ID", "tb_coupons"): (
        "La orden puede usar un cupon de descuento. Es opcional: si el cupon se elimina, la orden "
        "se conserva y el campo queda vacio."
    ),
    ("tb_orders", "user_ID", "tb_users"): (
        "Cada orden fue realizada por un usuario. No se puede borrar una cuenta que tenga ordenes "
        "registradas, para no perder el historial de compras."
    ),
    ("tb_payments", "order_ID", "tb_orders"): (
        "Cada pago corresponde a una orden. Como order_ID es unico, una orden tiene como maximo "
        "un pago asociado (relacion uno a uno)."
    ),
    ("tb_people", "country_ID", "tb_countries"): (
        "Cada persona indica su pais de origen o residencia mediante country_ID."
    ),
    ("tb_people", "user_ID", "tb_users"): (
        "Los datos personales pertenecen a una cuenta de usuario. La relacion es uno a uno: cada "
        "cuenta tiene una sola ficha de persona y viceversa."
    ),
    ("tb_products", "supplier_ID", "tb_suppliers"): (
        "Cada producto tiene un proveedor que lo abastece. No se puede borrar un proveedor que "
        "todavia tenga productos asociados."
    ),
    ("tb_reviews", "product_ID", "tb_products"): (
        "Cada resena califica a un producto. Si el producto se elimina, sus resenas tambien se "
        "eliminan."
    ),
    ("tb_reviews", "user_ID", "tb_users"): (
        "Cada resena fue escrita por un usuario. Si la cuenta se elimina, sus resenas tambien se "
        "eliminan."
    ),
    ("tb_shipments", "address_ID", "tb_addresses"): (
        "El envio puede registrar la direccion de entrega. Es opcional: si la direccion se elimina, "
        "el envio se conserva y el campo queda vacio."
    ),
    ("tb_shipments", "carrier_ID", "tb_carriers"): (
        "Cada envio lo transporta una paqueteria. No se puede borrar una paqueteria que tenga "
        "envios registrados."
    ),
    ("tb_shipments", "order_ID", "tb_orders"): (
        "Cada envio corresponde a una orden. Como order_ID es unico, una orden tiene como maximo "
        "un envio asociado (relacion uno a uno)."
    ),
    ("tb_suppliers", "country_ID", "tb_countries"): (
        "Cada proveedor esta ubicado en un pais del catalogo."
    ),
    ("tb_transactions", "payment_ID", "tb_payments"): (
        "Cada transaccion es la respuesta de la pasarela para un pago. Si el pago se elimina, sus "
        "transacciones tambien se eliminan."
    ),
    ("tbc_categories", "sup_id_category", "tbc_categories"): (
        "Una categoria puede depender de otra categoria padre. Es una relacion consigo misma: las "
        "categorias principales tienen el campo vacio y las subcategorias apuntan a su padre."
    ),
    ("tbd_carts_products", "cart_ID", "tb_carts"): (
        "Cada linea de producto pertenece a un carrito. Si el carrito se elimina, sus lineas "
        "tambien se eliminan."
    ),
    ("tbd_carts_products", "product_ID", "tb_products"): (
        "Cada linea del carrito apunta a un producto del catalogo. Si el producto se elimina, la "
        "linea tambien desaparece."
    ),
    ("tbd_orders_products", "order_ID", "tb_orders"): (
        "Cada linea del detalle pertenece a una orden. Si la orden se elimina, su detalle tambien "
        "se elimina."
    ),
    ("tbd_orders_products", "product_ID", "tb_products"): (
        "Cada linea del detalle indica que producto se vendio. No se puede borrar un producto que "
        "aparezca en ordenes registradas."
    ),
    ("tbd_products_categories", "category_ID", "tbc_categories"): (
        "Cada asignacion conecta un producto con una categoria. Si la categoria se elimina, la "
        "asignacion tambien se elimina."
    ),
    ("tbd_products_categories", "product_ID", "tb_products"): (
        "Cada asignacion conecta un producto con una categoria. Si el producto se elimina, la "
        "asignacion tambien se elimina."
    ),
    ("tbd_products_users_providers", "product_ID", "tb_products"): (
        "Cada relacion indica que un producto es ofrecido por un vendedor. Si el producto se "
        "elimina, la relacion tambien se elimina."
    ),
    ("tbd_products_users_providers", "user_ID", "tb_users"): (
        "Cada relacion identifica al usuario vendedor. Si la cuenta se elimina, la relacion "
        "producto-vendedor tambien se elimina."
    ),
    ("tbd_users_roles", "role_ID", "tb_roles"): (
        "Cada asignacion otorga un rol a un usuario. No se puede borrar un rol que este asignado "
        "a alguna cuenta."
    ),
    ("tbd_users_roles", "user_ID", "tb_users"): (
        "Cada asignacion de rol pertenece a un usuario. Si la cuenta se elimina, sus roles "
        "asignados tambien se eliminan."
    ),
    ("tbd_users_wishlist_products", "product_ID", "tb_products"): (
        "Cada producto guardado en la lista de deseos debe existir en el catalogo. Si el producto "
        "se elimina, desaparece de las listas."
    ),
    ("tbd_users_wishlist_products", "user_ID", "tb_users"): (
        "Cada producto favorito le pertenece a un usuario. Si la cuenta se elimina, su lista de "
        "deseos tambien se elimina."
    ),
}

DOMAIN_INFO = {
    "Identidad y acceso": (
        "👤",
        "Cuentas, datos personales, roles, direcciones y paises. Responde a la pregunta: quien es "
        "quien y que puede hacer dentro del sistema.",
        ["tb_users", "tb_people", "tb_roles", "tbd_users_roles", "tb_countries", "tb_addresses"],
    ),
    "Catalogo y productos": (
        "📦",
        "Productos, categorias, proveedores, inventario y almacenes. Describe que se vende y donde "
        "se guarda.",
        ["tbc_categories", "tb_products", "tbd_products_categories", "tb_suppliers",
         "tbd_products_users_providers", "tb_inventory", "tb_warehouses"],
    ),
    "Comercio y clientes": (
        "🛒",
        "Carritos, ordenes, detalle de compra, cupones, resenas y lista de deseos. Registra la "
        "actividad comercial.",
        ["tb_carts", "tbd_carts_products", "tb_orders", "tbd_orders_products", "tb_coupons",
         "tb_reviews", "tbd_users_wishlist_products"],
    ),
    "Pagos y logistica": (
        "💳",
        "Pagos, transacciones de la pasarela, envios y paqueterias. Sigue el dinero y la entrega "
        "del pedido.",
        ["tb_payments", "tb_transactions", "tb_shipments", "tb_carriers"],
    ),
    "Auditoria": (
        "📝",
        "Bitacora central donde los triggers registran cada cambio de las tablas auditadas.",
        ["tb_logs"],
    ),
}

GLOSSARY = [
    ("Llave primaria", "Primary Key (PK)", "🔑",
     "Campo o combinacion de campos que identifica de forma unica cada fila. No se repite y no puede quedar vacio.",
     "Es como el numero de ficha de un expediente: no hay dos iguales."),
    ("Llave foranea", "Foreign Key (FK)", "🔗",
     "Campo que guarda el identificador de una fila de otra tabla para conectarlas.",
     "Es como escribir en una factura el numero de cliente: permite saber a quien pertenece."),
    ("Llave unica", "Unique Key (UK)", "🔎",
     "Restriccion que impide repetir un valor, aunque permite un valor vacio si la columna es opcional.",
     "Sirve para datos que deben ser distintos, como un correo o un folio."),
    ("NULL", "Valor nulo", "∅",
     "Significa que el campo no tiene un valor registrado. No es lo mismo que cero ni que una cadena vacia.",
     "Es un espacio en blanco: la informacion no se capturo."),
    ("Campo obligatorio", "NOT NULL", "●",
     "La columna debe tener un valor en todas las filas; la base rechaza un registro sin ese dato.",
     "Es un dato que el sistema exige antes de guardar."),
    ("Campo opcional", "NULL permitido", "○",
     "La columna puede quedar vacia sin que la base marque error.",
     "Es informacion complementaria que puede faltar."),
    ("Valor por omision", "DEFAULT", "⚙️",
     "Valor que la base escribe automaticamente cuando no se indica otro.",
     "Es el valor que viene precargado, como una casilla ya marcada."),
    ("Autoincremental", "AUTO_INCREMENT", "🔼",
     "La base asigna el siguiente numero disponible cada vez que se crea una fila.",
     "Es como el folio consecutivo de una nota."),
    ("Enumeracion", "ENUM", "🎚️",
     "Lista cerrada de valores permitidos. La base rechaza cualquier otro valor.",
     "Es un menu desplegable: solo se puede elegir una de las opciones."),
    ("Booleano / Si-No", "BIT(1)", "✅",
     "Campo que solo admite dos valores: 1 (si/activo) o 0 (no/inactivo).",
     "Funciona como un interruptor de encendido y apagado."),
    ("Texto", "CHAR / VARCHAR / TEXT", "📝",
     "Cadena de caracteres. VARCHAR usa solo el espacio necesario; TEXT es para textos largos.",
     "Guarda nombres, correos, comentarios y descripciones."),
    ("Numero entero", "INT / TINYINT / BIGINT", "🔢",
     "Numero sin decimales. Se usa para identificadores, cantidades y contadores.",
     "Cuenta unidades completas."),
    ("Importe decimal", "DECIMAL(p,s)", "💰",
     "Numero con decimales exactos. p es el total de digitos y s los decimales.",
     "Se usa para dinero porque no pierde centavos."),
    ("Fecha y hora", "DATE / DATETIME", "📅",
     "DATE guarda solo la fecha; DATETIME guarda fecha y hora.",
     "Sirve para saber cuando ocurrio algo."),
    ("Indice", "INDEX", "⚡",
     "Estructura auxiliar que acelera las busquedas por una o varias columnas.",
     "Es como el indice de un libro: encuentra rapido sin leer todo."),
    ("Restriccion", "CONSTRAINT", "🛡️",
     "Regla que la base verifica antes de aceptar un dato (llaves, unicidad, reglas de borrado).",
     "Es un candado que protege la calidad de los datos."),
    ("ON DELETE / ON UPDATE", "Accion referencial", "🔁",
     "Indica que hacer con las filas relacionadas cuando se borra o cambia la fila principal: CASCADE, RESTRICT o SET NULL.",
     "Define si los datos hijos se borran, se bloquean o quedan sin padre."),
    ("Cascada", "CASCADE", "🌊",
     "Si se borra o actualiza la fila principal, el cambio se propaga a las filas relacionadas.",
     "Se elimina el padre y tambien sus hijos."),
    ("Restringir", "RESTRICT", "⛔",
     "Impide borrar o actualizar la fila principal si todavia tiene filas relacionadas.",
     "No deja borrar algo que aun se esta usando."),
    ("Poner en NULL", "SET NULL", "🕳️",
     "Cuando se borra la fila principal, el campo relacionado se deja vacio.",
     "Se conserva el hijo, pero ya sin el dato del padre."),
    ("Relacion 1:1", "Uno a uno", "↔️",
     "Cada fila de una tabla se conecta con una sola fila de la otra, y viceversa.",
     "Una persona tiene una sola ficha y una ficha pertenece a una sola persona."),
    ("Relacion 1:N", "Uno a muchos", "↠",
     "Una fila principal puede tener muchas filas relacionadas; cada fila relacionada pertenece a una sola principal.",
     "Un cliente tiene muchas ordenes, pero cada orden pertenece a un cliente."),
    ("Relacion N:M", "Muchos a muchos", "⇄",
     "Varias filas de una tabla se conectan con varias de otra. Se representa con una tabla intermedia.",
     "Un producto puede estar en muchas categorias y una categoria tener muchos productos."),
    ("Trigger", "Disparador", "⚡",
     "Programa que la base ejecuta automaticamente despues de un alta, cambio o baja.",
     "Es una regla automatica que deja constancia de lo que paso."),
    ("Vista", "VIEW", "👁️",
     "Consulta guardada que se comporta como una tabla de solo lectura.",
     "Es una ventana prearmada sobre los datos."),
    ("Registro / fila", "Row", "📄",
     "Cada elemento individual guardado en una tabla.",
     "Es una linea de una lista: un producto, un usuario, una orden."),
    ("Columna / campo", "Column", "📋",
     "Cada tipo de dato que se guarda para todos los registros de una tabla.",
     "Es cada casilla del formulario: nombre, precio, fecha."),
]

TYPE_INFO = {
    "text": ("📝", "Texto", "Nombres, correos, descripciones y codigos."),
    "number": ("🔢", "Numero", "Cantidades, contadores y identificadores numericos."),
    "currency": ("💰", "Importe", "Dinero con decimales exactos."),
    "date": ("📅", "Fecha y hora", "Momentos o fechas del calendario."),
    "bool": ("✅", "Si / No", "Interruptores de activo/inactivo o verdadero/falso."),
    "id": ("🆔", "Identificador", "Numero que distingue un registro de otro."),
    "other": ("📋", "Otro", "Tipos especiales o compuestos."),
}

SENSITIVE_COLUMNS = {"password", "contrasena", "token", "secret"}


# ---------------------------------------------------------------------------
# Utilidades de extraccion
# ---------------------------------------------------------------------------

def q(cur, sql, args=()):
    cur.execute(sql, args)
    return cur.fetchall()


def fold_key(text):
    """Normaliza tildes para emparejar los nombres de los carriles."""
    return "".join(
        ch for ch in unicodedata.normalize("NFKD", text) if not unicodedata.combining(ch)
    ).lower()


def one(cur, sql, args=()):
    row = q(cur, sql, args)
    return row[0][0] if row else None


def json_value(value):
    if value is None:
        return None
    if isinstance(value, (datetime, date, time)):
        return value.isoformat(sep=" ") if isinstance(value, datetime) else value.isoformat()
    if isinstance(value, timedelta):
        return str(value)
    if isinstance(value, Decimal):
        return float(value)
    if isinstance(value, bytes):
        return "1" if value not in (b"\x00",) else "0"
    return value


def clean_sample(value):
    value = json_value(value)
    if isinstance(value, str):
        value = value.replace("\n", " ").replace("\r", " ").strip()
        if len(value) > 70:
            value = value[:67] + "..."
    return value


def parse_enum(column_type):
    if column_type.lower().startswith("enum(") or column_type.lower().startswith("set("):
        return re.findall(r"'((?:[^'\\]|\\.)*)'", column_type)
    return []


def numeric_size(column_type):
    m = re.match(r"(decimal|numeric)\((\d+),(\d+)\)", column_type.lower())
    if m:
        return int(m.group(2)), int(m.group(3))
    return None, None


def type_category(name, data_type, column_type):
    dt = (data_type or "").lower()
    name_l = name.lower()
    if name_l == "id" or name_l.endswith("_id") or name_l.startswith("id_"):
        return "id"
    if dt in ("bit", "bool", "boolean"):
        return "bool"
    if dt in ("enum", "set"):
        return "text"
    if name_l.startswith(("is_", "has_", "es_", "tiene_")) or name_l in ("status", "activo", "active"):
        if dt in ("tinyint", "smallint", "mediumint", "int", "integer", "bigint"):
            return "bool"
    if dt in ("date", "datetime", "timestamp", "time", "year"):
        return "date"
    if dt in ("decimal", "numeric", "float", "double", "real"):
        if any(k in name_l for k in ("price", "precio", "amount", "monto", "total", "subtotal",
                                     "tax", "impuesto", "cost", "costo", "discount", "descuento",
                                     "value", "valor", "capacity", "capacidad")):
            return "currency"
        return "number"
    if dt in ("tinyint", "smallint", "mediumint", "int", "integer", "bigint"):
        return "number"
    if dt in ("char", "varchar", "text", "tinytext", "mediumtext", "longtext", "enum", "set"):
        return "text"
    return "other"


def friendly_size(column_type):
    m = re.match(r"(?:var)?char\((\d+)\)", column_type.lower())
    if m:
        return f"max. {int(m.group(1)):,} caracteres"
    m = re.match(r"(?:decimal|numeric)\((\d+),(\d+)\)", column_type.lower())
    if m:
        return f"{m.group(1)} digitos, {m.group(2)} decimales"
    if column_type.lower().startswith("text"):
        return "texto largo"
    return None


def relation_cardinality(table, column, indexes, ref_table):
    """Devuelve from_card, to_card, kind segun la estructura real."""
    idx_list = indexes.values() if isinstance(indexes, dict) else indexes
    unique_single = any(
        idx["unique"] and idx["columns"] == [column]
        for idx in idx_list if idx["columns"]
    )
    if table == ref_table:
        return "many", "one", "self"
    if unique_single:
        return "one", "one", "one_to_one"
    return "many", "one", "many_to_one"


def human_relation_kind(kind):
    return {
        "one_to_one": "Uno a uno (1:1)",
        "many_to_one": "Uno a muchos (1:N)",
        "self": "Jerarquia autorreferente (1:N)",
    }.get(kind, "Relacion")


def view_friendly_name(view):
    meta = VIEW_META.get(view)
    if meta:
        return meta["friendly"], meta["purpose"], meta["description"]
    if view.startswith("vw_trazabilidad_"):
        table = view[len("vw_trazabilidad_"):]
        return (
            f"Trazabilidad de {table}",
            f"Historial de cambios de la tabla {table}.",
            f"Vista de solo lectura que muestra el historial de auditoria de {table}.",
        )
    return (
        view[3:].replace("_", " ").strip().title() if view.startswith("vw_") else view,
        "Vista de solo lectura de la base de datos.",
        f"Vista de consulta {view}; no almacena datos propios.",
    )


def view_column_description(view, name):
    if view == "vw_casos":
        explicit = VIEW_COLUMN_DESCRIPTIONS.get(name)
        if explicit:
            return explicit, "curated"
    explicit = EXTRA_COLUMN_DESCRIPTIONS.get((view, name))
    if explicit:
        return explicit, "curated"
    inferred = base.describe_column(view, {"name": name})
    if inferred and inferred.strip() and inferred.strip() != "Atributo del registro.":
        return inferred, "inferred"
    return f"Columna calculada por la vista {view}.", "inferred"


def load_view_details(cur, database, views):
    details = []
    for view in sorted(views):
        try:
            row_count = int(one(cur, f"SELECT COUNT(*) FROM `{view}`") or 0)
        except Exception:
            row_count = 0

        meta_row = q(cur, """
            SELECT VIEW_DEFINITION, IS_UPDATABLE, SECURITY_TYPE, CHECK_OPTION, DEFINER
            FROM information_schema.VIEWS
            WHERE TABLE_SCHEMA=%s AND TABLE_NAME=%s
        """, (database, view))
        definition, updatable, security, check_option, definer = (
            meta_row[0] if meta_row else (None, None, None, None, None)
        )

        base_tables = []
        try:
            base_tables = [
                f"{schema}.{table}" for schema, table in q(cur, """
                    SELECT TABLE_SCHEMA, TABLE_NAME
                    FROM information_schema.VIEW_TABLE_USAGE
                    WHERE VIEW_SCHEMA=%s AND VIEW_NAME=%s
                    ORDER BY TABLE_SCHEMA, TABLE_NAME
                """, (database, view))
            ]
        except Exception:
            base_tables = []

        columns = []
        for (name, ctype, dtype, nullable, default, extra, key, comment,
             char_len, num_prec, num_scale, dt_prec, ordinal) in q(cur, """
            SELECT COLUMN_NAME, COLUMN_TYPE, DATA_TYPE, IS_NULLABLE, COLUMN_DEFAULT, EXTRA,
                   COLUMN_KEY, COLUMN_COMMENT, CHARACTER_MAXIMUM_LENGTH, NUMERIC_PRECISION,
                   NUMERIC_SCALE, DATETIME_PRECISION, ORDINAL_POSITION
            FROM information_schema.COLUMNS
            WHERE TABLE_SCHEMA=%s AND TABLE_NAME=%s
            ORDER BY ORDINAL_POSITION
        """, (database, view)):
            category = type_category(name, dtype, ctype)
            precision, scale = numeric_size(ctype)
            desc, desc_source = view_column_description(view, name)
            samples = []
            if view == "vw_casos" and row_count and name.lower() not in SENSITIVE_COLUMNS:
                try:
                    raw = q(cur, f"SELECT `{name}` FROM `{view}` WHERE `{name}` IS NOT NULL LIMIT 3")
                    samples = [clean_sample(v[0]) for v in raw if v[0] is not None]
                    seen = set()
                    samples = [s for s in samples if not (s in seen or seen.add(s))]
                except Exception:
                    samples = []
            columns.append({
                "name": name,
                "ordinal": int(ordinal),
                "type": ctype,
                "data_type": dtype,
                "category": category,
                "category_label": TYPE_INFO[category][1],
                "nullable": nullable == "YES",
                "default": json_value(default),
                "extra": extra or "",
                "auto_increment": False,
                "on_update": False,
                "comment": comment or "",
                "length": int(char_len) if char_len is not None else None,
                "size_label": friendly_size(ctype),
                "precision": int(num_prec) if num_prec is not None else precision,
                "scale": int(num_scale) if num_scale is not None else scale,
                "datetime_precision": int(dt_prec) if dt_prec is not None else None,
                "enum_values": parse_enum(ctype),
                "is_pk": False,
                "is_fk": False,
                "is_unique": False,
                "keys": key,
                "description": desc,
                "description_source": desc_source,
                "samples": samples,
                "reference": None,
                "fk": None,
            })

        preview = None
        if view == "vw_casos":
            preview_columns = [
                ("caso_numero", "Caso"),
                ("caso", "Escenario"),
                ("orden_numero", "Orden"),
                ("usuario", "Usuario"),
                ("orden_total", "Total"),
                ("pago_estado", "Pago"),
                ("reclamo_estado", "Reclamo"),
                ("reenvio_estado", "Reenvio"),
                ("reembolso_estado", "Reembolso"),
                ("resultado_operativo", "Resultado"),
            ]
            try:
                rows = q(
                    cur,
                    "SELECT " + ", ".join(f"`{name}`" for name, _ in preview_columns) +
                    f" FROM `{view}` ORDER BY caso_numero",
                )
                preview = {
                    "columns": [{"name": name, "label": label} for name, label in preview_columns],
                    "rows": [[clean_sample(value) for value in row] for row in rows],
                }
            except Exception:
                preview = None

        friendly, purpose, description = view_friendly_name(view)
        meta = VIEW_META.get(view, {})
        details.append({
            "name": view,
            "friendly": friendly,
            "purpose": purpose,
            "description": description,
            "description_source": "curated" if meta else "inferred",
            "row_count": row_count,
            "columns": columns,
            "indexes": [],
            "primary_key": [],
            "foreign_keys": [],
            "triggers": [],
            "relationships_out": [],
            "relationships_in": [],
            "fk_count": 0,
            "pk_count": 0,
            "uk_count": 0,
            "index_count": 0,
            "required_count": len([c for c in columns if not c["nullable"]]),
            "optional_count": len([c for c in columns if c["nullable"]]),
            "domain": meta.get("domain", "Vistas de consulta"),
            "sample_ready": any(c["samples"] for c in columns),
            "definition": definition or "",
            "is_updatable": updatable or "",
            "security_type": security or "",
            "check_option": check_option or "",
            "definer": definer or "",
            "base_tables": base_tables,
            "preview": preview,
            "query": meta.get("query", f"SELECT * FROM {database}.{view} LIMIT 100;"),
            "icon": meta.get("icon", "👁️"),
            "is_view": True,
            "engine": "VIEW",
            "collation": None,
        })
    return details


# ---------------------------------------------------------------------------
# Carga del esquema
# ---------------------------------------------------------------------------

def load(conn, database):
    cur = conn.cursor()
    tables = [r[0] for r in q(cur, """
        SELECT TABLE_NAME FROM information_schema.TABLES
        WHERE TABLE_SCHEMA=%s AND TABLE_TYPE='BASE TABLE'
        ORDER BY TABLE_NAME
    """, (database,))]

    views = {r[0] for r in q(cur, """
        SELECT TABLE_NAME FROM information_schema.VIEWS WHERE TABLE_SCHEMA=%s
    """, (database,))}

    triggers = {}
    for table, event, timing, name in q(cur, """
        SELECT EVENT_OBJECT_TABLE, EVENT_MANIPULATION, ACTION_TIMING, TRIGGER_NAME
        FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA=%s
        ORDER BY EVENT_OBJECT_TABLE, ACTION_TIMING, EVENT_MANIPULATION
    """, (database,)):
        triggers.setdefault(table, []).append({"name": name, "event": event, "timing": timing})

    routines = q(cur, """
        SELECT ROUTINE_TYPE, ROUTINE_NAME FROM information_schema.ROUTINES
        WHERE ROUTINE_SCHEMA=%s ORDER BY ROUTINE_TYPE, ROUTINE_NAME
    """, (database,))
    events = q(cur, """
        SELECT EVENT_NAME, STATUS, INTERVAL_VALUE, INTERVAL_FIELD
        FROM information_schema.EVENTS WHERE EVENT_SCHEMA=%s ORDER BY EVENT_NAME
    """, (database,))

    schema = OrderedDict()
    for table in tables:
        row_count = int(one(cur, f"SELECT COUNT(*) FROM `{table}`") or 0)

        indexes = OrderedDict()
        for idx_name, non_unique, col, seq, idx_type in q(cur, """
            SELECT INDEX_NAME, NON_UNIQUE, COLUMN_NAME, SEQ_IN_INDEX, INDEX_TYPE
            FROM information_schema.STATISTICS
            WHERE TABLE_SCHEMA=%s AND TABLE_NAME=%s
            ORDER BY INDEX_NAME, SEQ_IN_INDEX
        """, (database, table)):
            entry = indexes.setdefault(idx_name, {
                "name": idx_name, "unique": non_unique == 0, "columns": [], "type": idx_type,
            })
            entry["columns"].append(col)

        fks = []
        for constraint, col, ref_table, ref_col, upd, dele in q(cur, """
            SELECT k.CONSTRAINT_NAME, k.COLUMN_NAME, k.REFERENCED_TABLE_NAME,
                   k.REFERENCED_COLUMN_NAME, r.UPDATE_RULE, r.DELETE_RULE
            FROM information_schema.KEY_COLUMN_USAGE k
            JOIN information_schema.REFERENTIAL_CONSTRAINTS r
              ON r.CONSTRAINT_SCHEMA=k.CONSTRAINT_SCHEMA
             AND r.CONSTRAINT_NAME=k.CONSTRAINT_NAME
            WHERE k.TABLE_SCHEMA=%s AND k.TABLE_NAME=%s
              AND k.REFERENCED_TABLE_NAME IS NOT NULL
            ORDER BY k.CONSTRAINT_NAME, k.ORDINAL_POSITION
        """, (database, table)):
            fks.append({
                "constraint": constraint, "column": col, "ref_table": ref_table,
                "ref_column": ref_col, "on_update": upd, "on_delete": dele,
            })

        pk_cols = indexes.get("PRIMARY", {}).get("columns", [])
        unique_single = {i["columns"][0] for i in indexes.values()
                         if i["unique"] and len(i["columns"]) == 1}
        fk_by_col = {fk["column"]: fk for fk in fks}

        columns = []
        for (name, ctype, dtype, nullable, default, extra, key, comment,
             char_len, num_prec, num_scale, dt_prec, ordinal) in q(cur, """
            SELECT COLUMN_NAME, COLUMN_TYPE, DATA_TYPE, IS_NULLABLE, COLUMN_DEFAULT, EXTRA,
                   COLUMN_KEY, COLUMN_COMMENT, CHARACTER_MAXIMUM_LENGTH, NUMERIC_PRECISION,
                   NUMERIC_SCALE, DATETIME_PRECISION, ORDINAL_POSITION
            FROM information_schema.COLUMNS
            WHERE TABLE_SCHEMA=%s AND TABLE_NAME=%s
            ORDER BY ORDINAL_POSITION
        """, (database, table)):
            category = type_category(name, dtype, ctype)
            enum_values = parse_enum(ctype)
            precision, scale = numeric_size(ctype)
            is_pk = name in pk_cols
            is_fk = name in fk_by_col
            is_uk = name in unique_single and not is_pk

            desc = EXTRA_COLUMN_DESCRIPTIONS.get((table, name))
            desc_source = "curated"
            if not desc:
                desc = base.describe_column(table, {"name": name})
                key_tuple = (table, name)
                if not (key_tuple in base.TABLE_COLUMN_OVERRIDES or name in base.COLUMN_DESCRIPTIONS):
                    desc_source = "inferred"
            if is_pk and name == "ID":
                desc = "Numero unico que identifica cada registro de la tabla (llave primaria)."
            if not desc or desc.strip() == "Atributo del registro.":
                desc = f"Guarda el dato '{name}' de cada registro."
                desc_source = "inferred"

            samples = []
            if name.lower() not in SENSITIVE_COLUMNS and row_count:
                try:
                    raw = q(cur, f"SELECT `{name}` FROM `{table}` WHERE `{name}` IS NOT NULL LIMIT 3")
                    samples = [clean_sample(v[0]) for v in raw if v[0] is not None]
                    # valores unicos conservando orden
                    seen = set()
                    samples = [s for s in samples if not (s in seen or seen.add(s))]
                except Exception:
                    samples = []

            columns.append({
                "name": name,
                "ordinal": int(ordinal),
                "type": ctype,
                "data_type": dtype,
                "category": category,
                "category_label": TYPE_INFO[category][1],
                "nullable": nullable == "YES",
                "default": json_value(default),
                "extra": extra or "",
                "auto_increment": "auto_increment" in (extra or ""),
                "on_update": "on update" in (extra or "").lower(),
                "comment": comment or "",
                "length": int(char_len) if char_len is not None else None,
                "size_label": friendly_size(ctype),
                "precision": int(num_prec) if num_prec is not None else precision,
                "scale": int(num_scale) if num_scale is not None else scale,
                "datetime_precision": int(dt_prec) if dt_prec is not None else None,
                "enum_values": enum_values,
                "is_pk": is_pk,
                "is_fk": is_fk,
                "is_unique": is_uk,
                "keys": key,
                "description": desc,
                "description_source": desc_source,
                "samples": samples,
                "reference": (f"{fk_by_col[name]['ref_table']}.{fk_by_col[name]['ref_column']}"
                              if is_fk else None),
                "fk": fk_by_col.get(name),
            })

        schema[table] = {
            "name": table,
            "friendly": TABLE_META.get(table, (table, ""))[0],
            "purpose": TABLE_META.get(table, (table, ""))[1],
            "description": base.TABLE_DESCRIPTIONS.get(table, ""),
            "description_source": "curated" if table in base.TABLE_DESCRIPTIONS else "inferred",
            "row_count": row_count,
            "columns": columns,
            "indexes": list(indexes.values()),
            "primary_key": pk_cols,
            "foreign_keys": fks,
            "triggers": triggers.get(table, []),
            "trace_view": f"vw_trazabilidad_{table}" if f"vw_trazabilidad_{table}" in views else None,
            "engine": None,
            "collation": None,
        }

    # engine y collation
    for table, engine, collation, tcomment in q(cur, """
        SELECT TABLE_NAME, ENGINE, TABLE_COLLATION, TABLE_COMMENT
        FROM information_schema.TABLES WHERE TABLE_SCHEMA=%s AND TABLE_TYPE='BASE TABLE'
    """, (database,)):
        if table in schema:
            schema[table]["engine"] = engine
            schema[table]["collation"] = collation
            if tcomment:
                schema[table]["comment"] = tcomment

    view_details = load_view_details(cur, database, views)
    cur.close()
    return schema, views, view_details, triggers, routines, events


# ---------------------------------------------------------------------------
# Construccion del modelo
# ---------------------------------------------------------------------------

def build(conn, database, source_name, display_name=None):
    schema, views, view_details, triggers, routines, events = load(conn, database)
    documented = display_name or (database[:-4] if database.endswith("_doc") else database)

    # Dominios segun el orden visual del MERE
    domain_info = {fold_key(name): value for name, value in DOMAIN_INFO.items()}
    lane_of = {}
    domains = []
    for order, (lane, color, table_names) in enumerate(base.LANES):
        icon, desc, _ = domain_info[fold_key(lane)]
        present = [t for t in table_names if t in schema]
        domains.append({
            "id": re.sub(r"[^a-z0-9]+", "-", lane.lower()).strip("-"),
            "name": lane, "icon": icon, "description": desc, "color": color,
            "order": order, "tables": present,
            "table_count": len(present),
            "records": sum(schema[t]["row_count"] for t in present),
            "columns": sum(len(schema[t]["columns"]) for t in present),
        })
        for t in present:
            lane_of[t] = lane

    # relaciones
    relationships = []
    rel_index = 0
    for table, data in schema.items():
        for fk in data["foreign_keys"]:
            col = next(c for c in data["columns"] if c["name"] == fk["column"])
            from_card, to_card, kind = relation_cardinality(
                table, fk["column"], data["indexes"], fk["ref_table"]
            )
            explanation = RELATION_TEXT.get((table, fk["column"], fk["ref_table"]))
            if not explanation:
                explanation = (
                    f"El campo {fk['column']} de {table} guarda el identificador de un registro "
                    f"de {fk['ref_table']}. Asi cada fila de {table} queda conectada con su fila "
                    f"correspondiente en {fk['ref_table']}."
                )
            rel_index += 1
            relationships.append({
                "id": f"rel-{rel_index:02d}",
                "name": fk["constraint"],
                "from": table,
                "from_label": data["friendly"],
                "from_column": fk["column"],
                "to": fk["ref_table"],
                "to_label": schema[fk["ref_table"]]["friendly"],
                "to_column": fk["ref_column"],
                "from_cardinality": from_card,
                "to_cardinality": to_card,
                "kind": kind,
                "kind_label": human_relation_kind(kind),
                "optional": bool(col["nullable"]),
                "on_update": fk["on_update"],
                "on_delete": fk["on_delete"],
                "technical": (
                    f"`{table}.{fk['column']}` → `{fk['ref_table']}.{fk['ref_column']}` "
                    f"(restriccion `{fk['constraint']}`; ON UPDATE {fk['on_update']}, "
                    f"ON DELETE {fk['on_delete']})"
                ),
                "explanation": explanation,
                "source": "structure",
            })

    for table, data in schema.items():
        data["relationships_out"] = [r for r in relationships if r["from"] == table]
        data["relationships_in"] = [r for r in relationships if r["to"] == table]
        data["fk_count"] = len(data["foreign_keys"])
        data["pk_count"] = 1 if data["primary_key"] else 0
        data["uk_count"] = len([i for i in data["indexes"] if i["unique"] and i["name"] != "PRIMARY"])
        data["index_count"] = len(data["indexes"])
        data["required_count"] = len([c for c in data["columns"] if not c["nullable"]])
        data["optional_count"] = len([c for c in data["columns"] if c["nullable"]])
        data["domain"] = lane_of.get(table, "Otros")
        data["sample_ready"] = any(c["samples"] for c in data["columns"])
        data["related_tables"] = sorted({
            r["to"] if r["from"] == table else r["from"] for r in
            data["relationships_in"] + data["relationships_out"]
        })

    all_columns = [c for t in schema.values() for c in t["columns"]]
    type_counts = OrderedDict((k, 0) for k in TYPE_INFO)
    for c in all_columns:
        type_counts[c["category"]] += 1

    stats = {
        "tables": len(schema),
        "records": sum(t["row_count"] for t in schema.values()),
        "columns": len(all_columns),
        "relationships": len(relationships),
        "primary_keys": len([t for t in schema.values() if t["primary_key"]]),
        "primary_key_columns": sum(len(t["primary_key"]) for t in schema.values()),
        "foreign_keys": len(relationships),
        "unique_keys": sum(t["uk_count"] for t in schema.values()),
        "required_columns": sum(1 for c in all_columns if not c["nullable"]),
        "optional_columns": sum(1 for c in all_columns if c["nullable"]),
        "tables_with_relations": sum(1 for t in schema.values() if t["relationships_in"] or t["relationships_out"]),
        "tables_without_relations": sum(1 for t in schema.values() if not t["relationships_in"] and not t["relationships_out"]),
        "views": len(views),
        "view_columns": sum(len(v["columns"]) for v in view_details),
        "view_records": sum(v["row_count"] for v in view_details),
        "triggers": sum(len(v) for v in triggers.values()),
        "procedures": sum(1 for typ, _ in routines if typ == "PROCEDURE"),
        "functions": sum(1 for typ, _ in routines if typ == "FUNCTION"),
        "events": len(events),
        "type_counts": type_counts,
        "one_to_one": sum(1 for r in relationships if r["kind"] == "one_to_one"),
        "many_to_one": sum(1 for r in relationships if r["kind"] == "many_to_one"),
        "self_references": sum(1 for r in relationships if r["kind"] == "self"),
        "junction_tables": len([t for t in schema.values() if len(t["primary_key"]) > 1 and t["fk_count"] >= 2]),
        "total_indexes": sum(t["index_count"] for t in schema.values()),
        "largest_table": max(schema.values(), key=lambda t: t["row_count"])["name"],
        "largest_rows": max(t["row_count"] for t in schema.values()),
    }

    server = conn.get_server_info()
    cur = conn.cursor()
    charset = one(cur, "SELECT @@character_set_database")
    collation = one(cur, "SELECT @@collation_database")
    cur.close()

    top_tables = sorted(schema.values(), key=lambda t: t["row_count"], reverse=True)
    meta = {
        "title": "Diccionario de Datos Extendido e Interactivo",
        "subtitle": f"Base de datos {documented} · Modelo Entidad-Relacion Extendido",
        "database": documented,
        "restored_as": database,
        "engine": "MySQL",
        "server_version": server,
        "instance": conn.get_host_info(),
        "charset": charset,
        "collation": collation,
        "generated_at": datetime.now().isoformat(timespec="seconds"),
        "student": "Rene David Cabrera Gonzalez",
        "student_id": "240107",
        "source": source_name,
        "quality_note": (
            "Los tipos, longitudes, llaves, reglas referenciales, triggers y conteos se leyeron "
            "directamente de information_schema y de COUNT(*) sobre la base restaurada del "
            "respaldo. Las descripciones de negocio son interpretaciones generadas a partir de "
            "nombres, tipos, restricciones y valores de ejemplo; se identifican con la etiqueta "
            "'Interpretacion'."
        ),
    }

    # Posiciones del diagrama (carriles)
    positions = {}
    lane_heights = {}
    for lane_idx, (lane, color, table_names) in enumerate(base.LANES):
        present = [t for t in table_names if t in schema]
        x = 60 + lane_idx * (base.CARD_W + base.GAP_X)
        y = 130
        for table in present:
            n = len(schema[table]["columns"])
            h = base.HEADER_H + n * base.ROW_H + 14
            positions[table] = {
                "x": x, "y": y, "w": base.CARD_W, "h": h,
                "lane": lane, "color": color,
            }
            y += h + base.GAP_Y
        lane_heights[lane] = y

    canvas = {
        "width": 60 * 2 + len(base.LANES) * (base.CARD_W + base.GAP_X) - base.GAP_X,
        "height": max(lane_heights.values()) if lane_heights else 1200,
        "header": base.HEADER_H,
        "row": base.ROW_H,
    }

    junction = [t["name"] for t in schema.values()
                if len(t["primary_key"]) > 1 and t["fk_count"] >= 2]

    observations = [
        {
            "icon": "📝", "color": "red", "title": "Auditoria centralizada",
            "text": (f"{stats['triggers']} triggers AFTER INSERT/UPDATE/DELETE escriben en tb_logs "
                     f"({schema['tb_logs']['row_count']:,} registros). La propia tabla tb_logs no "
                     f"se audita a si misma."),
            "tables": ["tb_logs"],
        },
        {
            "icon": "🔗", "color": "blue", "title": "Relaciones uno a uno",
            "text": ("Cuatro llaves foraneas son unicas y convierten la relacion en 1:1: "
                     "tb_people.user_ID, tb_carts.user_ID, tb_payments.order_ID y "
                     "tb_shipments.order_ID."),
            "tables": ["tb_people", "tb_carts", "tb_payments", "tb_shipments"],
        },
        {
            "icon": "🌳", "color": "green", "title": "Jerarquia de categorias",
            "text": ("tbc_categories.sup_id_category apunta a tbc_categories.ID. Permite arboles "
                     "de categorias y subcategorias; el campo es opcional y usa ON DELETE SET NULL."),
            "tables": ["tbc_categories"],
        },
        {
            "icon": "🧩", "color": "gold", "title": "Tablas puente N:M",
            "text": (f"{len(junction)} tablas resuelven relaciones muchos a muchos: "
                     + ", ".join(junction) + "."),
            "tables": junction,
        },
        {
            "icon": "📊", "color": "purple", "title": "Volumen del respaldo",
            "text": (f"{stats['records']:,} registros en total. La tabla mas grande es "
                     f"{stats['largest_table']} con {stats['largest_rows']:,} filas."),
            "tables": [stats["largest_table"]],
        },
    ]
    if "vw_casos" in views:
        observations.insert(0, {
            "icon": "👁️", "color": "gold", "title": "Vista consolidada de los cinco casos",
            "text": (
                "db_test_doc.vw_casos reune en una sola consulta la corrida, el usuario, la orden, "
                "el pago, los productos, las cuotas, el reclamo, el reenvio, el reembolso, el cupon "
                "y el envio de los cinco casos de la Practica 04."
            ),
            "tables": [],
            "view": "vw_casos",
        })

    data = {
        "meta": meta,
        "stats": stats,
        "domains": domains,
        "tables": list(schema.values()),
        "views": view_details,
        "relationships": relationships,
        "observations": observations,
        "types": [
            {"key": k, "emoji": v[0], "label": v[1], "description": v[2], "count": type_counts[k]}
            for k, v in TYPE_INFO.items()
        ],
        "glossary": [
            {"term": t, "technical": tech, "icon": icon, "description": desc, "simple": simple}
            for t, tech, icon, desc, simple in GLOSSARY
        ],
        "layout": {"positions": positions, "canvas": canvas},
        "top_tables": [
            {"name": t["name"], "friendly": t["friendly"], "rows": t["row_count"]}
            for t in top_tables[:10]
        ],
        "objects": {
            "views": sorted(views),
            "triggers": sum(([dict(t, table=table) for t in v] for table, v in triggers.items()), []),
            "routines": [{"type": typ, "name": name} for typ, name in routines],
            "events": [
                {"name": n, "status": s, "interval": f"{iv} {f}" if iv else ""}
                for n, s, iv, f in events
            ],
        },
    }

    model = {
        "schema_version": 1,
        "diagram_type": "erd",
        "meta": {
            "title": f"{database} - Modelo Entidad-Relacion Extendido",
            "locale": "es",
            "output": "archify_nativo.html",
            "quality_profile": "extended",
            "database": documented,
            "restored_as": database,
            "student": meta["student"],
            "student_id": meta["student_id"],
            "engine": f"MySQL {server}",
            "generated_at": meta["generated_at"],
            "source": source_name,
        },
        "layout": {
            "mode": "lanes",
            "gapX": base.GAP_X,
            "gapY": base.GAP_Y,
            "entityW": base.CARD_W,
            "rowH": base.ROW_H,
            "canvas": canvas,
            "positions": positions,
        },
        "stats": stats,
        "entities": [
            {
                "id": t["name"],
                "label": t["name"],
                "sublabel": f"{t['row_count']:,} registros · {len(t['columns'])} columnas",
                "tag": t["domain"],
                "description": t["description"],
                "attributes": [
                    {
                        "name": c["name"], "type": c["type"],
                        "keys": [k for k, v in
                                 (("pk", c["is_pk"]), ("uk", c["is_unique"]), ("fk", c["is_fk"])) if v],
                        "references": c["reference"],
                    }
                    for c in t["columns"]
                ],
            }
            for t in schema.values()
        ],
        "relationships": relationships,
        "cards": observations,
        "views": [
            {
                "name": v["name"],
                "friendly": v["friendly"],
                "description": v["description"],
                "row_count": v["row_count"],
                "columns": len(v["columns"]),
                "base_tables": v["base_tables"],
                "definition": v["definition"],
            }
            for v in view_details
        ],
    }

    return data, model, schema


# ---------------------------------------------------------------------------
# Escritura
# ---------------------------------------------------------------------------

def write_outputs(data, model, database):
    os.makedirs(ARCHIFY, exist_ok=True)
    json_path = os.path.join(ARCHIFY, "diccionario_datos.json")
    model_path = os.path.join(ARCHIFY, "archify_modelo.json")
    html_path = os.path.join(ARCHIFY, "archify_nativo.html")

    with open(json_path, "w", encoding="utf-8") as fh:
        json.dump(data, fh, ensure_ascii=False, indent=2)
    with open(model_path, "w", encoding="utf-8") as fh:
        json.dump(model, fh, ensure_ascii=False, indent=2)

    template_path = os.path.join(ASSETS, "plantilla.html")
    css_path = os.path.join(ASSETS, "app.css")
    js_path = os.path.join(ASSETS, "app.js")
    for path in (template_path, css_path, js_path):
        if not os.path.exists(path):
            raise SystemExit(f"Falta el recurso {path}")

    with open(template_path, encoding="utf-8") as fh:
        template = fh.read()
    with open(css_path, encoding="utf-8") as fh:
        css = fh.read()
    with open(js_path, encoding="utf-8") as fh:
        js = fh.read()

    payload = json.dumps(data, ensure_ascii=False, separators=(",", ":")).replace("</", "<\\/")
    html_text = (template
                 .replace("@@DB@@", data["meta"]["database"])
                 .replace("/*__CSS__*/", css)
                 .replace("/*__JS__*/", js)
                 .replace("/*__DATA__*/", payload))
    with open(html_path, "w", encoding="utf-8") as fh:
        fh.write(html_text)

    return json_path, model_path, html_path


def main():
    ap = argparse.ArgumentParser(description="Genera el diccionario interactivo de db_test")
    ap.add_argument("--host", default=os.environ.get("MYSQL_HOST", "127.0.0.1"))
    ap.add_argument("--port", type=int, default=int(os.environ.get("MYSQL_PORT", "40107")))
    ap.add_argument("--user", default=os.environ.get("MYSQL_USER", "root"))
    ap.add_argument("--password", default=os.environ.get("MYSQL_PWD", ""))
    ap.add_argument("--database", default="db_test")
    ap.add_argument("--display-name", default=os.environ.get("DB_DISPLAY_NAME"),
                    help="Nombre que se muestra en la documentacion (por omision quita el sufijo _doc).")
    ap.add_argument("--source", default="docs/respaldos/db_test_20261112_06_final_completo.zip")
    args = ap.parse_args()

    try:
        conn = pymysql.connect(
            host=args.host, port=args.port, user=args.user, password=args.password,
            database=args.database, charset="utf8mb4", autocommit=True,
        )
    except Exception as exc:
        raise SystemExit(f"No se pudo conectar a MySQL: {exc}")

    print(f"Leyendo {args.database} en {args.host}:{args.port} ...")
    data, model, schema = build(conn, args.database, args.source, args.display_name)
    conn.close()

    json_path, model_path, html_path = write_outputs(data, model, args.database)
    s = data["stats"]
    print(f"OK  {s['tables']} tablas | {s['records']:,} registros | "
          f"{s['columns']} columnas | {s['relationships']} relaciones")
    print(f"    {json_path}")
    print(f"    {model_path}")
    print(f"    {html_path}")


if __name__ == "__main__":
    main()
