# Diccionario de Datos — `db_test`

**Práctica 03 · Manipulación de Datos, Relaciones, Procedimientos, Funciones y Eventos en Conexiones Remotas**

| Dato | Valor |
|---|---|
| Alumno | Rene David Cabrera Gonzalez |
| Matrícula | 240107 |
| Motor | MySQL 8.0.36 |
| Instancia | `127.0.0.1:40107` |
| Base de datos | `db_test` |
| Generado | 12/11/2026 12:36 |

Documento generado automáticamente desde `information_schema` con `tools/generar_documentacion.py`. Refleja la estructura **real** de la base implementada.

## 1. Resumen estructural

| Métrica | Valor |
|---|---:|
| Tablas operativas + bitácora | 25 |
| Triggers de auditoría | 72 |
| Vistas (24 trazabilidad + 1 productos por categoría) | 25 |
| Procedimientos almacenados | 7 |
| Funciones auxiliares | 18 |
| Eventos programados | 2 |
| Llaves foráneas | 32 |
| Roles del sistema | 7 |
| Usuarios totales | 7,508 |
| Usuarios simulados (3 tests) | 7,500 |
| Productos | 7,000 |
| Productos descontinuados (status = b'0') | 538 |
| Registros de auditoría | 51,107 |
| Categorías y subcategorías | 100 |

## 2. Inventario de tablas

| # | Tabla | Descripción | Registros | Columnas | PK | FK | Triggers | Vista de trazabilidad |
|---:|---|---|---:|---:|---|---:|---:|---|
| 1 | `tb_addresses` | Direcciones de envío y facturación registradas por los usuarios. | 1,875 | 12 | `ID` | 2 | 3 | `vw_trazabilidad_tb_addresses` |
| 2 | `tb_carriers` | Paqueterías que trasladan los envíos a domicilio. | 5 | 6 | `ID` | 0 | 3 | `vw_trazabilidad_tb_carriers` |
| 3 | `tb_carts` | Carritos de compra; cada usuario posee como máximo uno activo. | 400 | 5 | `ID` | 1 | 3 | `vw_trazabilidad_tb_carts` |
| 4 | `tb_countries` | Catálogo de países con su región geográfica. | 30 | 6 | `ID` | 0 | 3 | `vw_trazabilidad_tb_countries` |
| 5 | `tb_coupons` | Cupones de descuento aplicables al total de una orden. | 8 | 11 | `ID` | 0 | 3 | `vw_trazabilidad_tb_coupons` |
| 6 | `tb_inventory` | Existencias de cada producto por almacén, con stock reservado y punto de reorden. | 7,000 | 7 | `ID` | 2 | 3 | `vw_trazabilidad_tb_inventory` |
| 7 | `tb_logs` | Bitácora central de auditoría. Almacena las operaciones realizadas por los 72 triggers. | 51,107 | 8 | `ID` | 0 | 0 | — |
| 8 | `tb_orders` | Órdenes de compra generadas por los usuarios. | 400 | 12 | `ID` | 3 | 3 | `vw_trazabilidad_tb_orders` |
| 9 | `tb_payments` | Pago asociado a cada orden (relación 1:1). | 240 | 8 | `ID` | 1 | 3 | `vw_trazabilidad_tb_payments` |
| 10 | `tb_people` | Datos personales del usuario (relación 1:1 con tb_users). | 7,508 | 11 | `ID` | 2 | 3 | `vw_trazabilidad_tb_people` |
| 11 | `tb_products` | Catálogo de productos publicados por los vendedores remotos. | 7,000 | 10 | `ID` | 1 | 3 | `vw_trazabilidad_tb_products` |
| 12 | `tb_reviews` | Reseñas y calificaciones de productos escritas por los usuarios. | 134 | 7 | `ID` | 2 | 3 | `vw_trazabilidad_tb_reviews` |
| 13 | `tb_roles` | Catálogo de los siete roles del sistema. | 7 | 5 | `ID` | 0 | 3 | `vw_trazabilidad_tb_roles` |
| 14 | `tb_shipments` | Envíos y guías de rastreo asociados a las órdenes pagadas. | 151 | 9 | `ID` | 3 | 3 | `vw_trazabilidad_tb_shipments` |
| 15 | `tb_suppliers` | Proveedores que abastecen el catálogo de productos. | 20 | 8 | `ID` | 1 | 3 | `vw_trazabilidad_tb_suppliers` |
| 16 | `tb_transactions` | Transacciones procesadas por la pasarela de pagos. | 240 | 8 | `ID` | 1 | 3 | `vw_trazabilidad_tb_transactions` |
| 17 | `tb_users` | Cuentas de acceso al sistema (credenciales y estado). | 7,508 | 8 | `ID` | 0 | 3 | `vw_trazabilidad_tb_users` |
| 18 | `tb_warehouses` | Almacenes físicos donde se resguarda el inventario. | 5 | 6 | `ID` | 0 | 3 | `vw_trazabilidad_tb_warehouses` |
| 19 | `tbc_categories` | Categorías y subcategorías del catálogo; jerarquía por autorreferencia. | 100 | 7 | `ID` | 1 | 3 | `vw_trazabilidad_tbc_categories` |
| 20 | `tbd_carts_products` | Detalle N:M de productos agregados a cada carrito. | 799 | 6 | `cart_ID, product_ID` | 2 | 3 | `vw_trazabilidad_tbd_carts_products` |
| 21 | `tbd_orders_products` | Detalle N:M de productos incluidos en cada orden. | 799 | 6 | `order_ID, product_ID` | 2 | 3 | `vw_trazabilidad_tbd_orders_products` |
| 22 | `tbd_products_categories` | Relación N:M entre productos y categorías/subcategorías. | 9,240 | 4 | `product_ID, category_ID` | 2 | 3 | `vw_trazabilidad_tbd_products_categories` |
| 23 | `tbd_products_users_providers` | Relación N:M producto–vendedor con el tipo de propiedad. | 7,000 | 7 | `user_ID, product_ID` | 2 | 3 | `vw_trazabilidad_tbd_products_users_providers` |
| 24 | `tbd_users_roles` | Asignación N:M de roles a usuarios e indicador de rol predeterminado. | 8 | 5 | `user_ID, role_ID` | 2 | 3 | `vw_trazabilidad_tbd_users_roles` |
| 25 | `tbd_users_wishlist_products` | Lista de deseos N:M entre usuarios y productos. | 134 | 5 | `user_ID, product_ID` | 2 | 3 | `vw_trazabilidad_tbd_users_wishlist_products` |

## 3. Diccionario por tabla

### 3.1 `tb_addresses`

**Descripción:** Direcciones de envío y facturación registradas por los usuarios.

