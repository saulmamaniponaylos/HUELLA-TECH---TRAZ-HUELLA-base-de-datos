-- ============================================================================
-- SUBCONSULTAS - Módulo: Albergues, Administradores, Especies, Razas y Animales
-- Base de Datos: TrazHuella (SQL Server)
-- ============================================================================

/* Subconsulta 1 (Subconsulta correlacionada): Animales con peso mayor al promedio de su especie.
   Sirve para identificar mascotas que están por encima del peso medio registrado 
   para su misma especie (útil para control nutricional o clasificación por talla).*/
SELECT
    an.id_animal,
    an.nombre        AS nombre_animal,
    e.nombre_especie AS especie,
    r.nombre_raza    AS raza,
    an.peso_kg,
    al.nombre        AS albergue
FROM animal an
JOIN raza r      ON r.id_raza      = an.id_raza
JOIN especie e   ON e.id_especie   = r.id_especie
JOIN albergue al ON al.id_albergue = an.id_albergue
WHERE an.peso_kg > (
    SELECT AVG(an2.peso_kg)
    FROM animal an2
    JOIN raza r2 ON r2.id_raza = an2.id_raza
    WHERE r2.id_especie = e.id_especie
      AND an2.peso_kg IS NOT NULL
)
ORDER BY e.nombre_especie, an.peso_kg DESC;
GO


/* Subconsulta 2 (Con NOT EXISTS): Albergues sin animales en adopción.
   Sirve para detectar qué albergues activos no tienen actualmente ningún animal 
   listo con estado 'EN_ADOPCION' (ya sea porque están vacíos o en cuarentena/tratamiento).*/
SELECT
    al.id_albergue,
    al.nombre,
    al.distrito,
    al.correo,
    al.estado_albergue
FROM albergue al
WHERE NOT EXISTS (
    SELECT 1
    FROM animal an
    WHERE an.id_albergue   = al.id_albergue
      AND an.estado_animal = 'EN_ADOPCION'
)
ORDER BY al.nombre;
GO


/* Subconsulta 3 (Con NOT IN / NOT EXISTS): Razas sin ningún animal registrado.
   Sirve para limpiar o auditar el catálogo de razas y especies, mostrando 
   aquellas razas que aún no tienen ejemplares asociados en la tabla animal.*/
SELECT
    r.id_raza,
    e.nombre_especie AS especie,
    r.nombre_raza    AS raza,
    r.descripcion
FROM raza r
JOIN especie e ON e.id_especie = r.id_especie
WHERE r.id_raza NOT IN (
    SELECT DISTINCT an.id_raza
    FROM animal an
    WHERE an.id_raza IS NOT NULL
)
ORDER BY e.nombre_especie, r.nombre_raza;
GO
