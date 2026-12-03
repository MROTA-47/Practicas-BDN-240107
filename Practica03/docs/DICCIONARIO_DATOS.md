# Diccionario de Datos — `db_test` (corregido)

**Generado:** 2026-12-03T11:49:20  
**Fuente:** sql21noche.sql (Samuel) + correcciones aplicadas según indicaciones del alumno  
**Nota:** Estructura y conteos extraídos del SQL corregido. Descripciones marcadas como Interpretación. Correcciones: tb_refunds=1, tbd_order_items=21 (se canceló 1), tb_user_addresses=7, tbd_address_components=49, tbd_users_wishlist_products=3, tb_payment_transactions=20 (doble de pagos: entrada/salida por baneo), tbd_products_users_providers=7000.

## Resumen

| Métrica | Valor |
|---|---:|
| Tablas | 25 |
| Registros | 44199 |
| Columnas | 227 |
| Relaciones (FK) | 40 |
| Llaves primarias | 25 |
| Llaves únicas | 6 |
| Tablas puente N:M | 4 |

## Correcciones aplicadas

- `tb_refunds`: **1** registro (se dejó solo 1).
- `tbd_order_items`: **21** registros (se canceló 1 ítem).
- `tb_user_addresses`: **7** registros.
- `tbd_address_components`: **49** registros (detalle por dirección: calle, número, colonia, ciudad, estado, CP, país).
- `tbd_users_wishlist_products`: **3** registros.
- `tb_payment_transactions`: **20** registros (doble de pagos: transacciones de entrada/salida por baneo/reverso).
- `tbd_products_users_providers`: **7000** registros (mínimo 7k).

## Tablas

| Tabla | Nombre | Filas | Columnas | PK | FKs | Dominio |
|---|---|---:|---:|---|---:|---|
| `tb_buyer_orders` | Órdenes de compra | 5 | 8 | ID | 1 | Comercio y órdenes |
| `tb_cancellations` | Cancelaciones | 2 | 11 | ID | 2 | Comercio y órdenes |
| `tb_carts` | Carritos | 5 | 5 | ID | 1 | Catálogo y productos |
| `tb_logs` | Bitácora | 4816 | 7 | ID | 0 | Auditoría |
| `tb_payment_methods` | Métodos de pago aplicados | 10 | 13 | ID | 3 | Pagos y logística |
| `tb_payment_transactions` | Transacciones de pago | 20 | 7 | ID | 1 | Pagos y logística |
| `tb_payments` | Pagos | 10 | 11 | ID | 1 | Pagos y logística |
| `tb_people` | Personas | 7501 | 12 | person_ID | 1 | Identidad y acceso |
| `tb_products` | Productos | 3390 | 9 | ID | 0 | Catálogo y productos |
| `tb_refunds` | Reembolsos | 1 | 15 | ID | 3 | Pagos y logística |
| `tb_returns` | Devoluciones | 1 | 14 | ID | 3 | Comercio y órdenes |
| `tb_shipments` | Envíos | 4 | 13 | ID | 2 | Pagos y logística |
| `tb_user_addresses` | Direcciones de usuario | 7 | 12 | ID | 1 | Identidad y acceso |
| `tb_users` | Usuarios | 5551 | 8 | id | 0 | Identidad y acceso |
| `tbc_categories` | Categorías | 100 | 7 | ID | 1 | Catálogo y productos |
| `tbc_payment_methods_types` | Tipos de método de pago | 5 | 6 | ID | 0 | Pagos y logística |
| `tbd_address_components` | Componentes de dirección | 49 | 8 | ID | 2 | Identidad y acceso |
| `tbd_cancellation_items` | Ítems cancelados | 2 | 9 | ID | 2 | Comercio y órdenes |
| `tbd_carts_items` | Ítems del carrito | 22 | 5 | cart_ID, provider_ID, product_ID | 3 | Catálogo y productos |
| `tbd_order_items` | Ítems de orden | 21 | 9 | ID | 3 | Comercio y órdenes |
| `tbd_products_categories` | Producto-Categoría | 15668 | 5 | product_ID, category_ID | 2 | Catálogo y productos |
| `tbd_products_users_providers` | Producto-Proveedor | 7000 | 7 | user_ID, product_ID | 2 | Catálogo y productos |
| `tbd_return_items` | Ítems de devolución | 1 | 10 | ID | 2 | Comercio y órdenes |
| `tbd_user_payment_methods` | Métodos de pago del usuario | 5 | 11 | ID | 2 | Pagos y logística |
| `tbd_users_wishlist_products` | Lista de deseos | 3 | 5 | user_ID, product_ID | 2 | Catálogo y productos |

## Detalle por tabla

### tb_buyer_orders — Órdenes de compra

