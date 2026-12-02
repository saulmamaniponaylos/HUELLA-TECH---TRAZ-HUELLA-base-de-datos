--1_Registrar atención, diagnóstico y tratamiento

USE TrazHuella;
GO

CREATE OR ALTER PROCEDURE dbo.sp_registrar_atencion_completa
    @id_animal INT,
    @id_clinica INT,
    @id_veterinario INT,
    @motivo_atencion NVARCHAR(500),
    @peso_kg DECIMAL(6,2),
    @descripcion_diagnostico NVARCHAR(500),
    @observaciones NVARCHAR(500),
    @tipo_tratamiento VARCHAR(20),
    @medicamento NVARCHAR(120),
    @motivo_tratamiento NVARCHAR(200),
    @indicaciones NVARCHAR(500),
    @fecha_inicio DATE,
    @fecha_fin DATE = NULL,
    @fecha_proximo_control DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @id_atencion INT;
        DECLARE @id_diagnostico INT;
        DECLARE @id_tratamiento INT;

        -- 1. Validar los datos principales
        IF NOT EXISTS (
            SELECT 1 FROM dbo.animal
            WHERE id_animal = @id_animal
        )
            THROW 50301, 'El animal no existe.', 1;

        IF NOT EXISTS (
            SELECT 1
            FROM dbo.veterinario_clinica
            WHERE id_clinica = @id_clinica
              AND id_veterinario = @id_veterinario
              AND fecha_inicio <= CONVERT(DATE, GETDATE())
              AND (fecha_fin IS NULL
                   OR fecha_fin >= CONVERT(DATE, GETDATE()))
        )
            THROW 50302,
                'El veterinario no tiene afiliacion vigente con la clinica.',
                1;

        IF @motivo_atencion IS NULL
           OR LEN(TRIM(@motivo_atencion)) = 0
           OR @descripcion_diagnostico IS NULL
           OR LEN(TRIM(@descripcion_diagnostico)) = 0
           OR @motivo_tratamiento IS NULL
           OR LEN(TRIM(@motivo_tratamiento)) = 0
           OR @indicaciones IS NULL
           OR LEN(TRIM(@indicaciones)) = 0
            THROW 50303, 'Faltan datos obligatorios.', 1;

        IF @peso_kg IS NOT NULL AND @peso_kg <= 0
            THROW 50304, 'El peso debe ser positivo.', 1;

        IF @tipo_tratamiento IS NULL
           OR @tipo_tratamiento NOT IN (
               'VACUNA', 'DESPARASITACION',
               'ESTERILIZACION', 'MEDICACION', 'OTRO'
           )
            THROW 50305, 'Tipo de tratamiento invalido.', 1;

        IF @fecha_inicio IS NULL
           OR (@fecha_fin IS NOT NULL
               AND @fecha_fin < @fecha_inicio)
           OR (@fecha_proximo_control IS NOT NULL
               AND @fecha_proximo_control < @fecha_inicio)
            THROW 50306, 'Fechas de tratamiento invalidas.', 1;

        -- 2. Registrar atencion veterinaria
        INSERT INTO dbo.atencion_veterinaria
        (
            id_animal,
            id_clinica,
            id_veterinario,
            motivo_atencion,
            peso_kg
        )
        VALUES
        (
            @id_animal,
            @id_clinica,
            @id_veterinario,
            @motivo_atencion,
            @peso_kg
        );

        SET @id_atencion = CONVERT(INT, SCOPE_IDENTITY());

        -- 3. Registrar diagnostico
        INSERT INTO dbo.diagnostico
        (
            id_atencion,
            descripcion,
            observaciones
        )
        VALUES
        (
            @id_atencion,
            @descripcion_diagnostico,
            @observaciones
        );

        SET @id_diagnostico = CONVERT(INT, SCOPE_IDENTITY());

        -- 4. Registrar tratamiento
        INSERT INTO dbo.tratamiento
        (
            id_diagnostico,
            tipo_tratamiento,
            medicamento,
            motivo,
            indicaciones,
            fecha_inicio,
            fecha_fin,
            fecha_proximo_control
        )
        VALUES
        (
            @id_diagnostico,
            @tipo_tratamiento,
            @medicamento,
            @motivo_tratamiento,
            @indicaciones,
            @fecha_inicio,
            @fecha_fin,
            @fecha_proximo_control
        );

        SET @id_tratamiento = CONVERT(INT, SCOPE_IDENTITY());

        -- 5. Confirmar todas las operaciones
        COMMIT TRANSACTION;

        -- 6. Mostrar los identificadores generados
        SELECT
            @id_atencion AS id_atencion,
            @id_diagnostico AS id_diagnostico,
            @id_tratamiento AS id_tratamiento,
            'REGISTRO COMPLETADO' AS resultado;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO


--2_Cerrar un tratamiento y atender sus alertas

USE TrazHuella;
GO

