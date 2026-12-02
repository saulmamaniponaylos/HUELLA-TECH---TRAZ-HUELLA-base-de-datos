-- ============================================================================
-- FUNCIONES - Módulo: Albergues, Administradores, Especies, Razas y Animales
-- Base de Datos: TrazHuella (SQL Server)
-- ============================================================================

/* Función 1 (Escalar): Edad del animal en años exactos.
   Sirve para calcular la edad actual de un animal a partir de su fecha de 
   nacimiento, descontando un año si aún no ha cumplido años en el año en curso.
   Devuelve NULL si la fecha de nacimiento es desconocida.*/
CREATE OR ALTER FUNCTION fn_edad_animal (
    @fecha_nacimiento DATE
)
RETURNS INT
AS
BEGIN
    DECLARE @edad INT;

    IF @fecha_nacimiento IS NULL
        RETURN NULL;

    SET @edad = DATEDIFF(YEAR, @fecha_nacimiento, CONVERT(DATE, GETDATE()))
              - CASE 
                    WHEN MONTH(@fecha_nacimiento) > MONTH(GETDATE())
                      OR (MONTH(@fecha_nacimiento) = MONTH(GETDATE()) AND DAY(@fecha_nacimiento) > DAY(GETDATE()))
                    THEN 1 
                    ELSE 0 
                END;

    RETURN CASE WHEN @edad < 0 THEN 0 ELSE @edad END;
END;
GO

-- Prueba
SELECT 
    id_animal,
    nombre,
    fecha_nacimiento,
    dbo.fn_edad_animal(fecha_nacimiento) AS edad_anios
FROM animal;
GO


/* Función 2 (Escalar): Total de animales activos de un albergue.
   Sirve para obtener rápidamente cuántos animales residen actualmente en un 
   albergue específico (estados 'EN_ALBERGUE' y 'EN_ADOPCION').*/
CREATE OR ALTER FUNCTION fn_total_animales_albergue (
    @id_albergue INT
)
RETURNS INT
AS
BEGIN
    DECLARE @total INT;

    SELECT @total = COUNT(*)
    FROM animal
    WHERE id_albergue = @id_albergue
      AND estado_animal IN ('EN_ALBERGUE', 'EN_ADOPCION');

    RETURN ISNULL(@total, 0);
END;
GO

-- Prueba
SELECT 
    id_albergue,
    nombre,
    dbo.fn_total_animales_albergue(id_albergue) AS animales_actuales
FROM albergue;
GO


/* Función 3 (Con valores de tabla en línea): Animales de una especie.
   Sirve para consultar todos los animales registrados que pertenecen a una 
   especie determinada (por nombre de especie), devolviendo una tabla con su 
   raza, estado y albergue actual.*/
CREATE OR ALTER FUNCTION fn_animales_por_especie (
    @nombre_especie NVARCHAR(50)
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        an.id_animal,
        an.nombre        AS nombre_animal,
        e.nombre_especie AS especie,
        r.nombre_raza    AS raza,
        an.sexo,
        an.tamanio,
        an.peso_kg,
        an.estado_animal,
        al.nombre        AS albergue
    FROM animal an
    JOIN raza r      ON r.id_raza      = an.id_raza
    JOIN especie e   ON e.id_especie   = r.id_especie
    JOIN albergue al ON al.id_albergue = an.id_albergue
    WHERE e.nombre_especie = @nombre_especie
);
GO

-- Prueba
SELECT * FROM dbo.fn_animales_por_especie(N'Perro');
GO
