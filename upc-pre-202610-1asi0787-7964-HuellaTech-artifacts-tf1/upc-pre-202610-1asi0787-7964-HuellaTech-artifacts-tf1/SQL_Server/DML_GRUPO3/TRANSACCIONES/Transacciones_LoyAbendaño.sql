-- ============================================================================
-- TRANSACCIONES - Módulo: Albergues, Administradores, Especies, Razas y Animales
-- Base de Datos: TrazHuella (SQL Server)
-- ============================================================================

/* Transacción 1: Registrar un albergue y su administrador principal juntos.
   Sirve para garantizar que todo albergue nuevo nazca con un responsable 
   asignado; si falla el registro del administrador, se revierte el albergue.*/
CREATE OR ALTER PROCEDURE sp_tx_registrar_albergue_con_admin
    @nombre_albergue     NVARCHAR(80),
    @direccion           NVARCHAR(120),
    @distrito            NVARCHAR(60),
    @telefono_albergue   VARCHAR(15) = NULL,
    @correo_albergue     NVARCHAR(120),
    @documento_admin     VARCHAR(15),
    @nombres_admin       NVARCHAR(80),
    @apellidos_admin     NVARCHAR(80),
    @correo_admin        NVARCHAR(120),
    @telefono_admin      VARCHAR(15)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @nuevo_id_albergue INT;

        INSERT INTO albergue (nombre, direccion, distrito, telefono, correo, estado_albergue)
        VALUES (@nombre_albergue, @direccion, @distrito, @telefono_albergue, @correo_albergue, 'ACTIVO');

        SET @nuevo_id_albergue = SCOPE_IDENTITY();

        INSERT INTO administrador (
            id_albergue, documento_identidad, nombres, apellidos, correo, telefono
        )
        VALUES (
            @nuevo_id_albergue, @documento_admin, @nombres_admin, @apellidos_admin, @correo_admin, @telefono_admin
        );

        COMMIT TRANSACTION;
        SELECT @nuevo_id_albergue AS id_albergue_creado, SCOPE_IDENTITY() AS id_administrador_creado;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO


/* Transacción 2: Pasar un animal a otro albergue y dejar constancia explícita en bitácora.
   Sirve para ejecutar de forma atómica el traslado del animal y el registro 
   detallado del motivo de traslado en la tabla bitacora_auditoria.*/
CREATE OR ALTER PROCEDURE sp_tx_trasladar_animal_con_bitacora
    @id_animal                INT,
    @id_albergue_destino      INT,
    @id_administrador_ejecuta INT,
    @motivo_traslado          NVARCHAR(150)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @id_albergue_origen INT;

        SELECT @id_albergue_origen = id_albergue
        FROM animal
        WHERE id_animal = @id_animal;

        IF @id_albergue_origen IS NULL
            THROW 50001, 'El animal indicado no existe.', 1;

        IF NOT EXISTS (
            SELECT 1 FROM albergue 
            WHERE id_albergue = @id_albergue_destino AND estado_albergue = 'ACTIVO'
        )
            THROW 50002, 'El albergue destino no existe o no está ACTIVO.', 1;

        IF NOT EXISTS (
            SELECT 1 FROM administrador 
            WHERE id_administrador = @id_administrador_ejecuta AND id_albergue = @id_albergue_destino
        )
            THROW 50003, 'El administrador debe pertenecer al albergue destino.', 1;

        UPDATE animal
        SET id_albergue               = @id_albergue_destino,
            id_administrador_registro = @id_administrador_ejecuta
        WHERE id_animal = @id_animal;

        INSERT INTO bitacora_auditoria (
            id_administrador, tabla_afectada, id_registro_modificado,
            accion, fecha_hora, detalle_cambio
        )
        VALUES (
            @id_administrador_ejecuta,
            'animal',
            @id_animal,
            'UPDATE',
            GETDATE(),
            LEFT(N'Traslado albergue ' + CAST(@id_albergue_origen AS NVARCHAR(10)) 
                 + N' -> ' + CAST(@id_albergue_destino AS NVARCHAR(10)) 
                 + N'. Motivo: ' + @motivo_traslado, 255)
        );

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO


/* Transacción 3: Clausurar un albergue y mover todos sus animales activos a otro.
   Sirve para reubicar masivamente a los animales ('EN_ALBERGUE' y 'EN_ADOPCION') 
   hacia un albergue receptor activo y cambiar el estado del albergue origen a 'CLAUSURADO'.*/
CREATE OR ALTER PROCEDURE sp_tx_clausurar_albergue_y_mover_animales
    @id_albergue_clausurar    INT,
    @id_albergue_receptor     INT,
    @id_administrador_receptor INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF @id_albergue_clausurar = @id_albergue_receptor
            THROW 50010, 'El albergue receptor debe ser distinto al albergue a clausurar.', 1;

        IF NOT EXISTS (
            SELECT 1 FROM albergue 
            WHERE id_albergue = @id_albergue_receptor AND estado_albergue = 'ACTIVO'
        )
            THROW 50011, 'El albergue receptor no existe o no está ACTIVO.', 1;

        IF NOT EXISTS (
            SELECT 1 FROM administrador 
            WHERE id_administrador = @id_administrador_receptor AND id_albergue = @id_albergue_receptor
        )
            THROW 50012, 'El administrador receptor no pertenece al albergue receptor.', 1;

        -- 1. Trasladar todos los animales no adoptados ni fallecidos
        UPDATE animal
        SET id_albergue               = @id_albergue_receptor,
            id_administrador_registro = @id_administrador_receptor
        WHERE id_albergue = @id_albergue_clausurar
          AND estado_animal IN ('EN_ALBERGUE', 'EN_ADOPCION');

        -- 2. Clausurar el albergue origen
        UPDATE albergue
        SET estado_albergue = 'CLAUSURADO'
        WHERE id_albergue = @id_albergue_clausurar;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
