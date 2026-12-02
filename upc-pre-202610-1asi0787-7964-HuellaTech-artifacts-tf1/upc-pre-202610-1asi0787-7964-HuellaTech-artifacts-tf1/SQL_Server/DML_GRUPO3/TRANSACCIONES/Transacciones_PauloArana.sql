USE TrazHuella;
GO

-- Aprobar solicitud, crear la adopción y cambiar el estado del animal
BEGIN TRY
    SET XACT_ABORT ON;
    BEGIN TRANSACTION;

    DECLARE @id_solicitud_tx INT,
            @id_animal_tx INT,
            @id_admin_tx INT,
            @fecha_sol_tx DATE,
            @hoy_tx DATE = CAST(GETDATE() AS DATE),
            @fecha_ef_tx DATE,
            @contrato_tx VARCHAR(30) = CONCAT('CT-TX-', FORMAT(GETDATE(), 'yyyyMMddHHmmss'));

    SELECT TOP 1
           @id_solicitud_tx = s.id_solicitud,
           @id_animal_tx    = s.id_animal,
           @fecha_sol_tx    = s.fecha_solicitud
    FROM solicitud_adopcion s
    JOIN animal a ON a.id_animal = s.id_animal
    WHERE s.estado_solicitud IN ('PENDIENTE', 'EN_REVISION')
      AND a.estado_animal = 'EN_ADOPCION'
      AND NOT EXISTS (SELECT 1 FROM adopcion ad WHERE ad.id_animal = s.id_animal AND ad.estado_adopcion = 'VIGENTE')
    ORDER BY s.id_solicitud;

    SELECT TOP 1 @id_admin_tx = id_administrador FROM administrador;

    IF @id_solicitud_tx IS NULL OR @id_admin_tx IS NULL
        THROW 54021, N'No existe una solicitud pendiente válida con animal disponible para aprobar.', 1;

    SET @fecha_ef_tx = CASE WHEN @hoy_tx < @fecha_sol_tx THEN @fecha_sol_tx ELSE @hoy_tx END;

    -- 1) Aprobar solicitud
    UPDATE solicitud_adopcion
    SET estado_solicitud = 'APROBADA',
        id_administrador_evaluador = @id_admin_tx,
        fecha_resolucion = @fecha_ef_tx
    WHERE id_solicitud = @id_solicitud_tx;

    -- 2) Crear adopción
    INSERT INTO adopcion (id_solicitud, id_animal, fecha_adopcion, fecha_entrega, numero_contrato, estado_adopcion)
    VALUES (@id_solicitud_tx, @id_animal_tx, @fecha_ef_tx, @fecha_ef_tx, @contrato_tx, 'VIGENTE');

    -- 3) Asegurar cambio de estado del animal (no duplica UPDATE si TR01 ya lo aplicó)
    UPDATE animal
    SET estado_animal = 'ADOPTADO'
    WHERE id_animal = @id_animal_tx
      AND estado_animal <> 'ADOPTADO';

    SELECT a.id_animal, a.nombre, a.estado_animal, s.estado_solicitud, ad.numero_contrato, ad.estado_adopcion
    FROM animal a
    JOIN adopcion ad          ON ad.id_animal    = a.id_animal
    JOIN solicitud_adopcion s ON s.id_solicitud  = ad.id_solicitud
    WHERE ad.id_solicitud = @id_solicitud_tx;

    ROLLBACK TRANSACTION; -- Cambiar a COMMIT TRANSACTION para confirmar definitivamente
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT ERROR_NUMBER() AS error_num, ERROR_MESSAGE() AS mensaje_error;
END CATCH;
GO

