USE TrazHuella;
GO

-- Al crear una adopción, el animal pasa a ADOPTADO
CREATE OR ALTER TRIGGER dbo.trg_adopcion_insert_estado_animal
ON dbo.adopcion
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE a
    SET a.estado_animal = 'ADOPTADO'
    FROM animal a
    JOIN inserted i ON i.id_animal = a.id_animal
    WHERE i.estado_adopcion = 'VIGENTE'
      AND a.estado_animal NOT IN ('ADOPTADO', 'FALLECIDO');
END;
GO

-- Si la adopción se devuelve, el animal vuelve a EN_ADOPCION
CREATE OR ALTER TRIGGER dbo.trg_adopcion_devuelta_estado_animal
ON dbo.adopcion
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF UPDATE(estado_adopcion)
    BEGIN
        UPDATE a
        SET a.estado_animal = 'EN_ADOPCION'
        FROM animal a
        JOIN inserted i ON i.id_animal = a.id_animal
        JOIN deleted d  ON d.id_adopcion = i.id_adopcion
        WHERE i.estado_adopcion = 'DEVUELTA'
          AND d.estado_adopcion = 'VIGENTE'
          AND a.estado_animal NOT IN ('EN_ADOPCION', 'FALLECIDO');
    END
END;
GO

-- No dejar un seguimiento COMPLETADO sin puntaje
CREATE OR ALTER TRIGGER dbo.trg_seguimiento_validar_puntaje
ON dbo.seguimiento_post_adopcion
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted
        WHERE estado_seguimiento = 'COMPLETADO'
          AND puntaje_bienestar IS NULL
    )
    BEGIN
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW 54012, N'No se permite registrar o actualizar un seguimiento como COMPLETADO sin puntaje_bienestar.', 1;
    END
END;
GO