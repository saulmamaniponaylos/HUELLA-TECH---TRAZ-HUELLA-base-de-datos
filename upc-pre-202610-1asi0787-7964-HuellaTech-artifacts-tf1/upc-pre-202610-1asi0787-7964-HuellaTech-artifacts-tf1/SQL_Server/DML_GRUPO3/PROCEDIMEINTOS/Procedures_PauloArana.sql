USE TrazHuella;
GO

-- Registrar solicitud de adopción
CREATE OR ALTER PROCEDURE dbo.sp_registrar_solicitud
    @id_animal INT,
    @id_adoptante INT,
    @motivo_solicitud NVARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM animal WHERE id_animal = @id_animal AND estado_animal = 'EN_ADOPCION')
        THROW 54001, N'El animal no existe o no se encuentra disponible (EN_ADOPCION).', 1;

    IF NOT EXISTS (SELECT 1 FROM adoptante WHERE id_adoptante = @id_adoptante)
        THROW 54002, N'El adoptante especificado no existe.', 1;

    IF EXISTS (SELECT 1 FROM solicitud_adopcion
               WHERE id_adoptante = @id_adoptante
                 AND id_animal = @id_animal
                 AND estado_solicitud IN ('PENDIENTE', 'EN_REVISION'))
        THROW 54003, N'El adoptante ya tiene una solicitud activa para este animal.', 1;

    INSERT INTO solicitud_adopcion (id_animal, id_adoptante, fecha_solicitud, estado_solicitud, motivo_solicitud)
    VALUES (@id_animal, @id_adoptante, CAST(GETDATE() AS DATE), 'PENDIENTE', @motivo_solicitud);

    SELECT CAST(SCOPE_IDENTITY() AS INT) AS id_solicitud_creada;
END;
GO

-- Aprobar solicitud y crear la adopción
CREATE OR ALTER PROCEDURE dbo.sp_aprobar_solicitud_adopcion
    @id_solicitud INT,
    @id_administrador_evaluador INT,
    @numero_contrato VARCHAR(30),
    @fecha_entrega DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @id_animal INT,
            @estado_actual VARCHAR(12),
            @fecha_sol DATE,
            @hoy DATE = CAST(GETDATE() AS DATE),
            @fecha_efectiva DATE;

    SELECT @id_animal = id_animal,
           @estado_actual = estado_solicitud,
           @fecha_sol = fecha_solicitud
    FROM solicitud_adopcion
    WHERE id_solicitud = @id_solicitud;

    IF @id_animal IS NULL
        THROW 54004, N'La solicitud de adopción no existe.', 1;

    IF @estado_actual NOT IN ('PENDIENTE', 'EN_REVISION')
        THROW 54005, N'Solo se pueden aprobar solicitudes en estado PENDIENTE o EN_REVISION.', 1;

    IF NOT EXISTS (SELECT 1 FROM administrador WHERE id_administrador = @id_administrador_evaluador)
        THROW 54006, N'El administrador evaluador especificado no existe.', 1;

    IF NOT EXISTS (SELECT 1 FROM animal WHERE id_animal = @id_animal AND estado_animal = 'EN_ADOPCION')
        THROW 54007, N'El animal no está disponible para adopción (EN_ADOPCION).', 1;

    IF EXISTS (SELECT 1 FROM adopcion WHERE id_animal = @id_animal AND estado_adopcion = 'VIGENTE')
        THROW 54008, N'El animal ya cuenta con una adopción VIGENTE.', 1;

    IF EXISTS (SELECT 1 FROM adopcion WHERE numero_contrato = @numero_contrato)
        THROW 54009, N'El número de contrato ya existe.', 1;

    SET @fecha_efectiva = CASE WHEN @hoy < @fecha_sol THEN @fecha_sol ELSE @hoy END;

    IF @fecha_entrega IS NOT NULL AND @fecha_entrega < @fecha_efectiva
        THROW 54010, N'La fecha de entrega no puede ser anterior a la fecha de adopción.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        UPDATE solicitud_adopcion
        SET estado_solicitud = 'APROBADA',
            id_administrador_evaluador = @id_administrador_evaluador,
            fecha_resolucion = @fecha_efectiva
        WHERE id_solicitud = @id_solicitud;

        INSERT INTO adopcion (id_solicitud, id_animal, fecha_adopcion, fecha_entrega, numero_contrato, estado_adopcion)
        VALUES (@id_solicitud, @id_animal, @fecha_efectiva, @fecha_entrega, @numero_contrato, 'VIGENTE');

        -- Respaldo idempotente por si TR01 aún no ha sido creado; si TR01 ya corrió, afecta 0 filas
        UPDATE animal
        SET estado_animal = 'ADOPTADO'
        WHERE id_animal = @id_animal
          AND estado_animal <> 'ADOPTADO';

        SELECT CAST(SCOPE_IDENTITY() AS INT) AS id_adopcion_creada;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-- Registrar un seguimiento post-adopción
