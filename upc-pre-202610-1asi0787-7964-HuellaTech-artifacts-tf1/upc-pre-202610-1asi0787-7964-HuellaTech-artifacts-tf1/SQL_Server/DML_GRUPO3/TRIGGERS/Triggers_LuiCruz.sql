/* Trigger 1: el monto de la donación debe ser igual al del comprobante */
CREATE OR ALTER TRIGGER dbo.trg_donacion_monto_igual_comprobante
ON dbo.donacion
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT (UPDATE(monto) OR UPDATE(id_comprobante) OR UPDATE(tipo_donacion)) RETURN;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN comprobante c ON c.id_comprobante = i.id_comprobante
        WHERE i.tipo_donacion = 'MONETARIA'
          AND c.monto IS NOT NULL
          AND (i.monto IS NULL OR i.monto <> c.monto)
    )
    BEGIN
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW 50021, 'El monto de la donación debe ser igual al monto del comprobante.', 1;
    END
END;
GO

/* Trigger 2: solo se puede agregar detalle si la donación es en especie */
CREATE OR ALTER TRIGGER dbo.trg_detalle_solo_donacion_especie
ON dbo.detalle_donacion
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN donacion d ON d.id_donacion = i.id_donacion
        WHERE d.tipo_donacion <> 'ESPECIE'
    )
    BEGIN
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW 50022, 'Solo se puede agregar detalle a donaciones en especie.', 1;
    END
END;
GO

/* Trigger 3: no dejar borrar un donante que tiene donaciones */
CREATE OR ALTER TRIGGER dbo.trg_donante_no_borrar_con_donaciones
ON dbo.donante
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM deleted d
        JOIN donacion o ON o.id_donante = d.id_donante
    )
        THROW 50023, 'No se puede eliminar un donante que tiene donaciones registradas.', 1;

    DELETE dn
    FROM donante dn
    JOIN deleted d ON d.id_donante = dn.id_donante;
END;
GO



