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
   [ES] Problema: un club de lectura quiere premiar a sus lectores destacados, que cumplen
        DOS condiciones: leyeron más de 3 libros distintos y suman más de 500 páginas.
        Se pide reader_id, distinct_books y total_pages, de mayor a menor total de páginas.
   [EN] Problem: a book club wants to reward its top readers, who meet BOTH conditions:
        they read more than 3 distinct books and more than 500 pages in total.
        Return reader_id, distinct_books and total_pages, sorted by total pages, descending.
   ===================================================================================================== */

-- [ES] Consulta 1: resumen por lector en una CTE y filtro con WHERE.
-- [EN] Query 1: summary per reader in a CTE, filtered with WHERE.

WITH cte_readings AS (
    -- [ES] Cada fila es una sesión de lectura: un libro puede ocupar varias sesiones.
    -- [EN] Each row is a reading session: a book may take several sessions.
    SELECT *
    FROM (VALUES
        (501, 'Rayuela',      180),  -- [ES] repite Rayuela: 5 sesiones, 4 libros   [EN] repeats Rayuela: 5 sessions, 4 books
        (501, 'Ficciones',    120),
        (501, 'El Aleph',     110),
        (501, 'Pedro Páramo',  90),
        (501, 'Rayuela',      120),
        (502, 'Don Quijote',  200),  -- [ES] 5 sesiones, 3 libros: no cumple        [EN] 5 sessions, 3 books: not a match
        (502, 'Rayuela',      150),
        (502, 'Don Quijote',  180),
        (502, 'Ficciones',     90),
        (502, 'Don Quijote',   80),
        (503, 'Ficciones',    130),  -- [ES] límite exacto: 500 páginas, no cumple  [EN] exact boundary: 500 pages, not a match
        (503, 'El Aleph',     120),
        (503, 'Pedro Páramo', 100),
        (503, 'Rayuela',      150),
        (504, 'Don Quijote',  900),  -- [ES] 900 páginas de un libro: no cumple     [EN] 900 pages, one book: not a match
        (505, 'Ficciones',     80),  -- [ES] 5 libros, 350 páginas: no cumple       [EN] 5 books, 350 pages: not a match
        (505, 'El Aleph',      70),
        (505, 'Pedro Páramo',  60),
        (505, 'Doña Bárbara',  90),
        (505, 'Rayuela',       50),
        (506, 'Rayuela',      210),  -- [ES] un título sin registrar (NULL)         [EN] one unregistered title (NULL)
        (506, 'Ficciones',    140),
        (506, 'Doña Bárbara', 170),
        (506, NULL,           120),
        (507, 'Don Quijote',  300),  -- [ES] 5 libros, 810 páginas: cumple          [EN] 5 books, 810 pages: match
        (507, 'Rayuela',      160),
        (507, 'Ficciones',    110),
        (507, 'El Aleph',     100),
        (507, 'Doña Bárbara', 140)
    ) AS t(reader_id, book, pages)
),
cte_summary AS (
    -- [ES] Una fila por lector. COUNT(DISTINCT book) cuenta cada título una vez e ignora los NULL.
    -- [EN] One row per reader. COUNT(DISTINCT book) counts each title once and ignores NULLs.
    -- [ES] Prefiero COUNT(1) a COUNT(*) por velocidad; los gestores actuales hacen esa optimización.
    -- [EN] I prefer COUNT(1) over COUNT(*) for speed; current engines already make that optimization.
    SELECT
        reader_id,
        COUNT(1)             AS sessions,
        COUNT(DISTINCT book) AS distinct_books,
        SUM(pages)           AS total_pages
    FROM cte_readings
    GROUP BY reader_id
)
SELECT
    reader_id,
    distinct_books,
    total_pages
FROM cte_summary
WHERE distinct_books > 3
  AND total_pages > 500
ORDER BY total_pages DESC;

-- [ES] Consulta 2: el mismo resultado con HAVING, que filtra los grupos.
-- [ES] Una CTE existe para la instrucción que la sigue, por eso los datos se repiten.
-- [EN] Query 2: the same result with HAVING, which filters the groups.
-- [EN] A CTE only exists for the statement that follows it, so the data is repeated.

WITH cte_readings AS (
    -- [ES] Cada fila es una sesión de lectura: un libro puede ocupar varias sesiones.
    -- [EN] Each row is a reading session: a book may take several sessions.
    SELECT *
    FROM (VALUES
        (501, 'Rayuela',      180),  -- [ES] repite Rayuela: 5 sesiones, 4 libros   [EN] repeats Rayuela: 5 sessions, 4 books
        (501, 'Ficciones',    120),
        (501, 'El Aleph',     110),
        (501, 'Pedro Páramo',  90),
        (501, 'Rayuela',      120),
        (502, 'Don Quijote',  200),  -- [ES] 5 sesiones, 3 libros: no cumple        [EN] 5 sessions, 3 books: not a match
        (502, 'Rayuela',      150),
        (502, 'Don Quijote',  180),
        (502, 'Ficciones',     90),
        (502, 'Don Quijote',   80),
        (503, 'Ficciones',    130),  -- [ES] límite exacto: 500 páginas, no cumple  [EN] exact boundary: 500 pages, not a match
        (503, 'El Aleph',     120),
        (503, 'Pedro Páramo', 100),
        (503, 'Rayuela',      150),
        (504, 'Don Quijote',  900),  -- [ES] 900 páginas de un libro: no cumple     [EN] 900 pages, one book: not a match
        (505, 'Ficciones',     80),  -- [ES] 5 libros, 350 páginas: no cumple       [EN] 5 books, 350 pages: not a match
        (505, 'El Aleph',      70),
        (505, 'Pedro Páramo',  60),
        (505, 'Doña Bárbara',  90),
        (505, 'Rayuela',       50),
        (506, 'Rayuela',      210),  -- [ES] un título sin registrar (NULL)         [EN] one unregistered title (NULL)
        (506, 'Ficciones',    140),
        (506, 'Doña Bárbara', 170),
        (506, NULL,           120),
        (507, 'Don Quijote',  300),  -- [ES] 5 libros, 810 páginas: cumple          [EN] 5 books, 810 pages: match
        (507, 'Rayuela',      160),
        (507, 'Ficciones',    110),
        (507, 'El Aleph',     100),
        (507, 'Doña Bárbara', 140)
    ) AS t(reader_id, book, pages)
)
SELECT
    reader_id,
    COUNT(DISTINCT book) AS distinct_books,
    SUM(pages)           AS total_pages
FROM cte_readings
GROUP BY reader_id
HAVING COUNT(DISTINCT book) > 3
   AND SUM(pages) > 500
ORDER BY total_pages DESC;
