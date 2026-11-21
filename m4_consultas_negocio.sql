USE Ventas_Tech_DB;
GO

-- ============================================================================
-- Consulta 1: Resumen ejecutivo mensual
-- ============================================================================
SELECT
    MONTH(fecha_venta) AS mes,
    SUM(cantidad * precio_unitario) AS total_facturado,
    COUNT(*) AS cantidad_pedidos,
    AVG(cantidad * precio_unitario) AS ticket_promedio
FROM ventas
GROUP BY MONTH(fecha_venta)
ORDER BY mes;

-- ============================================================================
-- Consulta 2: Ranking de productos (Top 5)
-- ============================================================================
SELECT TOP 5
    id_producto,
    SUM(cantidad) AS unidades_vendidas,
    SUM(cantidad * precio_unitario) AS total_facturado
FROM ventas
GROUP BY id_producto
ORDER BY total_facturado DESC;

-- ============================================================================
-- Consulta 3: Clientes recurrentes
-- ============================================================================
SELECT
    id_cliente,
    COUNT(*) AS cantidad_pedidos,
    SUM(cantidad * precio_unitario) AS total_gastado
FROM ventas
GROUP BY id_cliente
HAVING COUNT(*) > 1
ORDER BY total_gastado DESC;

-- ============================================================================
-- Consulta 4: Productos por encima / por debajo del promedio
-- ============================================================================
WITH facturacion_por_producto AS (
    SELECT
        id_producto,
        SUM(cantidad * precio_unitario) AS total_producto
    FROM ventas
    GROUP BY id_producto
)
SELECT
    id_producto,
    total_producto AS total_facturado,
    CASE
        WHEN total_producto > (
            SELECT AVG(total_producto)
            FROM facturacion_por_producto
        ) THEN 'Por encima'
        ELSE 'Por debajo'
    END AS comparacion_promedio
FROM facturacion_por_producto
ORDER BY total_producto DESC;

-- ============================================================================
-- Bloque de cierre — Hallazgos de negocio
-- ============================================================================
-- 1. Concentración de facturación: En marzo de 2024 se facturaron $6444.00 en 10 pedidos (ticket promedio de $644.40), y el producto 1 concentra el 55.87% del total ($3600.00 con solo 3 unidades vendidas).
-- 2. Volumen vs. ingresos: El producto 2 es el más vendido en unidades (13 unidades), pero ocupa el 5.° puesto en facturación ($364.00) y queda 'Por debajo' del promedio general por producto ($1074.00).
-- 3. Recurrencia y concentración de clientes: Los 5 clientes registrados son recurrentes (2 pedidos cada uno), y entre el cliente 1 ($2640.00) y el cliente 5 ($2100.00) generan el 73.56% de los ingresos totales.