Pedidos realizados por compradores; agrupa el total, estado y fechas de la orden.

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `ID` | `int unsigned NOT NULL AUTO_INCREMENT` | No | PK | `` | Campo ID de tb_buyer_orders. |
| `seller_ID` | `int NOT NULL` | No | FK | `` | Campo seller_ID de tb_buyer_orders. |
| `subtotal` | `decimal(12,2) NOT NULL DEFAULT '0.00'` | No |  | `'0.00'` | Campo subtotal de tb_buyer_orders. |
| `shipping_cost` | `decimal(12,2) NOT NULL DEFAULT '0.00'` | No |  | `'0.00'` | Campo shipping_cost de tb_buyer_orders. |
| `fulfillment_status` | `enum('Pending','Accepted','Preparing','Sent','Delivered','Canceled','Returned') NOT NULL DEFAULT 'Pending'` | No |  | `'Pending'` | Campo fulfillment_status de tb_buyer_orders. |
| `status` | `bit(1) NOT NULL DEFAULT b'1'` | No |  | `b'1'` | Campo status de tb_buyer_orders. |
| `creation_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No |  | `CURRENT_TIMESTAMP` | Campo creation_date de tb_buyer_orders. |
| `last_update` | `datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP` | Sí |  | `NULL` | Campo last_update de tb_buyer_orders. |

### tb_cancellations — Cancelaciones

Solicitudes de cancelación total o parcial de órdenes, con motivo y resolución.

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `ID` | `int unsigned NOT NULL AUTO_INCREMENT` | No | PK | `` | Campo ID de tb_cancellations. |
| `buyer_order_ID` | `int unsigned NOT NULL` | No | FK | `` | Campo buyer_order_ID de tb_cancellations. |
| `user_ID` | `int NOT NULL` | No | FK | `` | Campo user_ID de tb_cancellations. |
| `cancellation_reason` | `varchar(500) NOT NULL` | No |  | `` | Campo cancellation_reason de tb_cancellations. |
| `cancellation_status` | `enum('Requested','Approved','Rejected','Completed') NOT NULL DEFAULT 'Requested'` | No |  | `'Requested'` | Campo cancellation_status de tb_cancellations. |
| `requested_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No |  | `CURRENT_TIMESTAMP` | Campo requested_date de tb_cancellations. |
| `resolved_date` | `datetime DEFAULT NULL` | Sí |  | `NULL` | Campo resolved_date de tb_cancellations. |
| `resolution_notes` | `text` | Sí |  | `` | Campo resolution_notes de tb_cancellations. |
| `status` | `bit(1) NOT NULL DEFAULT b'1'` | No |  | `b'1'` | Campo status de tb_cancellations. |
| `creation_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No |  | `CURRENT_TIMESTAMP` | Campo creation_date de tb_cancellations. |
| `last_update` | `datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP` | Sí |  | `NULL` | Campo last_update de tb_cancellations. |

### tb_carts — Carritos

Carrito de compra activo de cada usuario.

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `ID` | `int unsigned NOT NULL AUTO_INCREMENT` | No | PK | `` | Campo ID de tb_carts. |
| `user_ID` | `int NOT NULL` | No | FK/UK | `` | Campo user_ID de tb_carts. |
| `status` | `bit(1) DEFAULT b'1'` | Sí |  | `b'1'` | Campo status de tb_carts. |
| `creation_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No |  | `CURRENT_TIMESTAMP` | Campo creation_date de tb_carts. |
| `last_update` | `datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP` | Sí |  | `NULL` | Campo last_update de tb_carts. |

### tb_logs — Bitácora

