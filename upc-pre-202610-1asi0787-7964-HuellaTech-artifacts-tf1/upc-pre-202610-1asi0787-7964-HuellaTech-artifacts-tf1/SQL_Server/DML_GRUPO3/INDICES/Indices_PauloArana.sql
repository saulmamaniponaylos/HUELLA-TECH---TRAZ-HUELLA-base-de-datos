USE TrazHuella;
GO

-- Índice en solicitud_adopcion(estado_solicitud)
IF EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_solicitud_adopcion_estado' AND object_id = OBJECT_ID(N'dbo.solicitud_adopcion'))
    DROP INDEX IX_solicitud_adopcion_estado ON dbo.solicitud_adopcion;
GO
CREATE NONCLUSTERED INDEX IX_solicitud_adopcion_estado
ON dbo.solicitud_adopcion (estado_solicitud); 
GO

-- Índice en adopcion(estado_adopcion)
IF EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_adopcion_estado' AND object_id = OBJECT_ID(N'dbo.adopcion'))
    DROP INDEX IX_adopcion_estado ON dbo.adopcion;
GO
CREATE NONCLUSTERED INDEX IX_adopcion_estado
ON dbo.adopcion (estado_adopcion);
GO

-- Índice compuesto en seguimiento_post_adopcion(estado_seguimiento, fecha_programada)
IF EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_seguimiento_estado_fecha' AND object_id = OBJECT_ID(N'dbo.seguimiento_post_adopcion'))
    DROP INDEX IX_seguimiento_estado_fecha ON dbo.seguimiento_post_adopcion;
GO
CREATE NONCLUSTERED INDEX IX_seguimiento_estado_fecha
ON dbo.seguimiento_post_adopcion (estado_seguimiento, fecha_programada);
GO

-- Verificación de índices creados
SELECT OBJECT_NAME(object_id) AS tabla, name AS indice, type_desc AS tipo
FROM sys.indexes
WHERE name IN (
    N'IX_solicitud_adopcion_estado',
    N'IX_adopcion_estado',
    N'IX_seguimiento_estado_fecha'
);
GO