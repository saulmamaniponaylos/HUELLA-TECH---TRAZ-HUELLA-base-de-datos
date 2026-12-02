-- P1. registrar un gasto y dejarlo en la bitacora
CREATE OR ALTER PROCEDURE dbo.sp_registrar_gasto
    @id_albergue INT, @id_administrador INT, @id_comprobante INT,
    @categoria VARCHAR(15), @descripcion NVARCHAR(200), @monto DECIMAL(10,2)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF NOT EXISTS (SELECT 1 FROM administrador WHERE id_administrador = @id_administrador AND id_albergue = @id_albergue)
        THROW 50003, 'El administrador no pertenece a ese albergue.', 1;
    IF NOT EXISTS (SELECT 1 FROM comprobante WHERE id_comprobante = @id_comprobante)
        THROW 50004, 'El comprobante no existe.', 1;

    BEGIN TRANSACTION;
        INSERT INTO gasto (id_albergue, id_administrador_registro, id_comprobante, categoria, descripcion, monto)
        VALUES (@id_albergue, @id_administrador, @id_comprobante, @categoria, @descripcion, @monto);
        DECLARE @id_gasto INT = SCOPE_IDENTITY();

        INSERT INTO bitacora_auditoria (id_administrador, tabla_afectada, id_registro_modificado, accion, detalle_cambio)
        VALUES (@id_administrador, 'gasto', @id_gasto, 'INSERT',
                CONCAT(N'Gasto de ', @categoria, N' por S/ ', @monto, N' registrado'));
    COMMIT TRANSACTION;

    SELECT g.id_gasto, g.categoria, g.monto, b.id_auditoria, b.accion, b.fecha_hora
    FROM gasto g
    JOIN bitacora_auditoria b ON b.tabla_afectada = 'gasto' AND b.id_registro_modificado = g.id_gasto
    WHERE g.id_gasto = @id_gasto;
END;
GO
BEGIN TRANSACTION;
    EXEC dbo.sp_registrar_gasto @id_albergue = 1, @id_administrador = 1, @id_comprobante = 16,
         @categoria = 'ALIMENTO', @descripcion = N'Compra de alimento balanceado', @monto = 180.00;
ROLLBACK TRANSACTION;
GO

-- P2. generar un reporte y meterle los gastos del periodo
CREATE OR ALTER PROCEDURE dbo.sp_generar_reporte
    @id_albergue INT, @desde DATE, @hasta DATE,
    @id_donante INT = NULL, @observacion NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF @hasta < @desde
        THROW 50011, 'La fecha final no puede ser menor que la inicial.', 1;
    IF NOT EXISTS (SELECT 1 FROM gasto WHERE id_albergue = @id_albergue AND fecha_gasto BETWEEN @desde AND @hasta)
        THROW 50012, 'El albergue no tiene gastos en ese periodo.', 1;

    BEGIN TRANSACTION;
        INSERT INTO reporte (id_albergue, id_donante, periodo_inicio, periodo_fin, observacion)
        VALUES (@id_albergue, @id_donante, @desde, @hasta, ISNULL(@observacion, N'Reporte generado desde el sistema'));
        DECLARE @id_reporte INT = SCOPE_IDENTITY();

        INSERT INTO reporte_gasto (id_reporte, id_gasto)
        SELECT @id_reporte, id_gasto
        FROM gasto
        WHERE id_albergue = @id_albergue AND fecha_gasto BETWEEN @desde AND @hasta;
    COMMIT TRANSACTION;

    SELECT * FROM dbo.v_resumen_reporte WHERE id_reporte = @id_reporte;
END;
GO
BEGIN TRANSACTION;
    EXEC dbo.sp_generar_reporte @id_albergue = 1, @desde = '2025-02-01', @hasta = '2025-02-28';
ROLLBACK TRANSACTION;
GO

-- P3. buscar en la bitacora por tabla y rango de fechas (los filtros son opcionales)
CREATE OR ALTER PROCEDURE dbo.sp_consultar_bitacora
    @tabla VARCHAR(50) = NULL, @desde DATE = NULL, @hasta DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT id_auditoria, fecha_hora, administrador, albergue, tabla_afectada, accion,
           id_registro_modificado, detalle_cambio
    FROM dbo.v_bitacora_detalle
    WHERE (@tabla IS NULL OR tabla_afectada = @tabla)
      AND (@desde IS NULL OR fecha_hora >= @desde)
      AND (@hasta IS NULL OR fecha_hora < DATEADD(DAY, 1, @hasta))
    ORDER BY fecha_hora;
END;
GO
EXEC dbo.sp_consultar_bitacora @tabla = 'gasto', @desde = '2025-01-01', @hasta = '2025-12-31';
GO