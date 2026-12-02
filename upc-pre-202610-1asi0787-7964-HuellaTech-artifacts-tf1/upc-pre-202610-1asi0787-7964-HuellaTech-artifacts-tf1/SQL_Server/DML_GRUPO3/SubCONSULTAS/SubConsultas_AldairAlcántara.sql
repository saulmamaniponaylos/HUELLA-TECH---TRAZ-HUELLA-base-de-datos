-- SUBCONSULTAS 


/* Subconsulta 1: Veterinarios con más especialidades que el promedio */
SELECT
    v.id_veterinario,
    v.numero_colegiatura,
    v.nombres + N' ' + v.apellidos AS veterinario,
    COUNT(ve.id_especialidad)      AS total_especialidades
FROM veterinario v
JOIN veterinario_especialidad ve ON ve.id_veterinario = v.id_veterinario
GROUP BY v.id_veterinario, v.numero_colegiatura, v.nombres, v.apellidos
HAVING COUNT(ve.id_especialidad) > (
    SELECT AVG(CAST(t.cant AS DECIMAL(10,2)))
    FROM (
        SELECT COUNT(*) AS cant
        FROM veterinario_especialidad
        GROUP BY id_veterinario
    ) AS t
)
ORDER BY total_especialidades DESC, v.id_veterinario;
GO


/* Subconsulta 2: Clínicas veterinarias que aún no tienen convenio con ningún albergue */
SELECT
    c.id_clinica,
    c.nombre,
    c.distrito,
    c.telefono
FROM clinica_veterinaria c
WHERE NOT EXISTS (
    SELECT 1
    FROM clinica_albergue ca
    WHERE ca.id_clinica = c.id_clinica
)
ORDER BY c.id_clinica;
GO


/* Subconsulta 3: Especialidades que aún no tienen ningún veterinario acreditado */
SELECT
    e.id_especialidad,
    e.nombre_especialidad,
    e.descripcion
FROM especialidad e
WHERE NOT EXISTS (
    SELECT 1
    FROM veterinario_especialidad ve
    WHERE ve.id_especialidad = e.id_especialidad
)
ORDER BY e.id_especialidad;
GO