CREATE OR ALTER PROCEDURE dbo.sp_cerrar_tratamiento
    @id_tratamiento INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @fecha_actual DATE =
            CONVERT(DATE, GETDATE());

        DECLARE @alertas_actualizadas INT;

        -- 1. Verificar que exista el tratamiento
        IF NOT EXISTS (
            SELECT 1
            FROM dbo.tratamiento WITH (UPDLOCK, HOLDLOCK)
            WHERE id_tratamiento = @id_tratamiento
        )
            THROW 50401, 'El tratamiento no existe.', 1;

        -- 2. Verificar que haya comenzado
        IF EXISTS (
            SELECT 1
            FROM dbo.tratamiento
            WHERE id_tratamiento = @id_tratamiento
              AND fecha_inicio > @fecha_actual
        )
            THROW 50402,
                'No se puede cerrar un tratamiento que aun no inicia.',
                1;

        -- 3. Verificar que no este cerrado
        IF EXISTS (
            SELECT 1
            FROM dbo.tratamiento
            WHERE id_tratamiento = @id_tratamiento
              AND fecha_fin IS NOT NULL
              AND fecha_fin <= @fecha_actual
        )
            THROW 50403,
                'El tratamiento ya tiene fecha de finalizacion.',
                1;

        -- 4. Verificar que tenga alertas activas
        IF NOT EXISTS (
            SELECT 1
            FROM dbo.alerta WITH (UPDLOCK, HOLDLOCK)
            WHERE id_tratamiento = @id_tratamiento
              AND estado_alerta IN ('PENDIENTE', 'ENVIADA')
        )
            THROW 50404,
                'El tratamiento no tiene alertas activas.',
                1;

        -- 5. Cerrar el tratamiento
        UPDATE dbo.tratamiento
        SET fecha_fin = @fecha_actual
        WHERE id_tratamiento = @id_tratamiento;

        -- 6. Marcar sus alertas como atendidas
        UPDATE dbo.alerta
        SET estado_alerta = 'ATENDIDA'
        WHERE id_tratamiento = @id_tratamiento
          AND estado_alerta IN ('PENDIENTE', 'ENVIADA');

        SET @alertas_actualizadas = @@ROWCOUNT;

        -- 7. Confirmar todos los cambios
        COMMIT TRANSACTION;

        -- 8. Mostrar resultado
        SELECT
            @id_tratamiento AS tratamiento_cerrado,
            @fecha_actual AS fecha_finalizacion,
            @alertas_actualizadas AS alertas_atendidas,
            'OPERACION COMPLETADA' AS resultado;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO


--3_Reprogramar un control médico


USE TrazHuella;
GO

CREATE OR ALTER PROCEDURE dbo.sp_reprogramar_control_medico
    @id_tratamiento INT,
    @nueva_fecha DATE
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- 1. Verificar que exista el tratamiento
        IF NOT EXISTS (
            SELECT 1
            FROM dbo.tratamiento WITH (UPDLOCK, HOLDLOCK)
            WHERE id_tratamiento = @id_tratamiento
        )
            THROW 50201,
                'El tratamiento no existe.', 1;

        -- 2. Validar la nueva fecha
        IF @nueva_fecha IS NULL
           OR @nueva_fecha <= CONVERT(DATE, GETDATE())
            THROW 50202,
                'La nueva fecha debe ser posterior a hoy.', 1;

        -- 3. Verificar fecha de inicio del tratamiento
        IF EXISTS (
            SELECT 1
            FROM dbo.tratamiento
            WHERE id_tratamiento = @id_tratamiento
              AND @nueva_fecha < fecha_inicio
        )
            THROW 50203,
                'El control no puede ser anterior al inicio del tratamiento.', 1;

        -- 4. Verificar alertas pendientes
        IF NOT EXISTS (
            SELECT 1
            FROM dbo.alerta WITH (UPDLOCK, HOLDLOCK)
            WHERE id_tratamiento = @id_tratamiento
              AND estado_alerta = 'PENDIENTE'
              AND fecha_envio IS NULL
        )
            THROW 50204,
                'El tratamiento no tiene alertas pendientes para reprogramar.', 1;

        -- 5. Actualizar próximo control
        UPDATE dbo.tratamiento
        SET fecha_proximo_control = @nueva_fecha
        WHERE id_tratamiento = @id_tratamiento;

        -- 6. Reprogramar alertas pendientes
        UPDATE dbo.alerta
        SET fecha_programada = DATEADD(
            HOUR, 8,
            CAST(
                DATEADD(DAY, -1, @nueva_fecha)
                AS DATETIME2
            )
        )
        WHERE id_tratamiento = @id_tratamiento
          AND estado_alerta = 'PENDIENTE'
          AND fecha_envio IS NULL;

        -- 7. Confirmar todos los cambios
        COMMIT TRANSACTION;

        -- 8. Mostrar resultados
        SELECT
            id_tratamiento,
            fecha_inicio,
            fecha_proximo_control
        FROM dbo.tratamiento
        WHERE id_tratamiento = @id_tratamiento;

        SELECT
            id_alerta,
            id_tratamiento,
            fecha_programada,
            estado_alerta
        FROM dbo.alerta
        WHERE id_tratamiento = @id_tratamiento;

        PRINT 'Control médico reprogramado correctamente.';

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO
