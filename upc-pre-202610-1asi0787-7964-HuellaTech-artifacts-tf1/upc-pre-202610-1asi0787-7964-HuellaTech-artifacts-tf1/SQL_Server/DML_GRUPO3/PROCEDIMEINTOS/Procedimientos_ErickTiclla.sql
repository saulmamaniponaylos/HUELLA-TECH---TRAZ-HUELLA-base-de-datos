--1_Programar una alerta de tratamiento

USE TrazHuella;
GO

CREATE OR ALTER PROCEDURE dbo.sp_programar_alerta_tratamiento
    @id_tratamiento INT,
    @canal VARCHAR(10) = 'SISTEMA'
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @tipo VARCHAR(25);
    DECLARE @control DATE;
    DECLARE @admin INT;
    DECLARE @animal NVARCHAR(60);

    -- Obtener información del tratamiento
    SELECT TOP 1
        @tipo = CASE
            WHEN t.tipo_tratamiento = 'VACUNA'
                THEN 'VACUNACION'
            ELSE 'CONTROL_MEDICO'
        END,
        @control = t.fecha_proximo_control,
        @admin = ad.id_administrador,
        @animal = a.nombre
    FROM tratamiento t
    INNER JOIN diagnostico d
        ON t.id_diagnostico = d.id_diagnostico
    INNER JOIN atencion_veterinaria av
        ON d.id_atencion = av.id_atencion
    INNER JOIN animal a
        ON av.id_animal = a.id_animal
    INNER JOIN administrador ad
        ON ad.id_albergue = a.id_albergue
    WHERE t.id_tratamiento = @id_tratamiento
    ORDER BY ad.id_administrador;

    -- Validar que el tratamiento tenga próximo control
    IF @control IS NULL
        THROW 50002,
            'El tratamiento no existe o no tiene un próximo control válido.',
            1;

    -- Validar el canal
    IF @canal IS NULL
       OR @canal NOT IN ('EMAIL', 'SMS', 'WHATSAPP', 'SISTEMA')
        THROW 50003,
            'El canal de notificación no es válido.',
            1;

    -- Registrar la alerta
    INSERT INTO alerta
        (id_tratamiento, id_administrador,
         tipo_alerta, canal, mensaje, fecha_programada)
    VALUES
        (@id_tratamiento, @admin,
         @tipo, @canal,
         CONCAT(N'Control programado para el animal ', @animal),
         DATEADD(HOUR, 8,
            CAST(DATEADD(DAY, -1, @control) AS DATETIME2)));

    -- Mostrar la alerta generada
    SELECT *
    FROM alerta
    WHERE id_alerta = SCOPE_IDENTITY();
END;
GO


--Prueba 
SELECT
    name AS nombre_procedimiento,
    create_date AS fecha_creacion
FROM sys.procedures
WHERE name = 'sp_programar_alerta_tratamiento';


--2_Registrar una atención veterinaria

USE TrazHuella;
GO

