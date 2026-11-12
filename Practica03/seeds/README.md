# Seeds — Práctica 03 (240107)

Esta carpeta solo documenta el origen de los catálogos. Los archivos grandes **no** se
duplican en el repositorio.

| Origen | Uso |
|---|---|
| `categorias_ecommerce_100.csv` (repositorio del profesor) | 100 categorías y subcategorías importadas a `tbc_categories`; la jerarquía se resuelve con `sup_id_category`. |
| Catálogos generados por `scripts/07_datos_base.sql` | 30 países, 20 proveedores, 5 almacenes, 5 paqueterías y 8 cupones. |
| Datos sintéticos de `scripts/09_*.sql`, `10_*.sql`, `11_*.sql` y `12_*.sql` | 7,500 usuarios, 7,000 productos, direcciones y 400 operaciones comerciales. |

La relación N:M producto–categoría no requiere un CSV: `sp_generar_productos` asigna cada
producto a una categoría/subcategoría existente y garantiza al menos cinco productos por
categoría. El reparto final se comprueba con `vw_productos_por_categoria`.

Referencia del profesor:
<https://github.com/MTI-MarcoRH/Praticas_BDN_MATRICULA/tree/Practica03>
