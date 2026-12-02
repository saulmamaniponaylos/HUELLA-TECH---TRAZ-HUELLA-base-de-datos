--1_Proximos controles médicos (C11)

CREATE OR ALTER VIEW dbo.vw_proximos_controles
AS
SELECT
    t.id_tratamiento,
    a.nombre AS animal,
    al.nombre AS albergue,
    t.tipo_tratamiento,
    t.fecha_proximo_control,
    CASE
        WHEN EXISTS (
            SELECT 1
            FROM alerta x
            WHERE x.id_tratamiento = t.id_tratamiento
        )
        THEN 'CON ALERTA'
        ELSE 'SIN ALERTA'
    END AS alerta_programada
FROM tratamiento t
JOIN diagnostico d
    ON d.id_diagnostico = t.id_diagnostico
JOIN atencion_veterinaria av
    ON av.id_atencion = d.id_atencion
JOIN animal a
    ON a.id_animal = av.id_animal
JOIN albergue al
    ON al.id_albergue = a.id_albergue
WHERE t.fecha_proximo_control IS NOT NULL;
GO

-- Consultar la vista
SELECT *
FROM dbo.vw_proximos_controles
ORDER BY fecha_proximo_control;



--2_Historial clínico de animales

CREATE OR ALTER VIEW dbo.vw_historial_clinico
AS
SELECT
    a.id_animal,
    a.nombre AS nombre_animal,
    av.id_atencion,
    av.fecha_atencion,
    av.motivo_atencion,
    av.peso_kg,
    CONCAT(v.nombres, ' ', v.apellidos)
        AS veterinario,
    d.id_diagnostico,
    d.descripcion AS diagnostico,
    d.observaciones,
    t.id_tratamiento,
    t.tipo_tratamiento,
    t.medicamento,
    t.indicaciones,
    t.fecha_inicio,
    t.fecha_fin,
    t.fecha_proximo_control
FROM animal a
INNER JOIN atencion_veterinaria av
    ON a.id_animal = av.id_animal
INNER JOIN veterinario v
    ON av.id_veterinario = v.id_veterinario
LEFT JOIN diagnostico d
    ON av.id_atencion = d.id_atencion
LEFT JOIN tratamiento t
    ON d.id_diagnostico = t.id_diagnostico;
GO

-- Consultar todo el historial clínico
SELECT *
FROM dbo.vw_historial_clinico
ORDER BY fecha_atencion DESC;

-- Consultar el historial del animal 1
SELECT *
FROM dbo.vw_historial_clinico
WHERE id_animal = 1
ORDER BY fecha_atencion DESC;



--3_Alertas pendientes


CREATE OR ALTER VIEW dbo.vw_alertas_pendientes
AS
SELECT
    al.id_alerta,
    al.id_tratamiento,
    a.id_animal,
    a.nombre AS nombre_animal,
    al.tipo_alerta,
    al.canal,
    al.mensaje,
    al.fecha_programada,
    al.estado_alerta,
    ad.id_administrador,
    CONCAT(ad.nombres, ' ', ad.apellidos)
        AS administrador
FROM alerta al
LEFT JOIN tratamiento t
    ON al.id_tratamiento = t.id_tratamiento
LEFT JOIN diagnostico d
    ON t.id_diagnostico = d.id_diagnostico
LEFT JOIN atencion_veterinaria av
    ON d.id_atencion = av.id_atencion
LEFT JOIN animal a
    ON av.id_animal = a.id_animal
LEFT JOIN administrador ad
    ON al.id_administrador = ad.id_administrador
WHERE al.estado_alerta = 'PENDIENTE';
GO

-- Consultar todas las alertas pendientes
SELECT *
FROM dbo.vw_alertas_pendientes
ORDER BY fecha_programada;

-- Consultar alertas cuya fecha ya llegó
SELECT *
FROM dbo.vw_alertas_pendientes
WHERE fecha_programada <= SYSDATETIME()
ORDER BY fecha_programada;