**Registros:** 1,875 · **Columnas:** 12 · **Triggers:** 3 · **Vista:** `vw_trazabilidad_tb_addresses`

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `ID` | `int` | No | PK | `` (auto_increment) | Identificador único autoincremental del registro (llave primaria). |
| `user_ID` | `int` | No | FK | `` | Usuario al que pertenece el registro (FK a tb_users). |
| `country_ID` | `int` | No | FK | `` | País asociado al registro (FK a tb_countries). |
| `address_type` | `enum('Envio','Facturacion')` | No | — | `Envio` | Tipo de dirección: Envio o Facturacion. |
| `street` | `varchar(150)` | No | — | `` | Calle, número y datos de ubicación de la dirección. |
| `city` | `varchar(80)` | No | — | `` | Ciudad de la dirección. |
| `state` | `varchar(80)` | No | — | `` | Estado o provincia de la dirección. |
| `postal_code` | `varchar(15)` | No | — | `` | Código postal de la dirección. |
| `is_default` | `bit(1)` | No | — | `b'0'` | Indica si es la dirección predeterminada del usuario (b'1' = sí). |
| `status` | `bit(1)` | No | — | `b'1'` | Vigencia de la dirección (b'1' activa, b'0' inactiva). |
| `creation_date` | `datetime` | No | — | `CURRENT_TIMESTAMP` | Fecha y hora de creación del registro. |
| `last_update` | `datetime` | Sí | — | `` | Fecha y hora de la última actualización. |

**Llaves foráneas**

| Restricción | Columna | Referencia | ON UPDATE | ON DELETE |
|---|---|---|---|---|
| `fk_addresses_country` | `country_ID` | `tb_countries.ID` | CASCADE | RESTRICT |
| `fk_addresses_user` | `user_ID` | `tb_users.ID` | CASCADE | CASCADE |

**Índices**

| Índice | Único | Columnas |
|---|:---:|---|
| `idx_addresses_country` | No | `country_ID` |
| `idx_addresses_user` | No | `user_ID` |
| `PRIMARY` | Sí | `ID` |

**Triggers:** `AFTER INSERT`, `AFTER UPDATE`, `AFTER DELETE`

### 3.2 `tb_carriers`

**Descripción:** Paqueterías que trasladan los envíos a domicilio.

**Registros:** 5 · **Columnas:** 6 · **Triggers:** 3 · **Vista:** `vw_trazabilidad_tb_carriers`

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `ID` | `int` | No | PK | `` (auto_increment) | Identificador único autoincremental del registro (llave primaria). |
| `name` | `varchar(80)` | No | UK | `` | Nombre de la paquetería. |
| `tracking_url` | `varchar(150)` | No | — | `` | URL de rastreo del envío en el sitio de la paquetería. |
| `phone` | `varchar(25)` | Sí | — | `` | Teléfono de contacto. |
| `status` | `bit(1)` | No | — | `b'1'` | Estado lógico del registro (b'1' activo / b'0' inactivo). |
| `creation_date` | `datetime` | No | — | `CURRENT_TIMESTAMP` | Fecha y hora de creación del registro. |

**Índices**

| Índice | Único | Columnas |
|---|:---:|---|
| `PRIMARY` | Sí | `ID` |
| `uq_carriers_name` | Sí | `name` |

**Triggers:** `AFTER INSERT`, `AFTER UPDATE`, `AFTER DELETE`

### 3.3 `tb_carts`

**Descripción:** Carritos de compra; cada usuario posee como máximo uno activo.

**Registros:** 400 · **Columnas:** 5 · **Triggers:** 3 · **Vista:** `vw_trazabilidad_tb_carts`

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `ID` | `int` | No | PK | `` (auto_increment) | Identificador único autoincremental del registro (llave primaria). |
| `user_ID` | `int` | No | UK, FK | `` | Usuario al que pertenece el registro (FK a tb_users). |
| `status` | `bit(1)` | No | — | `b'1'` | Estado lógico del registro (b'1' activo / b'0' inactivo). |
| `creation_date` | `datetime` | No | — | `CURRENT_TIMESTAMP` | Fecha y hora de creación del registro. |
| `last_update` | `datetime` | Sí | — | `` | Fecha y hora de la última actualización. |

**Llaves foráneas**

| Restricción | Columna | Referencia | ON UPDATE | ON DELETE |
|---|---|---|---|---|
| `fk_carts_user` | `user_ID` | `tb_users.ID` | CASCADE | CASCADE |

**Índices**

| Índice | Único | Columnas |
|---|:---:|---|
| `PRIMARY` | Sí | `ID` |
| `uq_carts_user` | Sí | `user_ID` |

**Triggers:** `AFTER INSERT`, `AFTER UPDATE`, `AFTER DELETE`

### 3.4 `tb_countries`

**Descripción:** Catálogo de países con su región geográfica.

**Registros:** 30 · **Columnas:** 6 · **Triggers:** 3 · **Vista:** `vw_trazabilidad_tb_countries`

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `ID` | `int` | No | PK | `` (auto_increment) | Identificador único autoincremental del registro (llave primaria). |
| `iso_code` | `char(3)` | No | UK | `` | Código ISO del país (tres letras). |
| `name` | `varchar(80)` | No | UK | `` | Nombre oficial del país. |
| `region` | `varchar(50)` | No | — | `` | Región o continente al que pertenece el país. |
| `status` | `bit(1)` | No | — | `b'1'` | Estado lógico del registro (b'1' activo / b'0' inactivo). |
| `creation_date` | `datetime` | No | — | `CURRENT_TIMESTAMP` | Fecha y hora de creación del registro. |

**Índices**

| Índice | Único | Columnas |
|---|:---:|---|
| `PRIMARY` | Sí | `ID` |
| `uq_countries_iso` | Sí | `iso_code` |
| `uq_countries_name` | Sí | `name` |

**Triggers:** `AFTER INSERT`, `AFTER UPDATE`, `AFTER DELETE`

### 3.5 `tb_coupons`

**Descripción:** Cupones de descuento aplicables al total de una orden.

**Registros:** 8 · **Columnas:** 11 · **Triggers:** 3 · **Vista:** `vw_trazabilidad_tb_coupons`

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `ID` | `int` | No | PK | `` (auto_increment) | Identificador único autoincremental del registro (llave primaria). |
| `code` | `varchar(25)` | No | UK | `` | Código único del cupón. |
| `description` | `varchar(150)` | No | — | `` | Descripción o campaña del cupón. |
| `discount_type` | `enum('Porcentaje','Monto')` | No | — | `` | Tipo de descuento: Porcentaje o Monto. |
| `discount_value` | `decimal(10,2)` | No | — | `` | Valor del descuento aplicado. |
| `valid_from` | `date` | No | — | `` | Fecha de inicio de vigencia del cupón. |
| `valid_to` | `date` | No | — | `` | Fecha de fin de vigencia del cupón. |
| `usage_limit` | `int` | No | — | `100` | Número máximo de usos permitidos. |
| `used_count` | `int` | No | — | `0` | Número de veces que se ha utilizado el cupón. |
| `status` | `bit(1)` | No | — | `b'1'` | Estado lógico del registro (b'1' activo / b'0' inactivo). |
| `creation_date` | `datetime` | No | — | `CURRENT_TIMESTAMP` | Fecha y hora de creación del registro. |

**Índices**

