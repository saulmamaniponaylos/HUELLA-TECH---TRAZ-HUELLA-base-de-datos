-- ============================================================================
-- TRIGGERS - Módulo: Albergues, Administradores, Especies, Razas y Animales
-- Base de Datos: TrazHuella (SQL Server)
-- ============================================================================

/* Trigger 1: Guardar en bitacora_auditoria cuando se registra o cambia un animal.
   Sirve para mantener la trazabilidad de altas y modificaciones sobre la tabla 
   animal (cambio de estado, traslado de albergue, actualización de peso, etc.).*/
CREATE OR ALTER TRIGGER trg_auditoria_animal
ON animal
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    -- Caso INSERT: nuevo animal registrado
    IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO bitacora_auditoria (
            id_administrador, tabla_afectada, id_registro_modificado,
            accion, fecha_hora, detalle_cambio
        )
        SELECT
            i.id_administrador_registro,
            'animal',
            i.id_animal,
            'INSERT',
            GETDATE(),
            N'Registro de animal: ' + i.nombre + N' en albergue ID ' + CAST(i.id_albergue AS NVARCHAR(10))
        FROM inserted i;
    END

    -- Caso UPDATE: modificación de datos del animal
    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO bitacora_auditoria (
            id_administrador, tabla_afectada, id_registro_modificado,
            accion, fecha_hora, detalle_cambio
        )
        SELECT
            i.id_administrador_registro,
            'animal',
            i.id_animal,
            'UPDATE',
            GETDATE(),
            N'Actualización de animal "' + i.nombre + N'". Estado: ' 
            + d.estado_animal + N' -> ' + i.estado_animal
            + N' | Albergue ID: ' + CAST(d.id_albergue AS NVARCHAR(10)) + N' -> ' + CAST(i.id_albergue AS NVARCHAR(10))
        FROM inserted i
        JOIN deleted d ON d.id_animal = i.id_animal;
    END
END;
GO


/* Trigger 2: No dejar borrar un albergue que tiene animales.
   Sirve para proteger la integridad operativa evitando la eliminación física 
   de un albergue si aún tiene animales asociados en el sistema.*/
CREATE OR ALTER TRIGGER trg_prevenir_eliminar_albergue_con_animales
ON albergue
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM deleted d
        JOIN animal an ON an.id_albergue = d.id_albergue
    )
    BEGIN
        RAISERROR('No se puede eliminar el albergue porque aún tiene animales registrados.', 16, 1);
        RETURN;
    END

    DELETE FROM albergue
    WHERE id_albergue IN (SELECT id_albergue FROM deleted);
END;
GO


/* Trigger 3: Rechazar fecha de ingreso anterior a la fecha de nacimiento.
   Sirve para validar la coherencia cronológica al insertar o actualizar un 
   animal, impidiendo que ingrese al albergue antes de haber nacido.*/
CREATE OR ALTER TRIGGER trg_validar_fecha_ingreso_animal
ON animal
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted
        WHERE fecha_nacimiento IS NOT NULL
          AND fecha_ingreso < fecha_nacimiento
    )
    BEGIN
        RAISERROR('La fecha de ingreso del animal no puede ser anterior a su fecha de nacimiento.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END;
GO
