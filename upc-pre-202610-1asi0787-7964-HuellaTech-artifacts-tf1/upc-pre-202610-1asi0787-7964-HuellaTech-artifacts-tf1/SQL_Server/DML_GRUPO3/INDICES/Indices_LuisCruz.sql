/* Índice 1: donaciones por albergue y fecha */
CREATE NONCLUSTERED INDEX IX_donacion_albergue_fecha
ON dbo.donacion (id_albergue, fecha_donacion)
INCLUDE (tipo_donacion, monto);
GO

/* Índice 2: donaciones por donante */
CREATE NONCLUSTERED INDEX IX_donacion_donante
ON dbo.donacion (id_donante)
INCLUDE (id_albergue, tipo_donacion, monto);
GO

/* Índice 3: comprobantes por tipo y fecha de emisión */
CREATE NONCLUSTERED INDEX IX_comprobante_tipo_fecha
ON dbo.comprobante (tipo_comprobante, fecha_emision)
INCLUDE (numero_comprobante, monto);
GO