Registro de auditoría de operaciones realizadas en las tablas del sistema.

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `ID` | `int NOT NULL AUTO_INCREMENT` | No | PK | `` | Campo ID de tb_logs. |
| `table_name` | `varchar(80) NOT NULL` | No |  | `` | Campo table_name de tb_logs. |
| `table_operation` | `enum('Create','Read','Update','Delete') DEFAULT NULL` | Sí |  | `NULL` | Campo table_operation de tb_logs. |
| `db_user` | `varchar(80) NOT NULL` | No |  | `` | Campo db_user de tb_logs. |
| `operation_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No |  | `CURRENT_TIMESTAMP` | Campo operation_date de tb_logs. |
| `operation_status` | `bit(1) DEFAULT b'1'` | Sí |  | `b'1'` | Campo operation_status de tb_logs. |
| `table_description` | `text` | Sí |  | `` | Campo table_description de tb_logs. |

### tb_payment_methods — Métodos de pago aplicados

Métodos de pago usados en cada orden (tarjeta, SPEI, cupón, etc.).

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `ID` | `int unsigned NOT NULL AUTO_INCREMENT` | No | PK | `` | Campo ID de tb_payment_methods. |
| `buyer_order_ID` | `int unsigned NOT NULL` | No | FK | `` | Campo buyer_order_ID de tb_payment_methods. |
| `user_ID` | `int NOT NULL` | No | FK | `` | Campo user_ID de tb_payment_methods. |
| `payment_method_type_ID` | `int unsigned NOT NULL` | No | FK | `` | Campo payment_method_type_ID de tb_payment_methods. |
| `payment_reference` | `varchar(150) DEFAULT NULL` | Sí |  | `NULL` | Campo payment_reference de tb_payment_methods. |
| `amount` | `decimal(12,2) NOT NULL DEFAULT '0.00'` | No |  | `'0.00'` | Campo amount de tb_payment_methods. |
| `currency` | `char(3) NOT NULL DEFAULT 'MXN'` | No |  | `'MXN'` | Campo currency de tb_payment_methods. |
| `payment_status` | `enum('Pending','Authorized','Paid','Failed','Refunded','Canceled') NOT NULL DEFAULT 'Pending'` | No |  | `'Pending'` | Campo payment_status de tb_payment_methods. |
| `payment_date` | `datetime DEFAULT NULL` | Sí |  | `NULL` | Campo payment_date de tb_payment_methods. |
| `notes` | `text` | Sí |  | `` | Campo notes de tb_payment_methods. |
| `status` | `bit(1) NOT NULL DEFAULT b'1'` | No |  | `b'1'` | Campo status de tb_payment_methods. |
| `creation_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No |  | `CURRENT_TIMESTAMP` | Campo creation_date de tb_payment_methods. |
| `last_update` | `datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP` | Sí |  | `NULL` | Campo last_update de tb_payment_methods. |

### tb_payment_transactions — Transacciones de pago

Movimientos de entrada/salida/autorización/liquidación asociados a pagos; incluye entrada y salida por baneo/reverso.

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `ID` | `int unsigned NOT NULL AUTO_INCREMENT` | No | PK | `` | Campo ID de tb_payment_transactions. |
| `payment_ID` | `int unsigned NOT NULL` | No | FK | `` | Campo payment_ID de tb_payment_transactions. |
| `event_type` | `enum('Authorization','Capture','Void','Refund','Chargeback','Notification','Failed') NOT NULL DEFAULT 'Authorization'` | No |  | `'Authorization'` | Campo event_type de tb_payment_transactions. |
| `amount` | `decimal(12,2) NOT NULL DEFAULT '0.00'` | No |  | `'0.00'` | Campo amount de tb_payment_transactions. |
| `event_reference` | `varchar(150) DEFAULT NULL` | Sí |  | `NULL` | Campo event_reference de tb_payment_transactions. |
| `remarks` | `text` | Sí |  | `` | Campo remarks de tb_payment_transactions. |
| `creation_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No |  | `CURRENT_TIMESTAMP` | Campo creation_date de tb_payment_transactions. |

### tb_payments — Pagos

Pagos registrados por orden, con proveedor, referencia y estado.

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `ID` | `int unsigned NOT NULL AUTO_INCREMENT` | No | PK | `` | Campo ID de tb_payments. |
| `buyer_order_ID` | `int unsigned NOT NULL` | No | FK | `` | Campo buyer_order_ID de tb_payments. |
| `amount` | `decimal(12,2) NOT NULL DEFAULT '0.00'` | No |  | `'0.00'` | Campo amount de tb_payments. |
| `currency` | `char(3) NOT NULL DEFAULT 'MXN'` | No |  | `'MXN'` | Campo currency de tb_payments. |
| `payment_method` | `enum('Card','Transfer','Cash','Wallet','PayPal','Other') NOT NULL DEFAULT 'Card'` | No |  | `'Card'` | Campo payment_method de tb_payments. |
| `provider` | `varchar(50) DEFAULT NULL` | Sí |  | `NULL` | Campo provider de tb_payments. |
| `provider_reference` | `varchar(150) DEFAULT NULL` | Sí |  | `NULL` | Campo provider_reference de tb_payments. |
| `payment_status` | `enum('Pending','Authorized','Paid','Failed','Refunded','Canceled') NOT NULL DEFAULT 'Pending'` | No |  | `'Pending'` | Campo payment_status de tb_payments. |
| `creation_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No |  | `CURRENT_TIMESTAMP` | Campo creation_date de tb_payments. |
| `paid_date` | `datetime DEFAULT NULL` | Sí |  | `NULL` | Campo paid_date de tb_payments. |
| `last_update` | `datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP` | Sí |  | `NULL` | Campo last_update de tb_payments. |

### tb_people — Personas

