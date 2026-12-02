--1_Atenciones veterinarias por animal y fecha

USE TrazHuella;
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IX_atencion_animal_fecha'
      AND object_id = OBJECT_ID('dbo.atencion_veterinaria')
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_atencion_animal_fecha
    ON dbo.atencion_veterinaria
    (
        id_animal,
        fecha_atencion DESC
    );

    PRINT 'Indice de atenciones creado correctamente.';
END
ELSE
BEGIN
    PRINT 'El indice de atenciones ya existe.';
END;
GO


-- Prueba: Consultar atenciones veterinarias del animal 1

SELECT
    id_atencion,
    id_animal,
    fecha_atencion,
    motivo_atencion,
    peso_kg
FROM dbo.atencion_veterinaria
WHERE id_animal = 1
ORDER BY fecha_atencion DESC;
GO


--2_Alertas por estado y fecha programada

USE TrazHuella;
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IX_alerta_estado_fecha'
      AND object_id = OBJECT_ID('dbo.alerta')
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_alerta_estado_fecha
    ON dbo.alerta
    (
        estado_alerta,
        fecha_programada
    );

    PRINT 'Indice de alertas creado correctamente.';
END
ELSE
BEGIN
    PRINT 'El indice de alertas ya existe.';
END;
GO

--Prueba: Consultar alertas pendientes cuya fecha ya llegó

SELECT
    id_alerta,
    tipo_alerta,
    canal,
    fecha_programada,
    estado_alerta
FROM dbo.alerta
WHERE estado_alerta = 'PENDIENTE'
  AND fecha_programada <= SYSDATETIME()
ORDER BY fecha_programada;
GO

--3_Tratamientos por fecha de próximo control

USE TrazHuella;
GO

-- INDICE 3
-- Optimizar búsqueda de tratamientos por próximo control

IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IX_tratamiento_proximo_control'
      AND object_id = OBJECT_ID('dbo.tratamiento')
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_tratamiento_proximo_control
    ON dbo.tratamiento
    (
        fecha_proximo_control
    )
    WHERE fecha_proximo_control IS NOT NULL;

    PRINT 'Indice de tratamientos creado correctamente.';
END
ELSE
BEGIN
    PRINT 'El indice de tratamientos ya existe.';
END;
GO

--Prueba: Consultar tratamientos con próximo control

SELECT
    id_tratamiento,
    tipo_tratamiento,
    fecha_inicio,
    fecha_proximo_control
FROM dbo.tratamiento
WHERE fecha_proximo_control IS NOT NULL
  AND fecha_proximo_control >= CONVERT(DATE, GETDATE())
ORDER BY fecha_proximo_control;
GO