| Índice | Único | Columnas |
|---|:---:|---|
| `PRIMARY` | Sí | `ID` |
| `uq_coupons_code` | Sí | `code` |

**Triggers:** `AFTER INSERT`, `AFTER UPDATE`, `AFTER DELETE`

### 3.6 `tb_inventory`

**Descripción:** Existencias de cada producto por almacén, con stock reservado y punto de reorden.

**Registros:** 7,000 · **Columnas:** 7 · **Triggers:** 3 · **Vista:** `vw_trazabilidad_tb_inventory`

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `ID` | `int` | No | PK | `` (auto_increment) | Identificador único autoincremental del registro (llave primaria). |
| `product_ID` | `int` | No | FK | `` | Producto relacionado (FK a tb_products). |
| `warehouse_ID` | `int` | No | FK | `` | Almacén donde se resguarda la existencia (FK a tb_warehouses). |
| `stock` | `int` | No | — | `0` | Existencia física disponible en el almacén. |
| `reserved_stock` | `int` | No | — | `0` | Unidades reservadas por órdenes en proceso. |
| `reorder_level` | `int` | No | — | `10` | Nivel mínimo de existencias que dispara el reabastecimiento. |
| `last_restock` | `datetime` | No | — | `CURRENT_TIMESTAMP` | Fecha y hora del último reabastecimiento. |

**Llaves foráneas**

| Restricción | Columna | Referencia | ON UPDATE | ON DELETE |
|---|---|---|---|---|
| `fk_inventory_product` | `product_ID` | `tb_products.ID` | CASCADE | CASCADE |
| `fk_inventory_warehouse` | `warehouse_ID` | `tb_warehouses.ID` | CASCADE | RESTRICT |

**Índices**

| Índice | Único | Columnas |
|---|:---:|---|
| `idx_inventory_warehouse` | No | `warehouse_ID` |
| `PRIMARY` | Sí | `ID` |
| `uq_inventory_product_wh` | Sí | `product_ID`, `warehouse_ID` |

**Triggers:** `AFTER INSERT`, `AFTER UPDATE`, `AFTER DELETE`

### 3.7 `tb_logs`

**Descripción:** Bitácora central de auditoría. Almacena las operaciones realizadas por los 72 triggers.

**Registros:** 51,107 · **Columnas:** 8 · **Triggers:** 0 · **Vista:** `—`

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `ID` | `int` | No | PK | `` (auto_increment) | Identificador del registro de auditoría. |
| `table_name` | `varchar(50)` | No | — | `` | Nombre de la tabla auditada. |
| `table_operation` | `varchar(20)` | No | — | `` | Tipo de operación auditada: Create, Read, Update o Delete. |
| `db_user` | `varchar(100)` | No | — | `` | Usuario de conexión que ejecutó la operación (USER()). |
| `entity_id` | `int` | Sí | — | `` | Identificador del registro afectado en la tabla auditada. |
| `operation_description` | `text` | No | — | `` | Descripción textual del cambio realizado. |
| `operation_date` | `datetime` | No | — | `CURRENT_TIMESTAMP` | Fecha y hora en que se registró la operación. |
| `operation_status` | `bit(1)` | No | — | `b'1'` | Resultado de la operación auditada (b'1' exitosa). |

**Índices**

| Índice | Único | Columnas |
|---|:---:|---|
| `idx_logs_date` | No | `operation_date` |
| `idx_logs_entity` | No | `entity_id` |
| `idx_logs_table_op` | No | `table_name`, `table_operation` |
| `idx_logs_user` | No | `db_user` |
| `PRIMARY` | Sí | `ID` |

### 3.8 `tb_orders`

**Descripción:** Órdenes de compra generadas por los usuarios.

**Registros:** 400 · **Columnas:** 12 · **Triggers:** 3 · **Vista:** `vw_trazabilidad_tb_orders`

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `ID` | `int` | No | PK | `` (auto_increment) | Identificador único autoincremental del registro (llave primaria). |
| `user_ID` | `int` | No | FK | `` | Usuario al que pertenece el registro (FK a tb_users). |
| `order_number` | `varchar(25)` | No | UK | `` | Folio único de la orden. |
| `shipping_address_ID` | `int` | Sí | FK | `` | Dirección de envío de la orden (FK opcional). |
| `coupon_ID` | `int` | Sí | FK | `` | Cupón aplicado a la orden (FK opcional). |
| `status` | `enum('Pendiente','Pagada','Enviada','Entregada','Cancelada')` | No | — | `Pendiente` | Estado de la orden: Pendiente, Pagada, Enviada, Entregada o Cancelada. |
| `subtotal` | `decimal(12,2)` | No | — | `0.00` | Importe antes de impuestos y envío. |
| `tax` | `decimal(12,2)` | No | — | `0.00` | Importe de impuestos de la orden. |
| `shipping_cost` | `decimal(10,2)` | No | — | `0.00` | Costo de envío de la orden. |
| `total` | `decimal(12,2)` | No | — | `0.00` | Importe total de la orden. |
| `creation_date` | `datetime` | No | — | `CURRENT_TIMESTAMP` | Fecha y hora de creación del registro. |
| `last_update` | `datetime` | Sí | — | `` | Fecha y hora de la última actualización. |

**Llaves foráneas**

| Restricción | Columna | Referencia | ON UPDATE | ON DELETE |
|---|---|---|---|---|
| `fk_orders_address` | `shipping_address_ID` | `tb_addresses.ID` | CASCADE | SET NULL |
| `fk_orders_coupon` | `coupon_ID` | `tb_coupons.ID` | CASCADE | SET NULL |
| `fk_orders_user` | `user_ID` | `tb_users.ID` | CASCADE | RESTRICT |

**Índices**

| Índice | Único | Columnas |
|---|:---:|---|
| `idx_orders_address` | No | `shipping_address_ID` |
| `idx_orders_coupon` | No | `coupon_ID` |
| `idx_orders_status` | No | `status` |
| `idx_orders_user` | No | `user_ID` |
| `PRIMARY` | Sí | `ID` |
| `uq_orders_number` | Sí | `order_number` |

**Triggers:** `AFTER INSERT`, `AFTER UPDATE`, `AFTER DELETE`

### 3.9 `tb_payments`

**Descripción:** Pago asociado a cada orden (relación 1:1).

**Registros:** 240 · **Columnas:** 8 · **Triggers:** 3 · **Vista:** `vw_trazabilidad_tb_payments`

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `ID` | `int` | No | PK | `` (auto_increment) | Identificador único autoincremental del registro (llave primaria). |
| `order_ID` | `int` | No | UK, FK | `` | Orden relacionada (FK a tb_orders). |
| `method` | `enum('Tarjeta','PayPal','Transferencia','Efectivo')` | No | — | `` | Método de pago utilizado. |
| `amount` | `decimal(12,2)` | No | — | `` | Monto cobrado en el pago. |
| `status` | `enum('Pendiente','Aprobado','Rechazado','Reembolsado')` | No | — | `Pendiente` | Estado del pago: Pendiente, Aprobado, Rechazado o Reembolsado. |
| `reference` | `varchar(50)` | No | UK | `` | Referencia única del pago. |
| `paid_at` | `datetime` | Sí | — | `` | Fecha y hora en que se confirmó el pago. |
| `creation_date` | `datetime` | No | — | `CURRENT_TIMESTAMP` | Fecha y hora de creación del registro. |

