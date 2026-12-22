/* =====================================================================================================
   [ES] AVISO IMPORTANTE – NOMBRES FICTICIOS Y USO PEDAGÓGICO ÚNICAMENTE
   -----------------------------------------------------------------------------------------------------
   Los nombres, rutas, entidades, tablas, columnas y ejemplos utilizados en este script son TOTALMENTE 
   FICTICIOS. Cualquier parecido con personas, empresas, bases de datos o entornos reales es pura 
   coincidencia.
   Este script se proporciona EXCLUSIVAMENTE con fines pedagógicos y demostrativos. 
   NO debe ejecutarse en ambientes de producción bajo ninguna circunstancia.
   =====================================================================================================
   [EN] IMPORTANT NOTICE – FICTIONAL NAMES AND EDUCATIONAL USE ONLY
   -----------------------------------------------------------------------------------------------------
   All names, paths, entities, tables, columns, and examples in this script are COMPLETELY FICTIONAL.
   This script is for EDUCATIONAL PURPOSES ONLY and MUST NOT be executed in production environments.
   ===================================================================================================== */

-- [EN] Runs in SQL Server
-- [ES] Funciona en SQL Server

/* =====================================================================================================
   [ES] Problema: un portal en línea quiere saber qué clientes compraron productos relacionados
        con 30 días o menos de diferencia, sin importar cuál compraron primero.
   [EN] Problem: an online store wants to know which customers bought related products
        30 days apart or less, regardless of which one came first.
   ===================================================================================================== */

-- [ES] Consulta 1: todas las compras relacionadas.
-- [EN] Query 1: every related purchase.

WITH cte_combinaciones AS (
    -- [ES] Productos relacionados, en ambos sentidos: no importa cuál se compró primero.
    -- [EN] Related products, in both directions: it does not matter which was bought first.
    SELECT *
    FROM (VALUES
        ('Pincel',  'Pintura'),
        ('Pintura', 'Pincel'),
        ('Lápiz',   'Libreta'),
        ('Libreta', 'Lápiz'),
        ('Tijera',  'Papel'),
        ('Papel',   'Tijera')
    ) AS t(producto_a, producto_b)
),
cte_pares AS (
    -- [ES] Lápiz y Libreta = Libreta y Lápiz: ordeno los nombres y DISTINCT deja un solo par.
    -- [EN] Lápiz and Libreta = Libreta and Lápiz: names are sorted and DISTINCT keeps one pair.
    SELECT DISTINCT
        CASE WHEN producto_a < producto_b THEN producto_a ELSE producto_b END AS producto_a,
        CASE WHEN producto_a < producto_b THEN producto_b ELSE producto_a END AS producto_b
    FROM cte_combinaciones
),
cte_compras AS (
    -- [ES] Compras de cada cliente.
    -- [EN] Purchases of each customer.
    SELECT
        cliente_id,
        producto,
        CAST(fecha_compra AS DATE) AS fecha_compra
    FROM (VALUES
        (401, 'Pincel',  '2026-01-10'),  -- [ES] 18 días               [EN] 18 days
        (401, 'Pintura', '2026-01-28'),
        (402, 'Lápiz',   '2026-02-02'),  -- [ES] 45 días: no cumple    [EN] 45 days: not a match
        (402, 'Libreta', '2026-03-19'),
        (403, 'Libreta', '2026-04-06'),  -- [ES] orden inverso         [EN] reversed order
        (403, 'Lápiz',   '2026-04-28'),
        (404, 'Lápiz',   '2026-05-01'),  -- [ES] límite exacto: 30     [EN] exact boundary: 30
        (404, 'Libreta', '2026-05-31'),
        (405, 'Pincel',  '2026-06-03'),  -- [ES] no son combinación    [EN] not a combination
        (405, 'Papel',   '2026-06-10'),
        (406, 'Pintura', '2026-07-01'),  -- [ES] compra repetida       [EN] repeated purchase
        (406, 'Pintura', '2026-07-15'),
        (406, 'Pincel',  '2026-07-20'),
        (407, 'Tijera',  '2026-08-03'),  -- [ES] 12 días               [EN] 12 days
        (407, 'Papel',   '2026-08-15')
    ) AS t(cliente_id, producto, fecha_compra)
)
SELECT
    a.cliente_id,
    p.producto_a,
    p.producto_b,
    a.fecha_compra AS fecha_a,
    b.fecha_compra AS fecha_b,
    -- [ES] ABS: el producto_b pudo comprarse antes que el producto_a.
    -- [EN] ABS: producto_b may have been bought before producto_a.
    ABS(DATEDIFF(DAY, a.fecha_compra, b.fecha_compra)) AS dias_entre
