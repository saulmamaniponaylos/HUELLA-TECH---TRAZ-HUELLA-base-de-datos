-- V1. cuanto gasta cada albergue por categoria
CREATE OR ALTER VIEW dbo.v_gastos_categoria_albergue
AS
SELECT al.id_albergue, al.nombre AS albergue, g.categoria,
       COUNT(*) AS cantidad_gastos,
       SUM(g.monto) AS total_gastado
FROM gasto g
JOIN albergue al ON al.id_albergue = g.id_albergue
GROUP BY al.id_albergue, al.nombre, g.categoria;
GO
SELECT * FROM dbo.v_gastos_categoria_albergue ORDER BY albergue, total_gastado DESC;
GO

-- V2. resumen de cada reporte: periodo, a quien va y cuanto suma
CREATE OR ALTER VIEW dbo.v_resumen_reporte
AS
SELECT r.id_reporte, al.nombre AS albergue,
       ISNULL(d.nombre, N'Reporte general') AS donante,
       r.periodo_inicio, r.periodo_fin,
       COUNT(rg.id_gasto) AS cantidad_gastos,
       ISNULL(SUM(g.monto), 0) AS total_reportado
FROM reporte r
JOIN albergue al          ON al.id_albergue = r.id_albergue
LEFT JOIN donante d       ON d.id_donante   = r.id_donante
LEFT JOIN reporte_gasto rg ON rg.id_reporte = r.id_reporte
LEFT JOIN gasto g         ON g.id_gasto     = rg.id_gasto
GROUP BY r.id_reporte, al.nombre, d.nombre, r.periodo_inicio, r.periodo_fin;
GO
SELECT * FROM dbo.v_resumen_reporte ORDER BY id_reporte;
GO

-- V3. bitacora con el nombre del admin y su albergue
CREATE OR ALTER VIEW dbo.v_bitacora_detalle
AS
SELECT b.id_auditoria, b.fecha_hora,
       CONCAT(ad.nombres, ' ', ad.apellidos) AS administrador,
       al.nombre AS albergue,
       b.tabla_afectada, b.accion, b.id_registro_modificado, b.detalle_cambio
FROM bitacora_auditoria b
JOIN administrador ad ON ad.id_administrador = b.id_administrador
JOIN albergue al      ON al.id_albergue      = ad.id_albergue;
GO
SELECT * FROM dbo.v_bitacora_detalle ORDER BY fecha_hora DESC;
GO