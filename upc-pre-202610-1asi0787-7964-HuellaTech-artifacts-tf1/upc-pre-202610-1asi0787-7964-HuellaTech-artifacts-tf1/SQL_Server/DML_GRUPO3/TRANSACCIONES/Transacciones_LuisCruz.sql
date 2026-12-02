/* Tipo de tabla para pasar varios detalles de una sola vez */
IF TYPE_ID(N'dbo.tt_detalle_donacion') IS NULL
    CREATE TYPE dbo.tt_detalle_donacion AS TABLE
    (
        descripcion_bien NVARCHAR(150)  NOT NULL,
        cantidad         DECIMAL(10,2)  NOT NULL,
        unidad           VARCHAR(20)    NOT NULL
    );
GO

/* Transacción 1: registrar comprobante y donación juntos (todo o nada) */
CREATE OR ALTER PROCEDURE dbo.usp_tx_registrar_comprobante_y_donacion
    @id_albergue        INT,
    @id_donante         INT,
    @medio_pago         VARCHAR(20),
    @monto              DECIMAL(10,2),
    @tipo_comprobante   VARCHAR(10),
    @numero_comprobante VARCHAR(30),
    @fecha_emision      DATE = NULL,
    @archivo_url        NVARCHAR(300) = NULL,
    @id_donacion        INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @id_comprobante INT;

    BEGIN TRY
        BEGIN TRAN;

            INSERT INTO comprobante (tipo_comprobante, numero_comprobante, fecha_emision, monto, archivo_url)
            VALUES (@tipo_comprobante, @numero_comprobante,
                    ISNULL(@fecha_emision, CONVERT(date, GETDATE())), @monto, @archivo_url);
            SET @id_comprobante = SCOPE_IDENTITY();

            INSERT INTO donacion (id_albergue, id_donante, id_comprobante, tipo_donacion, medio_pago, monto)
            VALUES (@id_albergue, @id_donante, @id_comprobante, 'MONETARIA', @medio_pago, @monto);
            SET @id_donacion = SCOPE_IDENTITY();

        COMMIT;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK;
        SET @id_donacion = NULL;
        THROW;
    END CATCH
END;
GO

/* Transacción 2: registrar donación en especie con varios detalles */
CREATE OR ALTER PROCEDURE dbo.usp_tx_registrar_donacion_especie
    @id_albergue INT,
    @id_donante  INT,
    @detalles    dbo.tt_detalle_donacion READONLY,
    @id_donacion INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM @detalles)
            THROW 50031, 'Debe indicar al menos un detalle.', 1;
        IF EXISTS (SELECT 1 FROM @detalles WHERE LTRIM(RTRIM(descripcion_bien)) = '')
            THROW 50032, 'La descripción del bien es obligatoria en todos los detalles.', 1;
        IF NOT EXISTS (SELECT 1 FROM albergue WHERE id_albergue = @id_albergue)
            THROW 50033, 'El albergue no existe.', 1;
        IF NOT EXISTS (SELECT 1 FROM donante WHERE id_donante = @id_donante)
            THROW 50034, 'El donante no existe.', 1;

        BEGIN TRAN;

            INSERT INTO donacion (id_albergue, id_donante, id_comprobante, tipo_donacion, medio_pago, monto)
            VALUES (@id_albergue, @id_donante, NULL, 'ESPECIE', NULL, NULL);
            SET @id_donacion = SCOPE_IDENTITY();

            -- la cantidad > 0 la valida el CHECK de la tabla: si falla, se revierte también la donación
            INSERT INTO detalle_donacion (id_donacion, descripcion_bien, cantidad, unidad)
            SELECT @id_donacion, descripcion_bien, cantidad, unidad FROM @detalles;

        COMMIT;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK;
        SET @id_donacion = NULL;
        THROW;
    END CATCH
END;
GO

/* Transacción 3: anular una donación (se borran el detalle y la donación) */
CREATE OR ALTER PROCEDURE dbo.usp_tx_anular_donacion
    @id_donacion       INT,
    @detalles_borrados INT OUTPUT,
    @simular_fallo     BIT = 0          -- solo para demostrar el rollback en la sustentación
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRAN;

            IF NOT EXISTS (SELECT 1 FROM donacion WITH (UPDLOCK, HOLDLOCK) WHERE id_donacion = @id_donacion)
                THROW 50035, 'La donación no existe.', 1;

            DELETE FROM detalle_donacion WHERE id_donacion = @id_donacion;
            SET @detalles_borrados = @@ROWCOUNT;

            IF @simular_fallo = 1
                THROW 50099, 'Fallo simulado después de borrar los detalles.', 1;

            DELETE FROM donacion WHERE id_donacion = @id_donacion;

        COMMIT;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK;
        SET @detalles_borrados = NULL;
        THROW;
    END CATCH
END;
GO