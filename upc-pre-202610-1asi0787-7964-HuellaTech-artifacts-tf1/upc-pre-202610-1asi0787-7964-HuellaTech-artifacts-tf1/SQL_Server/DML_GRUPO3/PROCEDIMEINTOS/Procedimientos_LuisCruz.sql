/* Procedimiento 2: registrar donación en dinero con su comprobante */
CREATE OR ALTER PROCEDURE dbo.usp_registrar_donacion_dinero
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

    IF NOT EXISTS (SELECT 1 FROM albergue WHERE id_albergue = @id_albergue)
        THROW 50001, 'El albergue no existe.', 1;

    IF NOT EXISTS (SELECT 1 FROM donante WHERE id_donante = @id_donante)
        THROW 50002, 'El donante no existe.', 1;

    IF @monto IS NULL OR @monto <= 0
        THROW 50003, 'El monto debe ser mayor a cero.', 1;

    IF @medio_pago NOT IN ('BANCARIO_DIGITAL','BILLETERA_DIGITAL','EFECTIVO','DEPOSITO')
        THROW 50004, 'Medio de pago no válido.', 1;

    IF EXISTS (SELECT 1 FROM comprobante
               WHERE tipo_comprobante = @tipo_comprobante
                 AND numero_comprobante = @numero_comprobante)
        THROW 50005, 'Ya existe un comprobante con ese tipo y número.', 1;

    DECLARE @id_comprobante INT;

    INSERT INTO comprobante (tipo_comprobante, numero_comprobante, fecha_emision, monto, archivo_url)
    VALUES (@tipo_comprobante, @numero_comprobante,
            ISNULL(@fecha_emision, CONVERT(date, GETDATE())), @monto, @archivo_url);

    SET @id_comprobante = SCOPE_IDENTITY();

    INSERT INTO donacion (id_albergue, id_donante, id_comprobante, tipo_donacion, medio_pago, monto)
    VALUES (@id_albergue, @id_donante, @id_comprobante, 'MONETARIA', @medio_pago, @monto);

    SET @id_donacion = SCOPE_IDENTITY();
END;
GO

/* Procedimiento 3: agregar detalle a una donación en especie */
CREATE OR ALTER PROCEDURE dbo.usp_agregar_detalle_donacion
    @id_donacion      INT,
    @descripcion_bien NVARCHAR(150),
    @cantidad         DECIMAL(10,2),
    @unidad           VARCHAR(20),
    @id_detalle       INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM donacion WHERE id_donacion = @id_donacion)
        THROW 50011, 'La donación no existe.', 1;

    IF NOT EXISTS (SELECT 1 FROM donacion
                   WHERE id_donacion = @id_donacion AND tipo_donacion = 'ESPECIE')
        THROW 50012, 'Solo se puede agregar detalle a donaciones en especie.', 1;

    IF @descripcion_bien IS NULL OR LTRIM(RTRIM(@descripcion_bien)) = ''
        THROW 50013, 'La descripción del bien es obligatoria.', 1;

    IF @cantidad IS NULL OR @cantidad <= 0
        THROW 50014, 'La cantidad debe ser mayor a cero.', 1;

    INSERT INTO detalle_donacion (id_donacion, descripcion_bien, cantidad, unidad)
    VALUES (@id_donacion, @descripcion_bien, @cantidad, @unidad);

    SET @id_detalle = SCOPE_IDENTITY();
END;
GO


-- Pruebas (insertan filas nuevas; ajusta los ids a tus datos)
DECLARE @don INT, @det INT;

EXEC dbo.usp_registrar_donacion_dinero
     @id_albergue = 1, @id_donante = 1, @medio_pago = 'EFECTIVO', @monto = 150.00,
     @tipo_comprobante = 'RECIBO', @numero_comprobante = 'R001-TEST01',
     @id_donacion = @don OUTPUT;
SELECT @don AS id_donacion_nueva;
SELECT * FROM vw_donaciones_dinero_comprobante WHERE id_donacion = @don;

DECLARE @esp INT = (SELECT TOP 1 id_donacion FROM donacion WHERE tipo_donacion = 'ESPECIE');
EXEC dbo.usp_agregar_detalle_donacion
     @id_donacion = @esp, @descripcion_bien = N'Alimento balanceado',
     @cantidad = 10, @unidad = 'kg', @id_detalle = @det OUTPUT;
SELECT * FROM dbo.fn_detalle_donacion(@esp);

-- Prueba de error: detalle sobre una donación en dinero (debe fallar con 50012)
EXEC dbo.usp_agregar_detalle_donacion
     @id_donacion = @don, @descripcion_bien = N'Mantas', @cantidad = 2, @unidad = 'unidad', @id_detalle = @det OUTPUT;