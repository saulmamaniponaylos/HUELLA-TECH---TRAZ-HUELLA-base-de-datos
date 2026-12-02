-- TR1. registrar el comprobante y el gasto juntos, si algo falla no se guarda nada
BEGIN TRY
    BEGIN TRANSACTION;
        INSERT INTO comprobante (tipo_comprobante, numero_comprobante, fecha_emision, monto)
        VALUES ('FACTURA', 'F001-000100', '2025-12-01', 250.00);
        DECLARE @id_comprobante INT = SCOPE_IDENTITY();

        INSERT INTO gasto (id_albergue, id_administrador_registro, id_comprobante, fecha_gasto, categoria, descripcion, monto)
        VALUES (1, 1, @id_comprobante, '2025-12-01', 'ALIMENTO', N'Compra de croquetas para diciembre', 250.00);
    COMMIT TRANSACTION;
    PRINT 'Comprobante y gasto registrados';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT CONCAT('No se registro nada: ', ERROR_MESSAGE());
END CATCH;
GO
SELECT g.id_gasto, g.descripcion, g.monto, c.numero_comprobante
FROM gasto g JOIN comprobante c ON c.id_comprobante = g.id_comprobante
WHERE c.numero_comprobante = 'F001-000100';
GO

-- TR2. armar el reporte de diciembre con sus gastos
BEGIN TRY
    BEGIN TRANSACTION;
        INSERT INTO reporte (id_albergue, id_donante, periodo_inicio, periodo_fin, observacion)
        VALUES (1, NULL, '2025-12-01', '2025-12-31', N'Reporte de diciembre 2025');
        DECLARE @id_reporte INT = SCOPE_IDENTITY();

        INSERT INTO reporte_gasto (id_reporte, id_gasto)
        SELECT @id_reporte, id_gasto
        FROM gasto
        WHERE id_albergue = 1 AND fecha_gasto BETWEEN '2025-12-01' AND '2025-12-31';

        IF @@ROWCOUNT = 0
            THROW 50015, 'No hay gastos en ese periodo, se cancela el reporte.', 1;
    COMMIT TRANSACTION;
    PRINT 'Reporte generado';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT CONCAT('Reporte cancelado: ', ERROR_MESSAGE());
END CATCH;
GO
SELECT * FROM dbo.v_resumen_reporte WHERE periodo_inicio = '2025-12-01' AND albergue LIKE '%Miraflores';
GO

-- TR3. anular el reporte de diciembre (primero se quitan sus gastos y luego el reporte)
BEGIN TRY
    BEGIN TRANSACTION;
        DECLARE @id_anular INT = (SELECT MAX(id_reporte) FROM reporte
                                  WHERE observacion = N'Reporte de diciembre 2025');
        IF @id_anular IS NULL
            THROW 50016, 'No existe el reporte a anular.', 1;

        DELETE FROM reporte_gasto WHERE id_reporte = @id_anular;
        DELETE FROM reporte WHERE id_reporte = @id_anular;
    COMMIT TRANSACTION;
    PRINT CONCAT('Reporte ', @id_anular, ' anulado');
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT CONCAT('No se anulo: ', ERROR_MESSAGE());
END CATCH;
GO