Datos personales asociados a usuarios.

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `person_ID` | `bigint unsigned NOT NULL AUTO_INCREMENT` | No | PK | `` | Campo person_ID de tb_people. |
| `user_ID` | `int NOT NULL` | No | FK | `` | Campo user_ID de tb_people. |
| `courtesy_title` | `varchar(50) DEFAULT NULL` | Sí |  | `NULL` | Campo courtesy_title de tb_people. |
| `given_names` | `varchar(150) NOT NULL` | No |  | `` | Campo given_names de tb_people. |
| `family_names` | `varchar(150) NOT NULL` | No |  | `` | Campo family_names de tb_people. |
| `birth_date` | `date DEFAULT NULL` | Sí |  | `NULL` | Campo birth_date de tb_people. |
| `gender` | `enum('Hombre','Mujer','Prefiero no decirlo','M','F','Other','Masculino','Femenino','Otro','No especificado') DEFAULT NULL` | Sí |  | `NULL` | Campo gender de tb_people. |
| `country_code` | `char(2) DEFAULT 'MX'` | Sí |  | `'MX'` | Campo country_code de tb_people. |
| `phone` | `varchar(25) DEFAULT NULL` | Sí |  | `NULL` | Campo phone de tb_people. |
| `status` | `bit(1) NOT NULL DEFAULT b'1'` | No |  | `b'1'` | Campo status de tb_people. |
| `creation_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No |  | `CURRENT_TIMESTAMP` | Campo creation_date de tb_people. |
| `last_update` | `datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP` | Sí |  | `NULL` | Campo last_update de tb_people. |

### tb_products — Productos

Catálogo de productos con SKU, nombre, descripción y stock.

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `ID` | `int unsigned NOT NULL AUTO_INCREMENT` | No | PK | `` | Campo ID de tb_products. |
| `SKU` | `varchar(50) NOT NULL` | No | UK | `` | Campo SKU de tb_products. |
| `name` | `varchar(250) NOT NULL` | No |  | `` | Campo name de tb_products. |
| `description` | `text` | Sí |  | `` | Campo description de tb_products. |
| `current_price` | `decimal(10,2) NOT NULL DEFAULT '0.00'` | No |  | `'0.00'` | Campo current_price de tb_products. |
| `current_stock` | `int unsigned NOT NULL DEFAULT '0'` | No |  | `'0'` | Campo current_stock de tb_products. |
| `status` | `bit(1) DEFAULT b'1'` | Sí |  | `b'1'` | Campo status de tb_products. |
| `creation_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No |  | `CURRENT_TIMESTAMP` | Campo creation_date de tb_products. |
| `last_update` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | No |  | `CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | Campo last_update de tb_products. |

### tb_refunds — Reembolsos

Reembolsos procesados por pago/cancelación/devolución.

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `ID` | `int unsigned NOT NULL AUTO_INCREMENT` | No | PK | `` | Campo ID de tb_refunds. |
| `payment_ID` | `int unsigned NOT NULL` | No | FK | `` | Campo payment_ID de tb_refunds. |
| `cancellation_ID` | `int unsigned DEFAULT NULL` | Sí | FK | `NULL` | Campo cancellation_ID de tb_refunds. |
| `return_ID` | `int unsigned DEFAULT NULL` | Sí | FK | `NULL` | Campo return_ID de tb_refunds. |
| `amount` | `decimal(12,2) NOT NULL DEFAULT '0.00'` | No |  | `'0.00'` | Campo amount de tb_refunds. |
| `currency` | `char(3) NOT NULL DEFAULT 'MXN'` | No |  | `'MXN'` | Campo currency de tb_refunds. |
| `refund_reason` | `varchar(500) DEFAULT NULL` | Sí |  | `NULL` | Campo refund_reason de tb_refunds. |
| `refund_status` | `enum('Pending','Processed','Failed','Canceled','Completed') NOT NULL DEFAULT 'Pending'` | No |  | `'Pending'` | Campo refund_status de tb_refunds. |
| `provider_reference` | `varchar(150) DEFAULT NULL` | Sí |  | `NULL` | Campo provider_reference de tb_refunds. |
| `requested_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No |  | `CURRENT_TIMESTAMP` | Campo requested_date de tb_refunds. |
| `processed_date` | `datetime DEFAULT NULL` | Sí |  | `NULL` | Campo processed_date de tb_refunds. |
| `resolution_notes` | `text` | Sí |  | `` | Campo resolution_notes de tb_refunds. |
| `status` | `bit(1) NOT NULL DEFAULT b'1'` | No |  | `b'1'` | Campo status de tb_refunds. |
| `creation_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No |  | `CURRENT_TIMESTAMP` | Campo creation_date de tb_refunds. |
| `last_update` | `datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP` | Sí |  | `NULL` | Campo last_update de tb_refunds. |

### tb_returns — Devoluciones

Solicitudes de devolución/reclamo de productos.

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `ID` | `int unsigned NOT NULL AUTO_INCREMENT` | No | PK | `` | Campo ID de tb_returns. |
| `buyer_order_ID` | `int unsigned NOT NULL` | No | FK | `` | Campo buyer_order_ID de tb_returns. |
| `order_item_ID` | `int unsigned DEFAULT NULL` | Sí | FK | `NULL` | Campo order_item_ID de tb_returns. |
| `user_ID` | `int NOT NULL` | No | FK | `` | Campo user_ID de tb_returns. |
| `quantity` | `int NOT NULL DEFAULT '1'` | No |  | `'1'` | Campo quantity de tb_returns. |
| `return_reason` | `varchar(500) NOT NULL` | No |  | `` | Campo return_reason de tb_returns. |
| `return_status` | `enum('Requested','Approved','Received','Rejected','Refunded','Completed') NOT NULL DEFAULT 'Requested'` | No |  | `'Requested'` | Campo return_status de tb_returns. |
| `requested_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No |  | `CURRENT_TIMESTAMP` | Campo requested_date de tb_returns. |
| `received_date` | `datetime DEFAULT NULL` | Sí |  | `NULL` | Campo received_date de tb_returns. |
| `resolved_date` | `datetime DEFAULT NULL` | Sí |  | `NULL` | Campo resolved_date de tb_returns. |
| `resolution_notes` | `text` | Sí |  | `` | Campo resolution_notes de tb_returns. |
| `status` | `bit(1) NOT NULL DEFAULT b'1'` | No |  | `b'1'` | Campo status de tb_returns. |
| `creation_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No |  | `CURRENT_TIMESTAMP` | Campo creation_date de tb_returns. |
| `last_update` | `datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP` | Sí |  | `NULL` | Campo last_update de tb_returns. |

### tb_shipments — Envíos

Envíos de órdenes con transportista, guía y fechas.

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `ID` | `int unsigned NOT NULL AUTO_INCREMENT` | No | PK | `` | Campo ID de tb_shipments. |
| `buyer_order_ID` | `int unsigned NOT NULL` | No | FK | `` | Campo buyer_order_ID de tb_shipments. |
| `address_ID` | `bigint unsigned NOT NULL` | No | FK | `` | Campo address_ID de tb_shipments. |
| `carrier` | `varchar(100) DEFAULT NULL` | Sí |  | `NULL` | Campo carrier de tb_shipments. |
| `tracking_number` | `varchar(150) DEFAULT NULL` | Sí |  | `NULL` | Campo tracking_number de tb_shipments. |
| `shipping_cost` | `decimal(12,2) NOT NULL DEFAULT '0.00'` | No |  | `'0.00'` | Campo shipping_cost de tb_shipments. |
| `shipment_status` | `enum('Pending','Preparing','Shipped','In_Transit','Delivered','Returned','Canceled') NOT NULL DEFAULT 'Pending'` | No |  | `'Pending'` | Campo shipment_status de tb_shipments. |
| `shipped_date` | `datetime DEFAULT NULL` | Sí |  | `NULL` | Campo shipped_date de tb_shipments. |
| `estimated_delivery_date` | `datetime DEFAULT NULL` | Sí |  | `NULL` | Campo estimated_delivery_date de tb_shipments. |
| `delivered_date` | `datetime DEFAULT NULL` | Sí |  | `NULL` | Campo delivered_date de tb_shipments. |
| `status` | `bit(1) NOT NULL DEFAULT b'1'` | No |  | `b'1'` | Campo status de tb_shipments. |
| `creation_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No |  | `CURRENT_TIMESTAMP` | Campo creation_date de tb_shipments. |
| `last_update` | `datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP` | Sí |  | `NULL` | Campo last_update de tb_shipments. |

