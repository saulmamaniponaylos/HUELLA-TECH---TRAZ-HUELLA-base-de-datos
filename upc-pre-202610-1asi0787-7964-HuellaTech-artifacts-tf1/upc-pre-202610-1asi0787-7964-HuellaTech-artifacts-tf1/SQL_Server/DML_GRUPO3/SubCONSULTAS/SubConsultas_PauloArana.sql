USE TrazHuella;
GO

-- Adoptantes con más de una adopción
SELECT adp.id_adoptante,
       CONCAT(adp.nombres, ' ', adp.apellidos) AS adoptante,
       adp.documento_identidad,
       adp.distrito_residencia,
       (SELECT COUNT(*)
        FROM solicitud_adopcion s
        JOIN adopcion ad ON ad.id_solicitud = s.id_solicitud
        WHERE s.id_adoptante = adp.id_adoptante) AS total_adopciones
FROM adoptante adp
WHERE adp.id_adoptante IN (
    SELECT s.id_adoptante
    FROM solicitud_adopcion s
    JOIN adopcion ad ON ad.id_solicitud = s.id_solicitud
    GROUP BY s.id_adoptante
    HAVING COUNT(*) > 1
)
ORDER BY total_adopciones DESC, adoptante;
GO

-- Animales sin solicitudes
SELECT a.id_animal,
       a.nombre AS animal,
       e.nombre_especie AS especie,
       r.nombre_raza AS raza,
       al.nombre AS albergue,
       a.estado_animal
FROM animal a
JOIN raza r      ON r.id_raza      = a.id_raza
JOIN especie e   ON e.id_especie   = r.id_especie
JOIN albergue al ON al.id_albergue = a.id_albergue
WHERE NOT EXISTS (
    SELECT 1
    FROM solicitud_adopcion s
    WHERE s.id_animal = a.id_animal
)
ORDER BY al.nombre, a.nombre;
GO

-- Seguimientos con puntaje menor al promedio
SELECT sp.id_seguimiento,
       ad.numero_contrato,
       a.nombre AS animal,
       CONCAT(adp.nombres, ' ', adp.apellidos) AS adoptante,
       sp.fecha_reporte,
       sp.estado_salud,
       sp.puntaje_bienestar,
       (SELECT CAST(AVG(CAST(puntaje_bienestar AS DECIMAL(4,2))) AS DECIMAL(4,2))
        FROM seguimiento_post_adopcion
        WHERE puntaje_bienestar IS NOT NULL) AS promedio_general
FROM seguimiento_post_adopcion sp
JOIN adopcion ad          ON ad.id_adopcion   = sp.id_adopcion
JOIN solicitud_adopcion s ON s.id_solicitud   = ad.id_solicitud
JOIN adoptante adp        ON adp.id_adoptante = s.id_adoptante
JOIN animal a             ON a.id_animal      = ad.id_animal
WHERE sp.puntaje_bienestar < (
    SELECT AVG(CAST(puntaje_bienestar AS DECIMAL(4,2)))
    FROM seguimiento_post_adopcion
    WHERE puntaje_bienestar IS NOT NULL
)
ORDER BY sp.puntaje_bienestar ASC, sp.fecha_reporte DESC;
GO