**Llaves foráneas**

| Restricción | Columna | Referencia | ON UPDATE | ON DELETE |
|---|---|---|---|---|
| `fk_payments_order` | `order_ID` | `tb_orders.ID` | CASCADE | CASCADE |

**Índices**

| Índice | Único | Columnas |
|---|:---:|---|
| `PRIMARY` | Sí | `ID` |
| `uq_payments_order` | Sí | `order_ID` |
| `uq_payments_reference` | Sí | `reference` |

**Triggers:** `AFTER INSERT`, `AFTER UPDATE`, `AFTER DELETE`

### 3.10 `tb_people`

**Descripción:** Datos personales del usuario (relación 1:1 con tb_users).

**Registros:** 7,508 · **Columnas:** 11 · **Triggers:** 3 · **Vista:** `vw_trazabilidad_tb_people`

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `ID` | `int` | No | PK | `` (auto_increment) | Identificador único autoincremental del registro (llave primaria). |
| `user_ID` | `int` | No | UK, FK | `` | Usuario al que pertenece el registro (FK a tb_users). |
| `first_name` | `varchar(60)` | No | — | `` | Nombre(s) de la persona. |
| `last_name` | `varchar(60)` | No | — | `` | Apellido(s) de la persona. |
| `birth_date` | `date` | No | — | `` | Fecha de nacimiento. |
| `gender` | `enum('M','F','Otro')` | No | — | `` | Género de la persona: M, F u Otro. |
| `country_ID` | `int` | No | FK | `` | País asociado al registro (FK a tb_countries). |
| `phone` | `varchar(25)` | Sí | — | `` | Teléfono de contacto. |
| `document_number` | `varchar(30)` | Sí | — | `` | Número de documento de identidad (opcional). |
| `creation_date` | `datetime` | No | — | `CURRENT_TIMESTAMP` | Fecha y hora de creación del registro. |
| `last_update` | `datetime` | Sí | — | `` | Fecha y hora de la última actualización. |

**Llaves foráneas**

| Restricción | Columna | Referencia | ON UPDATE | ON DELETE |
|---|---|---|---|---|
| `fk_people_country` | `country_ID` | `tb_countries.ID` | CASCADE | RESTRICT |
| `fk_people_user` | `user_ID` | `tb_users.ID` | CASCADE | CASCADE |

**Índices**

| Índice | Único | Columnas |
|---|:---:|---|
| `idx_people_country` | No | `country_ID` |
| `idx_people_gender` | No | `gender` |
| `PRIMARY` | Sí | `ID` |
| `uq_people_user` | Sí | `user_ID` |

**Triggers:** `AFTER INSERT`, `AFTER UPDATE`, `AFTER DELETE`

### 3.11 `tb_products`

**Descripción:** Catálogo de productos publicados por los vendedores remotos.

**Registros:** 7,000 · **Columnas:** 10 · **Triggers:** 3 · **Vista:** `vw_trazabilidad_tb_products`

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `ID` | `int` | No | PK | `` (auto_increment) | Identificador único autoincremental del registro (llave primaria). |
| `sku` | `varchar(30)` | No | UK | `` | Código SKU único del producto. |
| `name` | `varchar(150)` | No | — | `` | Nombre comercial del producto. |
| `description` | `varchar(255)` | Sí | — | `` | Descripción comercial del producto. |
| `price` | `decimal(10,2)` | No | — | `` | Precio unitario de venta. |
| `stock` | `int` | No | — | `0` | Existencias totales del producto. |
| `status` | `bit(1)` | No | — | `b'1'` | Disponibilidad del producto (b'1' activo, b'0' descontinuado). |
| `supplier_ID` | `int` | No | FK | `` | Proveedor del producto (FK a tb_suppliers). |
| `creation_date` | `datetime` | No | — | `CURRENT_TIMESTAMP` | Fecha y hora de creación del registro. |
| `last_update` | `datetime` | Sí | — | `` | Fecha y hora de la última actualización. |

**Llaves foráneas**

| Restricción | Columna | Referencia | ON UPDATE | ON DELETE |
|---|---|---|---|---|
| `fk_products_supplier` | `supplier_ID` | `tb_suppliers.ID` | CASCADE | RESTRICT |

**Índices**

| Índice | Único | Columnas |
|---|:---:|---|
| `idx_products_status` | No | `status` |
| `idx_products_supplier` | No | `supplier_ID` |
| `PRIMARY` | Sí | `ID` |
| `uq_products_sku` | Sí | `sku` |

**Triggers:** `AFTER INSERT`, `AFTER UPDATE`, `AFTER DELETE`

### 3.12 `tb_reviews`

**Descripción:** Reseñas y calificaciones de productos escritas por los usuarios.

**Registros:** 134 · **Columnas:** 7 · **Triggers:** 3 · **Vista:** `vw_trazabilidad_tb_reviews`

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `ID` | `int` | No | PK | `` (auto_increment) | Identificador único autoincremental del registro (llave primaria). |
| `product_ID` | `int` | No | FK | `` | Producto relacionado (FK a tb_products). |
| `user_ID` | `int` | No | FK | `` | Usuario al que pertenece el registro (FK a tb_users). |
| `rating` | `tinyint` | No | — | `` | Calificación del producto de 1 a 5. |
| `comment` | `varchar(500)` | Sí | — | `` | Comentario escrito por el usuario. |
| `status` | `bit(1)` | No | — | `b'1'` | Estado lógico del registro (b'1' activo / b'0' inactivo). |
| `creation_date` | `datetime` | No | — | `CURRENT_TIMESTAMP` | Fecha y hora de creación del registro. |

**Llaves foráneas**

| Restricción | Columna | Referencia | ON UPDATE | ON DELETE |
|---|---|---|---|---|
| `fk_reviews_product` | `product_ID` | `tb_products.ID` | CASCADE | CASCADE |
| `fk_reviews_user` | `user_ID` | `tb_users.ID` | CASCADE | CASCADE |

**Índices**

| Índice | Único | Columnas |
|---|:---:|---|
| `idx_reviews_user` | No | `user_ID` |
| `PRIMARY` | Sí | `ID` |
| `uq_reviews_product_user` | Sí | `product_ID`, `user_ID` |

**Triggers:** `AFTER INSERT`, `AFTER UPDATE`, `AFTER DELETE`

### 3.13 `tb_roles`

**Descripción:** Catálogo de los siete roles del sistema.

**Registros:** 7 · **Columnas:** 5 · **Triggers:** 3 · **Vista:** `vw_trazabilidad_tb_roles`

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `ID` | `tinyint` | No | PK | `` (auto_increment) | Identificador del rol (llave primaria). |
| `name` | `varchar(30)` | No | UK | `` | Nombre del rol: superadmin, admin, support, seller, buyer, common_user o user_not_registered. |
| `description` | `varchar(180)` | No | — | `` | Responsabilidades y alcance del rol. |
| `status` | `bit(1)` | No | — | `b'1'` | Estado lógico del registro (b'1' activo / b'0' inactivo). |
| `creation_date` | `datetime` | No | — | `CURRENT_TIMESTAMP` | Fecha y hora de creación del registro. |