### tb_user_addresses — Direcciones de usuario

Direcciones registradas por usuarios.

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `ID` | `bigint unsigned NOT NULL AUTO_INCREMENT` | No | PK | `` | Campo ID de tb_user_addresses. |
| `user_ID` | `int NOT NULL` | No | FK | `` | Campo user_ID de tb_user_addresses. |
| `address_label` | `varchar(100) DEFAULT NULL` | Sí |  | `NULL` | Campo address_label de tb_user_addresses. |
| `recipient_name` | `varchar(150) DEFAULT NULL` | Sí |  | `NULL` | Campo recipient_name de tb_user_addresses. |
| `recipient_phone` | `varchar(25) DEFAULT NULL` | Sí |  | `NULL` | Campo recipient_phone de tb_user_addresses. |
| `delivery_instructions` | `varchar(500) DEFAULT NULL` | Sí |  | `NULL` | Campo delivery_instructions de tb_user_addresses. |
| `latitude` | `decimal(10,7) DEFAULT NULL` | Sí |  | `NULL` | Campo latitude de tb_user_addresses. |
| `longitude` | `decimal(10,7) DEFAULT NULL` | Sí |  | `NULL` | Campo longitude de tb_user_addresses. |
| `is_default` | `bit(1) NOT NULL DEFAULT b'0'` | No |  | `b'0'` | Campo is_default de tb_user_addresses. |
| `status` | `bit(1) NOT NULL DEFAULT b'1'` | No |  | `b'1'` | Campo status de tb_user_addresses. |
| `creation_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No |  | `CURRENT_TIMESTAMP` | Campo creation_date de tb_user_addresses. |
| `last_update` | `datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP` | Sí |  | `NULL` | Campo last_update de tb_user_addresses. |

### tb_users — Usuarios

Cuentas de acceso al sistema.

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `id` | `int NOT NULL AUTO_INCREMENT` | No | PK | `` | Campo id de tb_users. |
| `email` | `varchar(100) NOT NULL` | No | UK | `` | Campo email de tb_users. |
| `nick` | `varchar(50) NOT NULL` | No | UK | `` | Campo nick de tb_users. |
| `password` | `varchar(255) NOT NULL` | No |  | `` | Campo password de tb_users. |
| `creation_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No |  | `CURRENT_TIMESTAMP` | Campo creation_date de tb_users. |
| `last_update` | `datetime DEFAULT NULL` | Sí |  | `NULL` | Campo last_update de tb_users. |
| `last_login` | `datetime DEFAULT NULL` | Sí |  | `NULL` | Campo last_login de tb_users. |
| `status` | `bit(1) DEFAULT b'1'` | Sí |  | `b'1'` | Campo status de tb_users. |

