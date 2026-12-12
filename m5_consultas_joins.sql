USE Ventas_Tech_DB;

SELECT TOP 5 * FROM dbo.ventas;
SELECT TOP 5 * FROM dbo.clientes;
SELECT TOP 5 * FROM dbo.productos;
SELECT TOP 5 * FROM dbo.categorias;

USE Ventas_Tech_DB;
GO

-- Consulta 1: Vista base del proyecto (INNER JOIN)
-- Propósito: Cruzar ventas, clientes, productos y categorías en una vista única enriquecida para el análisis y el dashboard de Power BI.
SELECT
    v.id_venta,
    v.fecha_venta,
    c.id_cliente,
    c.nombre AS nombre_cliente,
    c.ciudad,
    p.id_producto,
    p.nombre_producto,
    cat.nombre_categoria,
    v.cantidad,
    v.precio_unitario,
    CAST(v.cantidad * v.precio_unitario AS DECIMAL(12, 2)) AS total_venta
FROM dbo.ventas AS v
INNER JOIN dbo.clientes AS c
    ON v.id_cliente = c.id_cliente
INNER JOIN dbo.productos AS p
    ON v.id_producto = p.id_producto
INNER JOIN dbo.categorias AS cat
    ON p.id_categoria = cat.id_categoria
ORDER BY v.fecha_venta, v.id_venta;
-- Hallazgo: Las ventas registradas cruzan correctamente con clientes, productos y categorías, entregando el detalle por transacción y el monto total por ítem para agrupar por ciudad o categoría en Power BI.

-- Consulta 2: Clientes sin ventas (LEFT JOIN)
-- Propósito: Detectar clientes registrados que aún no realizaron compras para que el área de CRM pueda activar campañas de captación o reenganche.
SELECT
    c.nombre,
    c.email,
    c.fecha_registro
FROM dbo.clientes AS c
LEFT JOIN dbo.ventas AS v
    ON c.id_cliente = v.id_cliente
WHERE v.id_venta IS NULL
ORDER BY c.fecha_registro, c.nombre;
-- Hallazgo: 0 clientes registrados están sin compras; el 100% de los clientes cargados ya compró al menos una vez, por lo que CRM no necesita campañas de primera compra sobre este lote y puede enfocarse en fidelización o recompra.

-- Consulta 3: Productos sin ventas (LEFT JOIN)
-- Propósito: Identificar productos del catálogo sin ventas registradas para que el área de producto evalúe rotación, visibilidad o catálogo.
SELECT
    p.nombre_producto,
    cat.nombre_categoria,
    p.precio
FROM dbo.productos AS p
INNER JOIN dbo.categorias AS cat
    ON p.id_categoria = cat.id_categoria
LEFT JOIN dbo.ventas AS v
    ON p.id_producto = v.id_producto
WHERE v.id_venta IS NULL
ORDER BY p.nombre_producto;
-- Hallazgo: 0 productos del catálogo están sin ventas; todos los productos cargados registraron al menos una venta, por lo que el área de producto no detecta artículos sin rotación en este lote y puede enfocarse en analizar volumen, stock y márgenes.

-- Consulta 4: Consolidado por canal (UNION ALL)
-- Propósito: Consolidar dos segmentos de ventas mediante UNION ALL con una columna literal de origen para comparar el monto total por canal.
SELECT
    canal,
    CAST(SUM(total) AS DECIMAL(12, 2)) AS total_canal
FROM (
    SELECT
        fecha_venta,
        cantidad * precio_unitario AS total,
        'Canal Principal (05-09 Mar)' AS canal
    FROM dbo.ventas
    WHERE fecha_venta BETWEEN '2024-03-05' AND '2024-03-09'
    UNION ALL
    SELECT
        fecha_venta,
        cantidad * precio_unitario AS total,
        'Canal Secundario (10-15 Mar)' AS canal
    FROM dbo.ventas
    WHERE fecha_venta BETWEEN '2024-03-10' AND '2024-03-15'
) AS consolidado
GROUP BY canal
ORDER BY total_canal DESC;
-- Hallazgo: Canal Principal (05-09 Mar) lidera levemente con 3230.00 frente a los 3214.00 de Canal Secundario (10-15 Mar) (una diferencia de 16.00), mostrando un rendimiento muy equilibrado entre ambos tramos.