**Índices**

| Índice | Único | Columnas |
|---|:---:|---|
| `PRIMARY` | Sí | `ID` |
| `uq_roles_name` | Sí | `name` |

**Triggers:** `AFTER INSERT`, `AFTER UPDATE`, `AFTER DELETE`

### 3.14 `tb_shipments`

**Descripción:** Envíos y guías de rastreo asociados a las órdenes pagadas.

**Registros:** 151 · **Columnas:** 9 · **Triggers:** 3 · **Vista:** `vw_trazabilidad_tb_shipments`

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `ID` | `int` | No | PK | `` (auto_increment) | Identificador único autoincremental del registro (llave primaria). |
| `order_ID` | `int` | No | UK, FK | `` | Orden relacionada (FK a tb_orders). |
| `carrier_ID` | `int` | No | FK | `` | Paquetería del envío (FK a tb_carriers). |
| `tracking_number` | `varchar(50)` | No | UK | `` | Número de guía único del envío. |
| `status` | `enum('Preparando','EnTransito','Entregado','Devuelto')` | No | — | `Preparando` | Estado del envío: Preparando, EnTransito, Entregado o Devuelto. |
| `shipped_at` | `datetime` | Sí | — | `` | Fecha y hora de salida del envío. |
| `delivered_at` | `datetime` | Sí | — | `` | Fecha y hora de entrega del envío. |
| `address_ID` | `int` | Sí | FK | `` | Dirección de entrega del envío (FK opcional). |
| `creation_date` | `datetime` | No | — | `CURRENT_TIMESTAMP` | Fecha y hora de creación del registro. |

**Llaves foráneas**

| Restricción | Columna | Referencia | ON UPDATE | ON DELETE |
|---|---|---|---|---|
| `fk_shipments_address` | `address_ID` | `tb_addresses.ID` | CASCADE | SET NULL |
| `fk_shipments_carrier` | `carrier_ID` | `tb_carriers.ID` | CASCADE | RESTRICT |
| `fk_shipments_order` | `order_ID` | `tb_orders.ID` | CASCADE | CASCADE |

**Índices**

| Índice | Único | Columnas |
|---|:---:|---|
| `idx_shipments_address` | No | `address_ID` |
| `idx_shipments_carrier` | No | `carrier_ID` |
| `PRIMARY` | Sí | `ID` |
| `uq_shipments_order` | Sí | `order_ID` |
| `uq_shipments_tracking` | Sí | `tracking_number` |

**Triggers:** `AFTER INSERT`, `AFTER UPDATE`, `AFTER DELETE`

### 3.15 `tb_suppliers`

**Descripción:** Proveedores que abastecen el catálogo de productos.

**Registros:** 20 · **Columnas:** 8 · **Triggers:** 3 · **Vista:** `vw_trazabilidad_tb_suppliers`

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `ID` | `int` | No | PK | `` (auto_increment) | Identificador único autoincremental del registro (llave primaria). |
| `name` | `varchar(120)` | No | — | `` | Razón social del proveedor. |
| `tax_id` | `varchar(20)` | No | UK | `` | Identificación fiscal (RFC) del proveedor. |
| `email` | `varchar(120)` | No | UK | `` | Correo de contacto del proveedor. |
| `phone` | `varchar(25)` | Sí | — | `` | Teléfono de contacto. |
| `country_ID` | `int` | No | FK | `` | País asociado al registro (FK a tb_countries). |
| `status` | `bit(1)` | No | — | `b'1'` | Estado lógico del registro (b'1' activo / b'0' inactivo). |
| `creation_date` | `datetime` | No | — | `CURRENT_TIMESTAMP` | Fecha y hora de creación del registro. |

**Llaves foráneas**

| Restricción | Columna | Referencia | ON UPDATE | ON DELETE |
|---|---|---|---|---|
| `fk_suppliers_country` | `country_ID` | `tb_countries.ID` | CASCADE | RESTRICT |

**Índices**

| Índice | Único | Columnas |
|---|:---:|---|
| `idx_suppliers_country` | No | `country_ID` |
| `PRIMARY` | Sí | `ID` |
| `uq_suppliers_email` | Sí | `email` |
| `uq_suppliers_tax` | Sí | `tax_id` |

**Triggers:** `AFTER INSERT`, `AFTER UPDATE`, `AFTER DELETE`

### 3.16 `tb_transactions`

**Descripción:** Transacciones procesadas por la pasarela de pagos.

**Registros:** 240 · **Columnas:** 8 · **Triggers:** 3 · **Vista:** `vw_trazabilidad_tb_transactions`

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `ID` | `int` | No | PK | `` (auto_increment) | Identificador único autoincremental del registro (llave primaria). |
| `payment_ID` | `int` | No | FK | `` | Pago relacionado (FK a tb_payments). |
| `transaction_code` | `varchar(50)` | No | UK | `` | Código único de la transacción. |
| `gateway` | `varchar(40)` | No | — | `` | Pasarela de pago que procesó la transacción. |
| `amount` | `decimal(12,2)` | No | — | `` | Monto procesado por la pasarela. |
| `status` | `enum('Aprobada','Rechazada','Pendiente')` | No | — | `Pendiente` | Estado de la transacción: Aprobada, Rechazada o Pendiente. |
| `response_code` | `varchar(10)` | No | — | `` | Código de respuesta devuelto por la pasarela. |
| `created_at` | `datetime` | No | — | `CURRENT_TIMESTAMP` | Fecha y hora de creación de la transacción. |

**Llaves foráneas**

| Restricción | Columna | Referencia | ON UPDATE | ON DELETE |
|---|---|---|---|---|
| `fk_transactions_payment` | `payment_ID` | `tb_payments.ID` | CASCADE | CASCADE |

**Índices**

| Índice | Único | Columnas |
|---|:---:|---|
| `idx_transactions_payment` | No | `payment_ID` |
| `PRIMARY` | Sí | `ID` |
| `uq_transactions_code` | Sí | `transaction_code` |

**Triggers:** `AFTER INSERT`, `AFTER UPDATE`, `AFTER DELETE`

### 3.17 `tb_users`

**Descripción:** Cuentas de acceso al sistema (credenciales y estado).

**Registros:** 7,508 · **Columnas:** 8 · **Triggers:** 3 · **Vista:** `vw_trazabilidad_tb_users`

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `ID` | `int` | No | PK | `` (auto_increment) | Identificador único autoincremental del registro (llave primaria). |
| `email` | `varchar(120)` | No | UK | `` | Correo electrónico único del usuario. |
| `nick` | `varchar(50)` | No | UK | `` | Alias único del usuario en el sistema. |
| `password` | `varchar(255)` | No | — | `` | Hash seguro de la contraseña (nunca en texto plano). |
| `status` | `bit(1)` | No | — | `b'1'` | Estado de la cuenta (b'1' activa, b'0' inactiva). |
| `creation_date` | `datetime` | No | — | `CURRENT_TIMESTAMP` | Fecha y hora de creación del registro. |
| `last_update` | `datetime` | Sí | — | `` | Fecha y hora de la última actualización. |
| `last_login` | `datetime` | Sí | — | `` | Fecha y hora del último inicio de sesión. |

