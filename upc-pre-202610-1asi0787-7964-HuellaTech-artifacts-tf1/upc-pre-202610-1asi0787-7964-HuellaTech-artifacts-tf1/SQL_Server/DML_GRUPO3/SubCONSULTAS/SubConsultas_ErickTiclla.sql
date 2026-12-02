--1_Animales sin atención en los últimos 6 meses

USE TrazHuella;
GO

SELECT
    a.id_animal,
    a.nombre AS nombre_animal,
    a.estado_animal,
    a.fecha_ingreso,
    a.peso_kg,
    al.nombre AS nombre_albergue
FROM dbo.animal a
INNER JOIN dbo.albergue al
    ON a.id_albergue = al.id_albergue
WHERE NOT EXISTS
(
    SELECT 1
    FROM dbo.atencion_veterinaria av
    WHERE av.id_animal = a.id_animal
      AND av.fecha_atencion >= DATEADD(
          MONTH, -6, CONVERT(DATE, GETDATE())
      )
)
ORDER BY a.nombre;
GO

--2_Veterinarios con más atenciones que el promedio

USE TrazHuella;
GO

SELECT
    v.id_veterinario,
    v.nombres,
    v.apellidos,
    v.numero_colegiatura,
    COUNT(av.id_atencion) AS total_atenciones
FROM dbo.veterinario v
LEFT JOIN dbo.atencion_veterinaria av
    ON v.id_veterinario = av.id_veterinario
GROUP BY
    v.id_veterinario,
    v.nombres,
    v.apellidos,
    v.numero_colegiatura
HAVING COUNT(av.id_atencion) >
(
    SELECT AVG(CAST(cantidad AS DECIMAL(10,2)))
    FROM
    (
        SELECT
            v2.id_veterinario,
            COUNT(av2.id_atencion) AS cantidad
        FROM dbo.veterinario v2
        LEFT JOIN dbo.atencion_veterinaria av2
            ON v2.id_veterinario = av2.id_veterinario
        GROUP BY v2.id_veterinario
    ) AS promedio_veterinarios
)
ORDER BY total_atenciones DESC;
GO

--3_Tratamientos sin alerta

USE TrazHuella;
GO

SELECT
    t.id_tratamiento,
    a.id_animal,
    a.nombre AS nombre_animal,
    t.tipo_tratamiento,
    t.motivo,
    t.fecha_inicio,
    t.fecha_proximo_control
FROM dbo.tratamiento t
INNER JOIN dbo.diagnostico d
    ON t.id_diagnostico = d.id_diagnostico
INNER JOIN dbo.atencion_veterinaria av
    ON d.id_atencion = av.id_atencion
INNER JOIN dbo.animal a
    ON av.id_animal = a.id_animal
WHERE t.fecha_proximo_control IS NOT NULL
  AND NOT EXISTS
  (
      SELECT 1
      FROM dbo.alerta al
      WHERE al.id_tratamiento = t.id_tratamiento
  )
ORDER BY t.fecha_proximo_control;
GO
