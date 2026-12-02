-- I1. para buscar gastos de un albergue por fechas
DROP INDEX IF EXISTS IX_gasto_albergue_fecha ON gasto;
CREATE NONCLUSTERED INDEX IX_gasto_albergue_fecha
    ON gasto (id_albergue, fecha_gasto)
    INCLUDE (categoria, monto);
GO
SELECT id_gasto, categoria, monto FROM gasto
WHERE id_albergue = 1 AND fecha_gasto BETWEEN '2025-01-01' AND '2025-12-31';
GO

-- I2. para filtrar la bitacora por tabla y fecha
DROP INDEX IF EXISTS IX_bitacora_tabla_fecha ON bitacora_auditoria;
CREATE NONCLUSTERED INDEX IX_bitacora_tabla_fecha
    ON bitacora_auditoria (tabla_afectada, fecha_hora)
    INCLUDE (accion, id_registro_modificado);
GO
SELECT id_auditoria, accion, fecha_hora FROM bitacora_auditoria
WHERE tabla_afectada = 'gasto' AND fecha_hora >= '2025-01-01';
GO

-- I3. para listar los reportes de un albergue por periodo
DROP INDEX IF EXISTS IX_reporte_albergue_periodo ON reporte;
CREATE NONCLUSTERED INDEX IX_reporte_albergue_periodo
    ON reporte (id_albergue, periodo_inicio, periodo_fin);
GO
SELECT id_reporte, periodo_inicio, periodo_fin FROM reporte
WHERE id_albergue = 1 ORDER BY periodo_inicio;
GO