**Índices**

| Índice | Único | Columnas |
|---|:---:|---|
| `PRIMARY` | Sí | `ID` |
| `uq_users_email` | Sí | `email` |
| `uq_users_nick` | Sí | `nick` |

**Triggers:** `AFTER INSERT`, `AFTER UPDATE`, `AFTER DELETE`

### 3.18 `tb_warehouses`

**Descripción:** Almacenes físicos donde se resguarda el inventario.

**Registros:** 5 · **Columnas:** 6 · **Triggers:** 3 · **Vista:** `vw_trazabilidad_tb_warehouses`

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `ID` | `int` | No | PK | `` (auto_increment) | Identificador único autoincremental del registro (llave primaria). |
| `name` | `varchar(80)` | No | UK | `` | Nombre del almacén. |
| `location` | `varchar(150)` | No | — | `` | Ubicación física del almacén. |
| `capacity` | `int` | No | — | `0` | Capacidad máxima de almacenamiento. |
| `status` | `bit(1)` | No | — | `b'1'` | Estado lógico del registro (b'1' activo / b'0' inactivo). |
| `creation_date` | `datetime` | No | — | `CURRENT_TIMESTAMP` | Fecha y hora de creación del registro. |

**Índices**

| Índice | Único | Columnas |
|---|:---:|---|
| `PRIMARY` | Sí | `ID` |
| `uq_warehouses_name` | Sí | `name` |

**Triggers:** `AFTER INSERT`, `AFTER UPDATE`, `AFTER DELETE`

### 3.19 `tbc_categories`

**Descripción:** Categorías y subcategorías del catálogo; jerarquía por autorreferencia.

**Registros:** 100 · **Columnas:** 7 · **Triggers:** 3 · **Vista:** `vw_trazabilidad_tbc_categories`

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `ID` | `int unsigned` | No | PK | `` (auto_increment) | Identificador único autoincremental del registro (llave primaria). |
| `name` | `varchar(120)` | No | UK | `` | Nombre de la categoría o subcategoría. |
| `description` | `text` | Sí | — | `` | Descripción de la categoría o subcategoría. |
| `sup_id_category` | `int unsigned` | Sí | FK | `` | Categoría padre (autorreferencia a tbc_categories.ID). |
| `status` | `bit(1)` | No | — | `b'1'` | Estado lógico del registro (b'1' activo / b'0' inactivo). |
| `creation_date` | `datetime` | No | — | `CURRENT_TIMESTAMP` | Fecha y hora de creación del registro. |
| `last_update` | `datetime` | No | — | `CURRENT_TIMESTAMP` | Fecha y hora de la última actualización. |

**Llaves foráneas**

| Restricción | Columna | Referencia | ON UPDATE | ON DELETE |
|---|---|---|---|---|
| `fk_categories_parent` | `sup_id_category` | `tbc_categories.ID` | CASCADE | SET NULL |

**Índices**

| Índice | Único | Columnas |
|---|:---:|---|
| `idx_categories_parent` | No | `sup_id_category` |
| `PRIMARY` | Sí | `ID` |
| `uq_categories_name` | Sí | `name` |

**Triggers:** `AFTER INSERT`, `AFTER UPDATE`, `AFTER DELETE`

### 3.20 `tbd_carts_products`

**Descripción:** Detalle N:M de productos agregados a cada carrito.

**Registros:** 799 · **Columnas:** 6 · **Triggers:** 3 · **Vista:** `vw_trazabilidad_tbd_carts_products`

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `cart_ID` | `int` | No | PK, FK | `` | Carrito relacionado (FK a tb_carts). |
| `product_ID` | `int` | No | PK, FK | `` | Producto relacionado (FK a tb_products). |
| `quantity` | `int` | No | — | `1` | Cantidad de unidades. |
| `unit_price` | `decimal(10,2)` | No | — | `` | Precio unitario al momento de la operación. |
| `status` | `bit(1)` | No | — | `b'1'` | Vigencia de la línea dentro del carrito. |
| `added_at` | `datetime` | No | — | `CURRENT_TIMESTAMP` | Fecha y hora en que se agregó la línea al carrito. |

**Llaves foráneas**

| Restricción | Columna | Referencia | ON UPDATE | ON DELETE |
|---|---|---|---|---|
| `fk_cart_items_cart` | `cart_ID` | `tb_carts.ID` | CASCADE | CASCADE |
| `fk_cart_items_product` | `product_ID` | `tb_products.ID` | CASCADE | CASCADE |

**Índices**

| Índice | Único | Columnas |
|---|:---:|---|
| `idx_cart_items_product` | No | `product_ID` |
| `PRIMARY` | Sí | `cart_ID`, `product_ID` |

**Triggers:** `AFTER INSERT`, `AFTER UPDATE`, `AFTER DELETE`

### 3.21 `tbd_orders_products`

**Descripción:** Detalle N:M de productos incluidos en cada orden.

**Registros:** 799 · **Columnas:** 6 · **Triggers:** 3 · **Vista:** `vw_trazabilidad_tbd_orders_products`

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `order_ID` | `int` | No | PK, FK | `` | Orden relacionada (FK a tb_orders). |
| `product_ID` | `int` | No | PK, FK | `` | Producto relacionado (FK a tb_products). |
| `quantity` | `int` | No | — | `` | Cantidad de unidades. |
| `unit_price` | `decimal(10,2)` | No | — | `` | Precio unitario congelado al momento de la venta. |
| `discount` | `decimal(10,2)` | No | — | `0.00` | Descuento aplicado a la línea. |
| `subtotal` | `decimal(12,2)` | No | — | `` | Importe antes de impuestos y envío. |

**Llaves foráneas**

| Restricción | Columna | Referencia | ON UPDATE | ON DELETE |
|---|---|---|---|---|
| `fk_order_items_order` | `order_ID` | `tb_orders.ID` | CASCADE | CASCADE |
| `fk_order_items_product` | `product_ID` | `tb_products.ID` | CASCADE | RESTRICT |

**Índices**

| Índice | Único | Columnas |
|---|:---:|---|
| `idx_order_items_product` | No | `product_ID` |
| `PRIMARY` | Sí | `order_ID`, `product_ID` |

**Triggers:** `AFTER INSERT`, `AFTER UPDATE`, `AFTER DELETE`

### 3.22 `tbd_products_categories`

**Descripción:** Relación N:M entre productos y categorías/subcategorías.

