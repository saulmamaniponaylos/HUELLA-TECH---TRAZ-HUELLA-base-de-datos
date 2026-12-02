--1_Crear una alerta automáticamente al registrar un tratamiento

USE TrazHuella;
GO

CREATE OR ALTER TRIGGER dbo.trg_crear_alerta_tratamiento
ON dbo.tratamiento
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.alerta
    (
        id_tratamiento,
        id_administrador,
        tipo_alerta,
        canal,
        mensaje,
        fecha_programada,
        estado_alerta
    )
    SELECT
        i.id_tratamiento,
        a.id_administrador_registro,

        CASE
            WHEN i.tipo_tratamiento = 'VACUNA'
                THEN 'VACUNACION'
            ELSE 'CONTROL_MEDICO'
        END,

        'SISTEMA',

        CONCAT(
            N'Próximo control médico de ',
            a.nombre,
            N' programado para ',
            CONVERT(VARCHAR(10),
                    i.fecha_proximo_control, 103)
        ),

        DATEADD(
            HOUR, 8,
            CAST(
                DATEADD(DAY, -1, i.fecha_proximo_control)
                AS DATETIME2
            )
        ),

        'PENDIENTE'

    FROM inserted i
    INNER JOIN diagnostico d
        ON i.id_diagnostico = d.id_diagnostico
    INNER JOIN atencion_veterinaria av
        ON d.id_atencion = av.id_atencion
    INNER JOIN animal a
        ON av.id_animal = a.id_animal

    WHERE i.fecha_proximo_control IS NOT NULL
      AND NOT EXISTS (
          SELECT 1
          FROM alerta al
          WHERE al.id_tratamiento = i.id_tratamiento
      );
END;
GO

--Prueba: Crea un tratamiento temporal y comprueba si se generó automáticamente su alerta.

BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @diagnostico_prueba INT;
    DECLARE @tratamiento_nuevo INT;

    SELECT TOP 1
        @diagnostico_prueba = id_diagnostico
    FROM diagnostico
    ORDER BY id_diagnostico;

    IF @diagnostico_prueba IS NULL
        THROW 50100, 'No hay diagnósticos para la prueba.', 1;

    INSERT INTO tratamiento
    (
        id_diagnostico,
        tipo_tratamiento,
        motivo,
        indicaciones,
        fecha_inicio,
        fecha_proximo_control
    )
    VALUES
    (
        @diagnostico_prueba,
        'MEDICACION',
        N'Prueba de control médico',
        N'Revisión veterinaria programada',
        CONVERT(DATE, GETDATE()),
        DATEADD(DAY, 15, CONVERT(DATE, GETDATE()))
    );

    SET @tratamiento_nuevo = SCOPE_IDENTITY();

    -- Comprobar alerta generada automáticamente
    SELECT *
    FROM alerta
    WHERE id_tratamiento = @tratamiento_nuevo;

    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;
GO

--2_Actualizar el peso del animal al registrar una atención

USE TrazHuella;
GO

CREATE OR ALTER TRIGGER dbo.trg_actualizar_peso_animal
ON dbo.atencion_veterinaria
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    ;WITH animales_afectados AS
    (
        SELECT DISTINCT id_animal
        FROM inserted
        WHERE peso_kg IS NOT NULL
    )
    UPDATE a
    SET a.peso_kg = ultimo.peso_kg
    FROM animal a
    INNER JOIN animales_afectados af
        ON a.id_animal = af.id_animal
    CROSS APPLY
    (
        SELECT TOP 1
            av.peso_kg
        FROM atencion_veterinaria av
        WHERE av.id_animal = a.id_animal
          AND av.peso_kg IS NOT NULL
        ORDER BY
            av.fecha_atencion DESC,
            av.id_atencion DESC
    ) ultimo;
END;
GO

--Prueba: Utilizaremos datos existentes y una transacción de prueba.

BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @animal_prueba INT;
    DECLARE @clinica_prueba INT;
    DECLARE @veterinario_prueba INT;

    SELECT TOP 1
        @animal_prueba = id_animal
    FROM animal
    ORDER BY id_animal;

    SELECT TOP 1
        @clinica_prueba = id_clinica,
        @veterinario_prueba = id_veterinario
    FROM veterinario_clinica
    ORDER BY id_clinica, id_veterinario;

    IF @animal_prueba IS NULL
       OR @clinica_prueba IS NULL
        THROW 50101, 'No hay datos suficientes para probar el trigger.', 1;

    -- Peso anterior del animal
    SELECT id_animal, nombre, peso_kg
    FROM animal
    WHERE id_animal = @animal_prueba;

    -- Registrar nueva atención
    INSERT INTO atencion_veterinaria
    (
        id_animal,
        id_clinica,
        id_veterinario,
        motivo_atencion,
        peso_kg
    )
    VALUES
    (
        @animal_prueba,
        @clinica_prueba,
        @veterinario_prueba,
        N'Control de peso de prueba',
        12.50
    );

    -- Peso actualizado automáticamente
    SELECT id_animal, nombre, peso_kg
    FROM animal
    WHERE id_animal = @animal_prueba;

    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;
GO


--3_Registrar la fecha de envío cuando una alerta cambia a ENVIADA


USE TrazHuella;
GO

CREATE OR ALTER TRIGGER dbo.trg_fecha_envio_alerta
ON dbo.alerta
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @fecha_actual DATETIME2 = SYSDATETIME();

    -- Validar que no se registre un envío
    -- anterior a su fecha programada
    IF EXISTS
    (
        SELECT 1
        FROM inserted i
        INNER JOIN deleted d
            ON i.id_alerta = d.id_alerta
        WHERE i.estado_alerta = 'ENVIADA'
          AND d.estado_alerta = 'PENDIENTE'
          AND i.fecha_envio IS NULL
          AND i.fecha_programada > @fecha_actual
    )
        THROW 50102,
            'La fecha programada de la alerta aún no ha llegado.',
            1;

    -- Completar la fecha de envío automáticamente
    UPDATE a
    SET a.fecha_envio = @fecha_actual
    FROM alerta a
    INNER JOIN inserted i
        ON a.id_alerta = i.id_alerta
    INNER JOIN deleted d
        ON i.id_alerta = d.id_alerta
    WHERE i.estado_alerta = 'ENVIADA'
      AND d.estado_alerta = 'PENDIENTE'
      AND i.fecha_envio IS NULL;
END;
GO

--Prueba: Para garantizar que haya una alerta pendiente cuya fecha programada ya pasó, utilizaremos un --registro existente que cumpla esa condición.

BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @alerta_prueba INT;

    SELECT TOP 1
        @alerta_prueba = id_alerta
    FROM alerta
    WHERE estado_alerta = 'PENDIENTE'
      AND fecha_envio IS NULL
      AND fecha_programada <= SYSDATETIME()
    ORDER BY fecha_programada;

    IF @alerta_prueba IS NULL
        THROW 50103, 'No existen alertas aptas para la prueba.', 1;

    -- Estado anterior
    SELECT id_alerta, estado_alerta, fecha_envio
    FROM alerta
    WHERE id_alerta = @alerta_prueba;

    -- Cambiar solamente el estado
    UPDATE alerta
    SET estado_alerta = 'ENVIADA'
    WHERE id_alerta = @alerta_prueba;

    -- Verificar fecha automática
    SELECT id_alerta, estado_alerta, fecha_envio
    FROM alerta
    WHERE id_alerta = @alerta_prueba;

    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;
GO
