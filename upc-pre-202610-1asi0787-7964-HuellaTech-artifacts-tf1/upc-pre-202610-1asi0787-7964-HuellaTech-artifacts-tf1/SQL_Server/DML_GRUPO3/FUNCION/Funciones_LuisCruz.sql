/* Función 1: total donado (en dinero) por un donante */
CREATE OR ALTER FUNCTION dbo.fn_total_donado_por_donante (@id_donante INT)
RETURNS DECIMAL(12,2)
AS
BEGIN
    DECLARE @total DECIMAL(12,2);

    SELECT @total = ISNULL(SUM(monto), 0)
    FROM donacion
    WHERE id_donante = @id_donante
      AND tipo_donacion = 'MONETARIA';

    RETURN @total;
END;
GO


/* Función 2: total donado (en dinero) a un albergue en un periodo */
CREATE OR ALTER FUNCTION dbo.fn_total_donado_albergue_periodo
(
    @id_albergue  INT,
    @fecha_inicio DATE,
    @fecha_fin    DATE
)
RETURNS DECIMAL(12,2)
AS
BEGIN
    DECLARE @total DECIMAL(12,2);

    SELECT @total = ISNULL(SUM(monto), 0)
    FROM donacion
    WHERE id_albergue = @id_albergue
      AND tipo_donacion = 'MONETARIA'
      AND fecha_donacion >= @fecha_inicio
      AND fecha_donacion <  DATEADD(DAY, 1, @fecha_fin);  -- incluye todo el día final

    RETURN @total;
END;
GO


/* Función 3: detalle de una donación (devuelve tabla) */
CREATE OR ALTER FUNCTION dbo.fn_detalle_donacion (@id_donacion INT)
RETURNS TABLE
AS
RETURN
(
    SELECT
        d.id_donacion,
        d.fecha_donacion,
        d.tipo_donacion,
        dn.nombre          AS donante,
        a.nombre           AS albergue,
        d.monto,
        d.medio_pago,
        dd.id_detalle,
        dd.descripcion_bien,
        dd.cantidad,
        dd.unidad
    FROM donacion d
    JOIN donante  dn ON dn.id_donante = d.id_donante
    JOIN albergue a  ON a.id_albergue = d.id_albergue
    LEFT JOIN detalle_donacion dd ON dd.id_donacion = d.id_donacion
    WHERE d.id_donacion = @id_donacion
);
GO


-- Pruebas (cambia los ids por otros que existan en tus datos)
SELECT dbo.fn_total_donado_por_donante(1)                              AS total_donante_1;
SELECT dbo.fn_total_donado_albergue_periodo(1, '2024-01-01', '2024-12-31') AS total_albergue_1_2024;
SELECT * FROM dbo.fn_detalle_donacion(1);

-- Usadas junto con las tablas
SELECT id_donante, nombre, dbo.fn_total_donado_por_donante(id_donante) AS total_donado
FROM donante
ORDER BY total_donado DESC;