**Registros:** 9,240 · **Columnas:** 4 · **Triggers:** 3 · **Vista:** `vw_trazabilidad_tbd_products_categories`

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `product_ID` | `int` | No | PK, FK | `` | Producto relacionado (FK a tb_products). |
| `category_ID` | `int unsigned` | No | PK, FK | `` | Categoría relacionada (FK a tbc_categories). |
| `status` | `bit(1)` | No | — | `b'1'` | Vigencia de la asignación producto–categoría. |
| `assigned_at` | `datetime` | No | — | `CURRENT_TIMESTAMP` | Atributo del registro. |

**Llaves foráneas**

| Restricción | Columna | Referencia | ON UPDATE | ON DELETE |
|---|---|---|---|---|
| `fk_prod_cat_category` | `category_ID` | `tbc_categories.ID` | CASCADE | CASCADE |
| `fk_prod_cat_product` | `product_ID` | `tb_products.ID` | CASCADE | CASCADE |

**Índices**

| Índice | Único | Columnas |
|---|:---:|---|
| `idx_prod_cat_category` | No | `category_ID` |
| `PRIMARY` | Sí | `product_ID`, `category_ID` |

**Triggers:** `AFTER INSERT`, `AFTER UPDATE`, `AFTER DELETE`

### 3.23 `tbd_products_users_providers`

**Descripción:** Relación N:M producto–vendedor con el tipo de propiedad.

**Registros:** 7,000 · **Columnas:** 7 · **Triggers:** 3 · **Vista:** `vw_trazabilidad_tbd_products_users_providers`

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `user_ID` | `int` | No | PK, FK | `` | Usuario al que pertenece el registro (FK a tb_users). |
| `product_ID` | `int` | No | PK, FK | `` | Producto relacionado (FK a tb_products). |
| `type_ownership` | `enum('Owner','Reseller','Distributor')` | No | — | `Owner` | Tipo de relación del vendedor con el producto: Owner, Reseller o Distributor. |
| `status` | `bit(1)` | No | — | `b'1'` | Vigencia de la relación producto–vendedor. |
| `avalaible_date` | `datetime` | No | — | `CURRENT_TIMESTAMP` | Fecha desde la que el producto está disponible para el vendedor. |
| `creation_date` | `datetime` | No | — | `CURRENT_TIMESTAMP` | Fecha y hora de creación del registro. |
| `last_update` | `datetime` | No | — | `CURRENT_TIMESTAMP` | Fecha y hora de la última actualización. |

**Llaves foráneas**

| Restricción | Columna | Referencia | ON UPDATE | ON DELETE |
|---|---|---|---|---|
| `fk_pup_product` | `product_ID` | `tb_products.ID` | CASCADE | CASCADE |
| `fk_pup_user` | `user_ID` | `tb_users.ID` | CASCADE | CASCADE |

**Índices**

| Índice | Único | Columnas |
|---|:---:|---|
| `idx_pup_product` | No | `product_ID` |
| `PRIMARY` | Sí | `user_ID`, `product_ID` |

**Triggers:** `AFTER INSERT`, `AFTER UPDATE`, `AFTER DELETE`

### 3.24 `tbd_users_roles`

**Descripción:** Asignación N:M de roles a usuarios e indicador de rol predeterminado.

**Registros:** 8 · **Columnas:** 5 · **Triggers:** 3 · **Vista:** `vw_trazabilidad_tbd_users_roles`

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `user_ID` | `int` | No | PK, FK | `` | Usuario al que pertenece el registro (FK a tb_users). |
| `role_ID` | `tinyint` | No | PK, FK | `` | Rol asignado (FK a tb_roles). |
| `is_default` | `bit(1)` | No | — | `b'0'` | Indica si el rol se activa por omisión al iniciar sesión. |
| `status` | `bit(1)` | No | — | `b'1'` | Vigencia de la asignación del rol. |
| `assigned_at` | `datetime` | No | — | `CURRENT_TIMESTAMP` | Atributo del registro. |

**Llaves foráneas**

| Restricción | Columna | Referencia | ON UPDATE | ON DELETE |
|---|---|---|---|---|
| `fk_user_roles_role` | `role_ID` | `tb_roles.ID` | CASCADE | RESTRICT |
| `fk_user_roles_user` | `user_ID` | `tb_users.ID` | CASCADE | CASCADE |

**Índices**

| Índice | Único | Columnas |
|---|:---:|---|
| `idx_user_roles_role` | No | `role_ID` |
| `PRIMARY` | Sí | `user_ID`, `role_ID` |

**Triggers:** `AFTER INSERT`, `AFTER UPDATE`, `AFTER DELETE`

### 3.25 `tbd_users_wishlist_products`

**Descripción:** Lista de deseos N:M entre usuarios y productos.

**Registros:** 134 · **Columnas:** 5 · **Triggers:** 3 · **Vista:** `vw_trazabilidad_tbd_users_wishlist_products`

| Columna | Tipo | Nulo | Llave | Default | Descripción |
|---|---|:---:|---|---|---|
| `user_ID` | `int` | No | PK, FK | `` | Usuario al que pertenece el registro (FK a tb_users). |
| `product_ID` | `int` | No | PK, FK | `` | Producto relacionado (FK a tb_products). |
| `status` | `bit(1)` | No | — | `b'1'` | Vigencia del producto en la lista de deseos. |
| `creation_date` | `datetime` | No | — | `CURRENT_TIMESTAMP` | Fecha y hora de creación del registro. |
| `last_update` | `datetime` | No | — | `CURRENT_TIMESTAMP` | Fecha y hora de la última actualización. |

**Llaves foráneas**

| Restricción | Columna | Referencia | ON UPDATE | ON DELETE |
|---|---|---|---|---|
| `fk_wishlist_product` | `product_ID` | `tb_products.ID` | CASCADE | CASCADE |
| `fk_wishlist_user` | `user_ID` | `tb_users.ID` | CASCADE | CASCADE |

**Índices**

| Índice | Único | Columnas |
|---|:---:|---|
| `idx_wishlist_product` | No | `product_ID` |
| `PRIMARY` | Sí | `user_ID`, `product_ID` |

**Triggers:** `AFTER INSERT`, `AFTER UPDATE`, `AFTER DELETE`

## 4. Matriz de relaciones (llaves foráneas)

