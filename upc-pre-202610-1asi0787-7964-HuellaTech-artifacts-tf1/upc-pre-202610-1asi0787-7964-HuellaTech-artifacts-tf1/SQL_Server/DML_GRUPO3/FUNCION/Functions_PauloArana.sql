USE TrazHuella;
GO

--Historial de un adoptante (devuelve tabla)
CREATE OR ALTER FUNCTION dbo.fn_historial_adoptante (@id_adoptante INT)
RETURNS TABLE
AS
RETURN
    SELECT s.id_solicitud,
           s.fecha_solicitud,
           s.estado_solicitud,
           s.fecha_resolucion,
           a.id_animal,
           a.nombre AS animal,
           e.nombre_especie AS especie,
           al.nombre AS albergue,
           ad.id_adopcion,
           ad.numero_contrato,
           ad.fecha_adopcion,
           ad.estado_adopcion,
           (SELECT COUNT(*)
            FROM seguimiento_post_adopcion sp
            WHERE sp.id_adopcion = ad.id_adopcion
              AND sp.estado_seguimiento = 'COMPLETADO') AS seguimientos_completados
    FROM solicitud_adopcion s
    JOIN animal a        ON a.id_animal    = s.id_animal
    JOIN raza r          ON r.id_raza      = a.id_raza
    JOIN especie e       ON e.id_especie   = r.id_especie
    JOIN albergue al     ON al.id_albergue = a.id_albergue
    LEFT JOIN adopcion ad ON ad.id_solicitud = s.id_solicitud
    WHERE s.id_adoptante = @id_adoptante;
GO

--Puntaje de bienestar promedio de un adoptante
CREATE OR ALTER FUNCTION dbo.fn_puntaje_bienestar_adoptante (@id_adoptante INT)
RETURNS DECIMAL(4,2)
AS
BEGIN
    DECLARE @promedio DECIMAL(4,2);

    SELECT @promedio = AVG(CAST(sp.puntaje_bienestar AS DECIMAL(4,2)))
    FROM seguimiento_post_adopcion sp
    JOIN adopcion ad          ON ad.id_adopcion = sp.id_adopcion
    JOIN solicitud_adopcion s ON s.id_solicitud = ad.id_solicitud
    WHERE s.id_adoptante = @id_adoptante
      AND sp.puntaje_bienestar IS NOT NULL;

    RETURN @promedio;
END;
GO

--Días que tardó en resolverse una solicitud
CREATE OR ALTER FUNCTION dbo.fn_dias_resolucion_solicitud (@id_solicitud INT)
RETURNS INT
AS
BEGIN
    DECLARE @dias INT;

    SELECT @dias = DATEDIFF(DAY, fecha_solicitud, fecha_resolucion)
    FROM solicitud_adopcion
    WHERE id_solicitud = @id_solicitud
      AND fecha_resolucion IS NOT NULL;

    RETURN @dias;
END;
GO

-- Pruebas de verificación
SELECT * FROM dbo.fn_historial_adoptante(8);
SELECT id_adoptante, nombres, apellidos, dbo.fn_puntaje_bienestar_adoptante(id_adoptante) AS puntaje_promedio
FROM adoptante WHERE id_adoptante <= 10;
SELECT id_solicitud, estado_solicitud, dbo.fn_dias_resolucion_solicitud(id_solicitud) AS dias_resolucion
FROM solicitud_adopcion WHERE id_solicitud <= 10;
GO