### tbc_categories — Categorías

Catálogo jerárquico de categorías de productos.

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `ID` | `int unsigned NOT NULL AUTO_INCREMENT` | No | PK | `` | Campo ID de tbc_categories. |
| `name` | `varchar(120) NOT NULL` | No | UK | `` | Campo name de tbc_categories. |
| `description` | `text` | Sí |  | `` | Campo description de tbc_categories. |
| `sup_id_category` | `int unsigned DEFAULT NULL` | Sí | FK | `NULL` | Campo sup_id_category de tbc_categories. |
| `status` | `bit(1) NOT NULL DEFAULT b'1'` | No |  | `b'1'` | Campo status de tbc_categories. |
| `creation_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No |  | `CURRENT_TIMESTAMP` | Campo creation_date de tbc_categories. |
| `last_update` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | No |  | `CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | Campo last_update de tbc_categories. |

### tbc_payment_methods_types — Tipos de método de pago

Catálogo de tipos de método de pago disponibles.

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `ID` | `int unsigned NOT NULL AUTO_INCREMENT` | No | PK | `` | Campo ID de tbc_payment_methods_types. |
| `code` | `varchar(30) NOT NULL` | No | UK | `` | Campo code de tbc_payment_methods_types. |
| `description` | `text` | Sí |  | `` | Campo description de tbc_payment_methods_types. |
| `status` | `bit(1) NOT NULL DEFAULT b'1'` | No |  | `b'1'` | Campo status de tbc_payment_methods_types. |
| `creation_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No |  | `CURRENT_TIMESTAMP` | Campo creation_date de tbc_payment_methods_types. |
| `last_update` | `datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP` | Sí |  | `NULL` | Campo last_update de tbc_payment_methods_types. |

### tbd_address_components — Componentes de dirección

Detalle desglosado de la dirección (calle, número, colonia, ciudad, estado, CP, país, etc.).

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `ID` | `bigint unsigned NOT NULL AUTO_INCREMENT` | No | PK | `` | Campo ID de tbd_address_components. |
| `address_ID` | `bigint unsigned NOT NULL` | No | FK | `` | Campo address_ID de tbd_address_components. |
| `value` | `varchar(255) NOT NULL` | No |  | `` | Campo value de tbd_address_components. |
| `component_type` | `varchar(50) NOT NULL` | No |  | `` | Campo component_type de tbd_address_components. |
| `status` | `bit(1) NOT NULL DEFAULT b'1'` | No |  | `b'1'` | Campo status de tbd_address_components. |
| `address_sup_id` | `bigint unsigned DEFAULT NULL` | Sí | FK | `NULL` | Campo address_sup_id de tbd_address_components. |
| `creation_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No |  | `CURRENT_TIMESTAMP` | Campo creation_date de tbd_address_components. |
| `last_update` | `datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP` | Sí |  | `NULL` | Campo last_update de tbd_address_components. |