| # | Tabla hija | Columna | Cardinalidad | Tabla padre | Columna padre | ON DELETE |
|---:|---|---|---|---|---|---|
| 1 | `tb_addresses` | `country_ID` | N : 1 | `tb_countries` | `ID` | RESTRICT |
| 2 | `tb_addresses` | `user_ID` | N : 1 | `tb_users` | `ID` | CASCADE |
| 3 | `tb_carts` | `user_ID` | 1 : 1 | `tb_users` | `ID` | CASCADE |
| 4 | `tb_inventory` | `product_ID` | N : 1 | `tb_products` | `ID` | CASCADE |
| 5 | `tb_inventory` | `warehouse_ID` | N : 1 | `tb_warehouses` | `ID` | RESTRICT |
| 6 | `tb_orders` | `shipping_address_ID` | N : 1 | `tb_addresses` | `ID` | SET NULL |
| 7 | `tb_orders` | `coupon_ID` | N : 1 | `tb_coupons` | `ID` | SET NULL |
| 8 | `tb_orders` | `user_ID` | N : 1 | `tb_users` | `ID` | RESTRICT |
| 9 | `tb_payments` | `order_ID` | 1 : 1 | `tb_orders` | `ID` | CASCADE |
| 10 | `tb_people` | `country_ID` | N : 1 | `tb_countries` | `ID` | RESTRICT |
| 11 | `tb_people` | `user_ID` | 1 : 1 | `tb_users` | `ID` | CASCADE |
| 12 | `tb_products` | `supplier_ID` | N : 1 | `tb_suppliers` | `ID` | RESTRICT |
| 13 | `tb_reviews` | `product_ID` | N : 1 | `tb_products` | `ID` | CASCADE |
| 14 | `tb_reviews` | `user_ID` | N : 1 | `tb_users` | `ID` | CASCADE |
| 15 | `tb_shipments` | `address_ID` | N : 1 | `tb_addresses` | `ID` | SET NULL |
| 16 | `tb_shipments` | `carrier_ID` | N : 1 | `tb_carriers` | `ID` | RESTRICT |
| 17 | `tb_shipments` | `order_ID` | 1 : 1 | `tb_orders` | `ID` | CASCADE |
| 18 | `tb_suppliers` | `country_ID` | N : 1 | `tb_countries` | `ID` | RESTRICT |
| 19 | `tb_transactions` | `payment_ID` | N : 1 | `tb_payments` | `ID` | CASCADE |
| 20 | `tbc_categories` | `sup_id_category` | N : 1 | `tbc_categories` | `ID` | SET NULL |
| 21 | `tbd_carts_products` | `cart_ID` | N : 1 | `tb_carts` | `ID` | CASCADE |
| 22 | `tbd_carts_products` | `product_ID` | N : 1 | `tb_products` | `ID` | CASCADE |
| 23 | `tbd_orders_products` | `order_ID` | N : 1 | `tb_orders` | `ID` | CASCADE |
| 24 | `tbd_orders_products` | `product_ID` | N : 1 | `tb_products` | `ID` | RESTRICT |
| 25 | `tbd_products_categories` | `category_ID` | N : 1 | `tbc_categories` | `ID` | CASCADE |
| 26 | `tbd_products_categories` | `product_ID` | N : 1 | `tb_products` | `ID` | CASCADE |
| 27 | `tbd_products_users_providers` | `product_ID` | N : 1 | `tb_products` | `ID` | CASCADE |
| 28 | `tbd_products_users_providers` | `user_ID` | N : 1 | `tb_users` | `ID` | CASCADE |
| 29 | `tbd_users_roles` | `role_ID` | N : 1 | `tb_roles` | `ID` | RESTRICT |
| 30 | `tbd_users_roles` | `user_ID` | N : 1 | `tb_users` | `ID` | CASCADE |
| 31 | `tbd_users_wishlist_products` | `product_ID` | N : 1 | `tb_products` | `ID` | CASCADE |
| 32 | `tbd_users_wishlist_products` | `user_ID` | N : 1 | `tb_users` | `ID` | CASCADE |

## 5. Rutinas, eventos y roles

### 5.1 Procedimientos almacenados

- `sp_actualizar_stock`
- `sp_generar_direcciones`
- `sp_generar_operaciones_comerciales`
- `sp_generar_productos`
- `sp_insert_product`
- `sp_simular_usuarios`
- `sp_soft_delete_user`

### 5.2 Funciones auxiliares

- `fn_aleatorio_entre`
- `fn_apellido_aleatorio`
- `fn_categoria_total`
- `fn_ciudad_aleatoria`
- `fn_documento_aleatorio`
- `fn_edad`
- `fn_estado_geografico`
- `fn_fecha_nacimiento`
- `fn_genero_aleatorio`
- `fn_nombre_aleatorio`
- `fn_nombre_producto`
- `fn_pais_aleatorio`
- `fn_precio_aleatorio`
- `fn_probabilidad`
- `fn_promedio_rating`
- `fn_sku`
- `fn_telefono_aleatorio`
- `fn_valor_inventario`

### 5.3 Eventos programados

| Evento | Estado | Intervalo |
|---|---|---|
| `ev_desactivar_productos_sin_stock` | ENABLED | Cada 1 DAY |
| `ev_limpieza_bitacora` | ENABLED | Cada 1 MONTH |

### 5.4 Roles del sistema

| # | Rol |
|---:|---|
| 1 | `superadmin` |
| 2 | `admin` |
| 3 | `support` |
| 4 | `seller` |
| 5 | `buyer` |
| 6 | `common_user` |
| 7 | `user_not_registered` |

## 6. Vistas de trazabilidad

| # | Vista | Tabla auditada |
|---:|---|---|
| 1 | `vw_trazabilidad_tb_addresses` | `tb_addresses` |
| 2 | `vw_trazabilidad_tb_carriers` | `tb_carriers` |
| 3 | `vw_trazabilidad_tb_carts` | `tb_carts` |
| 4 | `vw_trazabilidad_tb_countries` | `tb_countries` |
| 5 | `vw_trazabilidad_tb_coupons` | `tb_coupons` |
| 6 | `vw_trazabilidad_tb_inventory` | `tb_inventory` |
| 7 | `vw_trazabilidad_tb_orders` | `tb_orders` |
| 8 | `vw_trazabilidad_tb_payments` | `tb_payments` |
| 9 | `vw_trazabilidad_tb_people` | `tb_people` |
| 10 | `vw_trazabilidad_tb_products` | `tb_products` |
| 11 | `vw_trazabilidad_tb_reviews` | `tb_reviews` |
| 12 | `vw_trazabilidad_tb_roles` | `tb_roles` |
| 13 | `vw_trazabilidad_tb_shipments` | `tb_shipments` |
| 14 | `vw_trazabilidad_tb_suppliers` | `tb_suppliers` |
| 15 | `vw_trazabilidad_tb_transactions` | `tb_transactions` |
| 16 | `vw_trazabilidad_tb_users` | `tb_users` |
| 17 | `vw_trazabilidad_tb_warehouses` | `tb_warehouses` |
| 18 | `vw_trazabilidad_tbc_categories` | `tbc_categories` |
| 19 | `vw_trazabilidad_tbd_carts_products` | `tbd_carts_products` |
| 20 | `vw_trazabilidad_tbd_orders_products` | `tbd_orders_products` |
| 21 | `vw_trazabilidad_tbd_products_categories` | `tbd_products_categories` |
| 22 | `vw_trazabilidad_tbd_products_users_providers` | `tbd_products_users_providers` |
| 23 | `vw_trazabilidad_tbd_users_roles` | `tbd_users_roles` |
| 24 | `vw_trazabilidad_tbd_users_wishlist_products` | `tbd_users_wishlist_products` |
| 25 | `vw_productos_por_categoria` | Productos, categorías y subcategorías |

---

Generado el 12/11/2026 12:36 desde `db_test` · MySQL 8.0.36 · `tools/generar_documentacion.py`.