CREATE OR ALTER PROCEDURE dbo.sp_registrar_atencion_veterinaria
    @id_animal INT,
    @id_clinica INT,
    @id_veterinario INT,
    @motivo NVARCHAR(500),
    @peso_kg DECIMAL(6,2) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    -- Verificar que el animal exista
    IF NOT EXISTS (
        SELECT 1 FROM animal
        WHERE id_animal = @id_animal
    )
        THROW 50010, 'El animal no existe.', 1;

    -- Verificar que la clínica exista
    IF NOT EXISTS (
        SELECT 1 FROM clinica_veterinaria
        WHERE id_clinica = @id_clinica
    )
        THROW 50011, 'La clínica no existe.', 1;

    -- Verificar que el veterinario exista
    IF NOT EXISTS (
        SELECT 1 FROM veterinario
        WHERE id_veterinario = @id_veterinario
    )
        THROW 50012, 'El veterinario no existe.', 1;

    -- Verificar afiliación vigente a la clínica
    IF NOT EXISTS (
        SELECT 1
        FROM veterinario_clinica
        WHERE id_clinica = @id_clinica
          AND id_veterinario = @id_veterinario
          AND fecha_fin IS NULL
    )
        THROW 50013, 'El veterinario no está afiliado actualmente a la clínica.', 1;

    -- Validar el motivo de atención
    IF @motivo IS NULL
       OR LEN(LTRIM(RTRIM(@motivo))) = 0
        THROW 50014, 'Debe ingresar un motivo de atención.', 1;

    -- Validar el peso
    IF @peso_kg IS NOT NULL AND @peso_kg <= 0
        THROW 50015, 'El peso debe ser mayor que cero.', 1;

    -- Registrar la atención médica
    INSERT INTO atencion_veterinaria
        (id_animal, id_clinica, id_veterinario,
         motivo_atencion, peso_kg)
    VALUES
        (@id_animal, @id_clinica, @id_veterinario,
         @motivo, @peso_kg);

    -- Mostrar la atención registrada
    SELECT *
    FROM atencion_veterinaria
    WHERE id_atencion = CONVERT(INT, SCOPE_IDENTITY());
END;
GO

--Prueba: Selecciona un animal y una afiliación veterinaria válida a partir de los datos disponibles.
BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @animal INT;
    DECLARE @clinica INT;
    DECLARE @veterinario INT;

    SELECT TOP 1
        @animal = id_animal
    FROM animal
    ORDER BY id_animal;

    SELECT TOP 1
        @clinica = id_clinica,
        @veterinario = id_veterinario
    FROM veterinario_clinica
    WHERE fecha_inicio <= CONVERT(DATE, GETDATE())
      AND (fecha_fin IS NULL
           OR fecha_fin >= CONVERT(DATE, GETDATE()));

    IF @animal IS NULL OR @clinica IS NULL
        THROW 50016, 'No existen datos suficientes para la prueba.', 1;

    EXEC dbo.sp_registrar_atencion_veterinaria
        @id_animal = @animal,
        @id_clinica = @clinica,
        @id_veterinario = @veterinario,
        @motivo = N'Control médico veterinario',
        @peso_kg = 8.50;

    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;
GO


--3_Marcar una alerta como enviada

USE TrazHuella;
GO

CREATE OR ALTER PROCEDURE dbo.sp_marcar_alerta_enviada
    @id_alerta INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @fecha_envio DATETIME2 = SYSDATETIME();

    -- Verificar si existe la alerta
    IF NOT EXISTS (
        SELECT 1
        FROM alerta
        WHERE id_alerta = @id_alerta
    )
        THROW 50020, 'La alerta no existe.', 1;

    -- Actualizar solo alertas pendiente cuya fecha programada ya haya llegado
    UPDATE alerta
    SET
        estado_alerta = 'ENVIADA',
        fecha_envio = @fecha_envio
    WHERE id_alerta = @id_alerta
      AND estado_alerta = 'PENDIENTE'
      AND fecha_programada <= @fecha_envio;

    -- Verificar si se realizó la actualización
    IF @@ROWCOUNT = 0
        THROW 50021, 'La alerta no está pendiente o su fecha programada aún no ha llegado.', 1;

    -- Mostrar la alerta actualizada
    SELECT *
    FROM alerta
    WHERE id_alerta = @id_alerta;
END;
GO

--Prueba

BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @alerta_prueba INT;

    SELECT TOP 1
        @alerta_prueba = id_alerta
    FROM alerta
    WHERE estado_alerta = 'PENDIENTE'
      AND fecha_programada <= SYSDATETIME()
    ORDER BY fecha_programada;

    IF @alerta_prueba IS NULL
        THROW 50022, 'No existen alertas pendientes listas para enviar.', 1;

    EXEC dbo.sp_marcar_alerta_enviada
        @id_alerta = @alerta_prueba;

    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;
GO