### tbd_cancellation_items — Ítems cancelados

Detalle de partidas canceladas dentro de una cancelación.

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `ID` | `int unsigned NOT NULL AUTO_INCREMENT` | No | PK | `` | Campo ID de tbd_cancellation_items. |
| `cancellation_ID` | `int unsigned NOT NULL` | No | FK | `` | Campo cancellation_ID de tbd_cancellation_items. |
| `order_item_ID` | `int unsigned NOT NULL` | No | FK | `` | Campo order_item_ID de tbd_cancellation_items. |
| `quantity` | `int NOT NULL DEFAULT '1'` | No |  | `'1'` | Campo quantity de tbd_cancellation_items. |
| `unit_amount` | `decimal(12,2) NOT NULL DEFAULT '0.00'` | No |  | `'0.00'` | Campo unit_amount de tbd_cancellation_items. |
| `item_reason` | `varchar(500) DEFAULT NULL` | Sí |  | `NULL` | Campo item_reason de tbd_cancellation_items. |
| `status` | `bit(1) NOT NULL DEFAULT b'1'` | No |  | `b'1'` | Campo status de tbd_cancellation_items. |
| `creation_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No |  | `CURRENT_TIMESTAMP` | Campo creation_date de tbd_cancellation_items. |
| `last_update` | `datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP` | Sí |  | `NULL` | Campo last_update de tbd_cancellation_items. |

### tbd_carts_items — Ítems del carrito

Productos agregados al carrito por usuario/proveedor.

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `cart_ID` | `int unsigned NOT NULL` | No | PK/FK | `` | Campo cart_ID de tbd_carts_items. |
| `provider_ID` | `int NOT NULL` | No | PK/FK | `` | Campo provider_ID de tbd_carts_items. |
| `product_ID` | `int unsigned NOT NULL` | No | PK/FK | `` | Campo product_ID de tbd_carts_items. |
| `quantity` | `int NOT NULL DEFAULT '1'` | No |  | `'1'` | Campo quantity de tbd_carts_items. |
| `creation_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No |  | `CURRENT_TIMESTAMP` | Campo creation_date de tbd_carts_items. |

### tbd_order_items — Ítems de orden

Detalle de productos comprados en cada orden.

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `ID` | `int unsigned NOT NULL AUTO_INCREMENT` | No | PK | `` | Campo ID de tbd_order_items. |
| `seller_order_ID` | `int unsigned NOT NULL` | No | FK | `` | Campo seller_order_ID de tbd_order_items. |
| `product_ID` | `int unsigned NOT NULL` | No | FK | `` | Campo product_ID de tbd_order_items. |
| `provider_ID` | `int NOT NULL` | No | FK | `` | Campo provider_ID de tbd_order_items. |
| `product_name` | `varchar(255) NOT NULL` | No |  | `` | Campo product_name de tbd_order_items. |
| `quantity` | `int NOT NULL DEFAULT '1'` | No |  | `'1'` | Campo quantity de tbd_order_items. |
| `unit_price` | `decimal(12,2) NOT NULL DEFAULT '0.00'` | No |  | `'0.00'` | Campo unit_price de tbd_order_items. |
| `subtotal` | `decimal(12,2) NOT NULL DEFAULT '0.00'` | No |  | `'0.00'` | Campo subtotal de tbd_order_items. |
| `creation_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No |  | `CURRENT_TIMESTAMP` | Campo creation_date de tbd_order_items. |

### tbd_products_categories — Producto-Categoría

Relación N:M entre productos y categorías.

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `product_ID` | `int unsigned NOT NULL` | No | PK/FK | `` | Campo product_ID de tbd_products_categories. |
| `category_ID` | `int unsigned NOT NULL` | No | PK/FK | `` | Campo category_ID de tbd_products_categories. |
| `status` | `bit(1) DEFAULT b'1'` | Sí |  | `b'1'` | Campo status de tbd_products_categories. |
| `creation_date` | `datetime DEFAULT CURRENT_TIMESTAMP` | Sí |  | `CURRENT_TIMESTAMP` | Campo creation_date de tbd_products_categories. |
| `last_update` | `datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | Sí |  | `CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP` | Campo last_update de tbd_products_categories. |

### tbd_products_users_providers — Producto-Proveedor