-- Registrar una devolución
BEGIN TRY
    SET XACT_ABORT ON;
    BEGIN TRANSACTION;

    DECLARE @id_adopcion_dev INT,
            @id_animal_dev INT;

    SELECT TOP 1
           @id_adopcion_dev = id_adopcion,
           @id_animal_dev   = id_animal
    FROM adopcion
    WHERE estado_adopcion = 'VIGENTE'
    ORDER BY id_adopcion DESC;

    IF @id_adopcion_dev IS NULL
        THROW 54022, N'No existe una adopción VIGENTE para registrar devolución.', 1;

    -- 1) Marcar adopción como DEVUELTA
    UPDATE adopcion
    SET estado_adopcion = 'DEVUELTA'
    WHERE id_adopcion = @id_adopcion_dev;

    -- 2) Asegurar retorno del animal a EN_ADOPCION (no duplica UPDATE si TR02 ya lo aplicó)
    UPDATE animal
    SET estado_animal = 'EN_ADOPCION'
    WHERE id_animal = @id_animal_dev
      AND estado_animal NOT IN ('EN_ADOPCION', 'FALLECIDO');

    SELECT ad.id_adopcion, ad.estado_adopcion, a.id_animal, a.nombre, a.estado_animal
    FROM adopcion ad
    JOIN animal a ON a.id_animal = ad.id_animal
    WHERE ad.id_adopcion = @id_adopcion_dev;

    ROLLBACK TRANSACTION; -- Cambiar a COMMIT TRANSACTION para confirmar definitivamente
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT ERROR_NUMBER() AS error_num, ERROR_MESSAGE() AS mensaje_error;
END CATCH;
GO

-- Registrar un seguimiento con su alerta
BEGIN TRY
    SET XACT_ABORT ON;
    BEGIN TRANSACTION;

    DECLARE @id_adopcion_seg INT,
            @fecha_prog DATE = DATEADD(DAY, 30, CAST(GETDATE() AS DATE)),
            @id_seguimiento_nuevo INT,
            @id_adoptante_dest INT,
            @nombre_animal NVARCHAR(60);

    SELECT TOP 1
           @id_adopcion_seg   = ad.id_adopcion,
           @id_adoptante_dest = s.id_adoptante,
           @nombre_animal     = a.nombre
    FROM adopcion ad
    JOIN solicitud_adopcion s ON s.id_solicitud = ad.id_solicitud
    JOIN animal a             ON a.id_animal    = ad.id_animal
    WHERE ad.estado_adopcion = 'VIGENTE'
    ORDER BY ad.id_adopcion DESC;

    IF @id_adopcion_seg IS NULL
        THROW 54023, N'No existe una adopción VIGENTE para programar seguimiento.', 1;

    -- 1) Registrar seguimiento
    INSERT INTO seguimiento_post_adopcion (id_adopcion, fecha_programada, estado_seguimiento, observaciones)
    VALUES (@id_adopcion_seg, @fecha_prog, 'PENDIENTE', N'Control post-adopción programado');

    SET @id_seguimiento_nuevo = CAST(SCOPE_IDENTITY() AS INT);

    -- 2) Registrar alerta asociada al seguimiento
    INSERT INTO alerta (id_seguimiento, id_adoptante, tipo_alerta, canal, mensaje, fecha_programada, estado_alerta)
    VALUES (
        @id_seguimiento_nuevo,
        @id_adoptante_dest,
        'SEGUIMIENTO_POST_ADOPCION',
        'EMAIL',
        CONCAT(N'Recordatorio: tiene un seguimiento post-adopción programado para ', @nombre_animal),
        DATEADD(HOUR, 9, CAST(DATEADD(DAY, -2, @fecha_prog) AS DATETIME2)),
        'PENDIENTE'
    );

    SELECT sp.id_seguimiento, sp.fecha_programada, al.id_alerta, al.canal, al.fecha_programada AS alerta_fecha
    FROM seguimiento_post_adopcion sp
    JOIN alerta al ON al.id_seguimiento = sp.id_seguimiento
    WHERE sp.id_seguimiento = @id_seguimiento_nuevo;

    ROLLBACK TRANSACTION; -- Cambiar a COMMIT TRANSACTION para confirmar definitivamente
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT ERROR_NUMBER() AS error_num, ERROR_MESSAGE() AS mensaje_error;
END CATCH;
GO