FROM cte_pares AS p
JOIN cte_compras AS a
    ON a.producto = p.producto_a
JOIN cte_compras AS b
    ON  b.producto = p.producto_b
    AND b.cliente_id = a.cliente_id
WHERE ABS(DATEDIFF(DAY, a.fecha_compra, b.fecha_compra)) <= 30
ORDER BY a.cliente_id, fecha_a, fecha_b;

-- [ES] Consulta 2: una sola fila por cliente y combinación, con la menor distancia en días.
-- [ES] Una CTE solo existe para la instrucción que la sigue, por eso se repite aquí.
-- [EN] Query 2: a single row per customer and combination, with the shortest distance in days.
-- [EN] A CTE only exists for the statement that follows it, so it is repeated here.

WITH cte_combinaciones AS (
    -- [ES] Productos relacionados, en ambos sentidos: no importa cuál se compró primero.
    -- [EN] Related products, in both directions: it does not matter which was bought first.
    SELECT *
    FROM (VALUES
        ('Pincel',  'Pintura'),
        ('Pintura', 'Pincel'),
        ('Lápiz',   'Libreta'),
        ('Libreta', 'Lápiz'),
        ('Tijera',  'Papel'),
        ('Papel',   'Tijera')
    ) AS t(producto_a, producto_b)
),
cte_pares AS (
    -- [ES] Lápiz y Libreta = Libreta y Lápiz: ordeno los nombres y DISTINCT deja un solo par.
    -- [EN] Lápiz and Libreta = Libreta and Lápiz: names are sorted and DISTINCT keeps one pair.
    SELECT DISTINCT
        CASE WHEN producto_a < producto_b THEN producto_a ELSE producto_b END AS producto_a,
        CASE WHEN producto_a < producto_b THEN producto_b ELSE producto_a END AS producto_b
    FROM cte_combinaciones
),
cte_compras AS (
    -- [ES] Compras de cada cliente.
    -- [EN] Purchases of each customer.
    SELECT
        cliente_id,
        producto,
        CAST(fecha_compra AS DATE) AS fecha_compra
    FROM (VALUES
        (401, 'Pincel',  '2026-01-10'),  -- [ES] 18 días               [EN] 18 days
        (401, 'Pintura', '2026-01-28'),
        (402, 'Lápiz',   '2026-02-02'),  -- [ES] 45 días: no cumple    [EN] 45 days: not a match
        (402, 'Libreta', '2026-03-19'),
        (403, 'Libreta', '2026-04-06'),  -- [ES] orden inverso         [EN] reversed order
        (403, 'Lápiz',   '2026-04-28'),
        (404, 'Lápiz',   '2026-05-01'),  -- [ES] límite exacto: 30     [EN] exact boundary: 30
        (404, 'Libreta', '2026-05-31'),
        (405, 'Pincel',  '2026-06-03'),  -- [ES] no son combinación    [EN] not a combination
        (405, 'Papel',   '2026-06-10'),
        (406, 'Pintura', '2026-07-01'),  -- [ES] compra repetida       [EN] repeated purchase
        (406, 'Pintura', '2026-07-15'),
        (406, 'Pincel',  '2026-07-20'),
        (407, 'Tijera',  '2026-08-03'),  -- [ES] 12 días               [EN] 12 days
        (407, 'Papel',   '2026-08-15')
    ) AS t(cliente_id, producto, fecha_compra)
)
SELECT
    a.cliente_id,
    p.producto_a,
    p.producto_b,
    MIN(ABS(DATEDIFF(DAY, a.fecha_compra, b.fecha_compra))) AS dias_minimos
FROM cte_pares AS p
JOIN cte_compras AS a
    ON a.producto = p.producto_a
JOIN cte_compras AS b
    ON  b.producto = p.producto_b
    AND b.cliente_id = a.cliente_id
WHERE ABS(DATEDIFF(DAY, a.fecha_compra, b.fecha_compra)) <= 30
GROUP BY a.cliente_id, p.producto_a, p.producto_b
ORDER BY a.cliente_id, p.producto_a;
