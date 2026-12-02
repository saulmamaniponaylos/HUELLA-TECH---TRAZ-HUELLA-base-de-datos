-- F1. balance de un albergue: lo que recibe en dinero menos lo que gasta
CREATE OR ALTER FUNCTION dbo.fn_balance_albergue (@id_albergue INT)
RETURNS TABLE
AS
RETURN
    SELECT al.nombre AS albergue,
           ISNULL((SELECT SUM(monto) FROM donacion WHERE id_albergue = @id_albergue AND tipo_donacion = 'MONETARIA'), 0) AS ingresos,
           ISNULL((SELECT SUM(monto) FROM gasto WHERE id_albergue = @id_albergue), 0) AS gastos,
           ISNULL((SELECT SUM(monto) FROM donacion WHERE id_albergue = @id_albergue AND tipo_donacion = 'MONETARIA'), 0)
         - ISNULL((SELECT SUM(monto) FROM gasto WHERE id_albergue = @id_albergue), 0) AS saldo
    FROM albergue al
    WHERE al.id_albergue = @id_albergue;
GO
SELECT b.* FROM albergue al CROSS APPLY dbo.fn_balance_albergue(al.id_albergue) b WHERE al.id_albergue <= 5;
GO

-- F2. total gastado por un albergue entre dos fechas
CREATE OR ALTER FUNCTION dbo.fn_total_gastos_periodo (@id_albergue INT, @desde DATE, @hasta DATE)
RETURNS DECIMAL(12,2)
AS
BEGIN
    DECLARE @total DECIMAL(12,2);
    SELECT @total = SUM(monto)
    FROM gasto
    WHERE id_albergue = @id_albergue
      AND fecha_gasto BETWEEN @desde AND @hasta;
    RETURN ISNULL(@total, 0);
END;
GO
SELECT id_albergue, nombre,
       dbo.fn_total_gastos_periodo(id_albergue, '2025-01-01', '2025-06-30') AS gasto_primer_semestre
FROM albergue
WHERE id_albergue <= 15;
GO

-- F3. gastos que entran en un reporte
CREATE OR ALTER FUNCTION dbo.fn_gastos_reporte (@id_reporte INT)
RETURNS TABLE
AS
RETURN
    SELECT g.id_gasto, g.fecha_gasto, g.categoria, g.descripcion, g.monto,
           c.tipo_comprobante, c.numero_comprobante
    FROM reporte_gasto rg
    JOIN gasto g       ON g.id_gasto       = rg.id_gasto
    JOIN comprobante c ON c.id_comprobante = g.id_comprobante
    WHERE rg.id_reporte = @id_reporte;
GO
SELECT * FROM dbo.fn_gastos_reporte(3);
GO