Relación N:M entre productos y usuarios proveedores/vendedores.

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `user_ID` | `int NOT NULL` | No | PK/FK | `` | Campo user_ID de tbd_products_users_providers. |
| `product_ID` | `int unsigned NOT NULL` | No | PK/FK | `` | Campo product_ID de tbd_products_users_providers. |
| `type_ownership` | `enum('Owner','Provider','Distributor','Reseller','Manufacturer','Vendedor','Proveedor') NOT NULL DEFAULT 'Provider'` | No |  | `'Provider'` | Campo type_ownership de tbd_products_users_providers. |
| `status` | `bit(1) NOT NULL DEFAULT b'1'` | No |  | `b'1'` | Campo status de tbd_products_users_providers. |
| `avalaible_date` | `datetime DEFAULT CURRENT_TIMESTAMP` | Sí |  | `CURRENT_TIMESTAMP` | Campo avalaible_date de tbd_products_users_providers. |
| `creation_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No |  | `CURRENT_TIMESTAMP` | Campo creation_date de tbd_products_users_providers. |
| `last_update` | `datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP` | Sí |  | `NULL` | Campo last_update de tbd_products_users_providers. |

### tbd_return_items — Ítems de devolución

Detalle de productos incluidos en una devolución.

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `ID` | `int unsigned NOT NULL AUTO_INCREMENT` | No | PK | `` | Campo ID de tbd_return_items. |
| `return_ID` | `int unsigned NOT NULL` | No | FK | `` | Campo return_ID de tbd_return_items. |
| `order_item_ID` | `int unsigned NOT NULL` | No | FK | `` | Campo order_item_ID de tbd_return_items. |
| `quantity` | `int NOT NULL DEFAULT '1'` | No |  | `'1'` | Campo quantity de tbd_return_items. |
| `unit_amount` | `decimal(12,2) NOT NULL DEFAULT '0.00'` | No |  | `'0.00'` | Campo unit_amount de tbd_return_items. |
| `item_reason` | `varchar(500) DEFAULT NULL` | Sí |  | `NULL` | Campo item_reason de tbd_return_items. |
| `item_condition` | `enum('New','Opened','Damaged','Defective','Used') NOT NULL DEFAULT 'Opened'` | No |  | `'Opened'` | Campo item_condition de tbd_return_items. |
| `status` | `bit(1) NOT NULL DEFAULT b'1'` | No |  | `b'1'` | Campo status de tbd_return_items. |
| `creation_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No |  | `CURRENT_TIMESTAMP` | Campo creation_date de tbd_return_items. |
| `last_update` | `datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP` | Sí |  | `NULL` | Campo last_update de tbd_return_items. |

### tbd_user_payment_methods — Métodos de pago del usuario

Métodos de pago guardados por el usuario.

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `ID` | `bigint unsigned NOT NULL AUTO_INCREMENT` | No | PK | `` | Campo ID de tbd_user_payment_methods. |
| `user_ID` | `int NOT NULL` | No | FK | `` | Campo user_ID de tbd_user_payment_methods. |
| `payment_method_type_ID` | `int unsigned NOT NULL` | No | FK | `` | Campo payment_method_type_ID de tbd_user_payment_methods. |
| `provider` | `varchar(50) DEFAULT NULL` | Sí |  | `NULL` | Campo provider de tbd_user_payment_methods. |
| `provider_method_ref` | `varchar(255) DEFAULT NULL` | Sí |  | `NULL` | Campo provider_method_ref de tbd_user_payment_methods. |
| `label` | `varchar(100) DEFAULT NULL` | Sí |  | `NULL` | Campo label de tbd_user_payment_methods. |
| `last_four` | `char(4) DEFAULT NULL` | Sí |  | `NULL` | Campo last_four de tbd_user_payment_methods. |
| `is_default` | `tinyint(1) NOT NULL DEFAULT '0'` | No |  | `'0'` | Campo is_default de tbd_user_payment_methods. |
| `status` | `bit(1) NOT NULL DEFAULT b'1'` | No |  | `b'1'` | Campo status de tbd_user_payment_methods. |
| `creation_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No |  | `CURRENT_TIMESTAMP` | Campo creation_date de tbd_user_payment_methods. |
| `last_update` | `datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP` | Sí |  | `NULL` | Campo last_update de tbd_user_payment_methods. |

### tbd_users_wishlist_products — Lista de deseos

Productos guardados en wishlist por usuario.

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `user_ID` | `int NOT NULL` | No | PK/FK | `` | Campo user_ID de tbd_users_wishlist_products. |
| `product_ID` | `int unsigned NOT NULL` | No | PK/FK | `` | Campo product_ID de tbd_users_wishlist_products. |
| `status` | `bit(1) NOT NULL DEFAULT b'1'` | No |  | `b'1'` | Campo status de tbd_users_wishlist_products. |
| `creation_date` | `datetime NOT NULL DEFAULT CURRENT_TIMESTAMP` | No |  | `CURRENT_TIMESTAMP` | Campo creation_date de tbd_users_wishlist_products. |
| `last_update` | `datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP` | Sí |  | `NULL` | Campo last_update de tbd_users_wishlist_products. |
