-- T1. si se modifica un gasto queda registrado en la bitacora
CREATE OR ALTER TRIGGER dbo.tr_gasto_bitacora
ON gasto
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO bitacora_auditoria (id_administrador, tabla_afectada, id_registro_modificado, accion, detalle_cambio)
    SELECT i.id_administrador_registro, 'gasto', i.id_gasto, 'UPDATE',
           CONCAT(N'Monto: ', d.monto, N' -> ', i.monto, N' | Categoria: ', d.categoria, N' -> ', i.categoria)
    FROM inserted i
    JOIN deleted d ON d.id_gasto = i.id_gasto;
END;
GO
BEGIN TRANSACTION;
    UPDATE gasto SET monto = 110.00 WHERE id_gasto = 1;
    SELECT TOP 1 * FROM bitacora_auditoria ORDER BY id_auditoria DESC;
ROLLBACK TRANSACTION;
GO

-- T2. un reporte solo puede llevar gastos de su mismo albergue
CREATE OR ALTER TRIGGER dbo.tr_reporte_gasto_mismo_albergue
ON reporte_gasto
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1
               FROM inserted i
               JOIN reporte r ON r.id_reporte = i.id_reporte
               JOIN gasto g   ON g.id_gasto   = i.id_gasto
               WHERE g.id_albergue <> r.id_albergue)
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50013, 'El gasto no pertenece al albergue del reporte.', 1;
    END;
END;
GO
-- reporte 1 es del albergue 1 y el gasto 30 es del albergue 15, debe fallar
BEGIN TRY
    INSERT INTO reporte_gasto (id_reporte, id_gasto) VALUES (1, 30);
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS error, ERROR_MESSAGE() AS mensaje;
END CATCH;
GO

-- T3. no se puede borrar un gasto que ya salio en un reporte
CREATE OR ALTER TRIGGER dbo.tr_gasto_no_borrar_reportado
ON gasto
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM deleted d JOIN reporte_gasto rg ON rg.id_gasto = d.id_gasto)
        THROW 50014, 'No se puede borrar: el gasto ya aparece en un reporte.', 1;

    DELETE g FROM gasto g JOIN deleted d ON d.id_gasto = g.id_gasto;
END;
GO
BEGIN TRY
    DELETE FROM gasto WHERE id_gasto = 5;
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS error, ERROR_MESSAGE() AS mensaje;
END CATCH;
GO