CREATE OR ALTER PROCEDURE dbo.sp_registrar_seguimiento
    @id_adopcion INT,
    @fecha_programada DATE,
    @estado_seguimiento VARCHAR(10) = 'PENDIENTE',
    @fecha_reporte DATE = NULL,
    @estado_salud VARCHAR(10) = NULL,
    @puntaje_bienestar TINYINT = NULL,
    @observaciones NVARCHAR(500) = NULL,
    @id_documento_mongo VARCHAR(24) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM adopcion WHERE id_adopcion = @id_adopcion AND estado_adopcion = 'VIGENTE')
        THROW 54011, N'La adopción no existe o no se encuentra VIGENTE.', 1;

    IF @estado_seguimiento = 'COMPLETADO' AND @fecha_reporte IS NULL
        SET @fecha_reporte = CAST(GETDATE() AS DATE);

    INSERT INTO seguimiento_post_adopcion (
        id_adopcion, fecha_programada, fecha_reporte, estado_seguimiento,
        estado_salud, puntaje_bienestar, observaciones, id_documento_mongo
    )
    VALUES (
        @id_adopcion, @fecha_programada, @fecha_reporte, @estado_seguimiento,
        @estado_salud, @puntaje_bienestar, @observaciones, @id_documento_mongo
    );

    SELECT CAST(SCOPE_IDENTITY() AS INT) AS id_seguimiento_creado;
END;
GO

-- Prueba dinámica aislada (cubre P01, P02 y P03 sin depender de IDs fijos y sin alterar datos base)
BEGIN TRANSACTION;
    DECLARE @p_animal INT, @p_adoptante INT, @p_admin INT, @p_sol INT, @p_adop INT;

    SELECT TOP 1 @p_animal = a.id_animal
    FROM animal a
    WHERE a.estado_animal = 'EN_ADOPCION'
      AND NOT EXISTS (SELECT 1 FROM adopcion ad WHERE ad.id_animal = a.id_animal AND ad.estado_adopcion = 'VIGENTE');

    SELECT TOP 1 @p_adoptante = adp.id_adoptante
    FROM adoptante adp
    WHERE NOT EXISTS (
        SELECT 1 FROM solicitud_adopcion s
        WHERE s.id_adoptante = adp.id_adoptante
          AND s.id_animal = @p_animal
          AND s.estado_solicitud IN ('PENDIENTE', 'EN_REVISION')
    );

    SELECT TOP 1 @p_admin = id_administrador FROM administrador;

    IF @p_animal IS NOT NULL AND @p_adoptante IS NOT NULL AND @p_admin IS NOT NULL
    BEGIN
        EXEC dbo.sp_registrar_solicitud @id_animal = @p_animal, @id_adoptante = @p_adoptante, @motivo_solicitud = N'Prueba controlada';
        SELECT TOP 1 @p_sol = id_solicitud FROM solicitud_adopcion WHERE id_animal = @p_animal AND id_adoptante = @p_adoptante ORDER BY id_solicitud DESC;

        EXEC dbo.sp_aprobar_solicitud_adopcion
            @id_solicitud = @p_sol,
            @id_administrador_evaluador = @p_admin,
            @numero_contrato = 'CT-TEST-SP02-001',
            @fecha_entrega = NULL;

        SELECT TOP 1 @p_adop = id_adopcion FROM adopcion WHERE id_solicitud = @p_sol;

        EXEC dbo.sp_registrar_seguimiento
            @id_adopcion = @p_adop,
            @fecha_programada = '2026-12-20',
            @observaciones = N'Control de prueba';
    END
ROLLBACK TRANSACTION;
GO