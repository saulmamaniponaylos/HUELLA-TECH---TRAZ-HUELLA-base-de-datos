--1_Cantidad de atenciones de un animal

CREATE OR ALTER FUNCTION dbo.fn_cantidad_atenciones_animal
(
    @id_animal INT
)
RETURNS INT
AS
BEGIN
    DECLARE @cantidad INT;

    SELECT @cantidad = COUNT(*)
    FROM atencion_veterinaria
    WHERE id_animal = @id_animal;

    RETURN @cantidad;
END;
GO

-- Prueba 1: Consultar las atenciones del animal 1
SELECT dbo.fn_cantidad_atenciones_animal(1)
    AS cantidad_atenciones;

-- Prueba 2: Mostrar las atenciones de todos los animales
SELECT
    a.id_animal,
    a.nombre,
    dbo.fn_cantidad_atenciones_animal(a.id_animal)
        AS cantidad_atenciones
FROM animal a
ORDER BY cantidad_atenciones DESC;

--2_Ultimo peso registrado de un animal

CREATE OR ALTER FUNCTION dbo.fn_ultimo_peso_animal
(
    @id_animal INT
)
RETURNS DECIMAL(6,2)
AS
BEGIN
    DECLARE @ultimo_peso DECIMAL(6,2);

    SELECT TOP 1
        @ultimo_peso = peso_kg
    FROM atencion_veterinaria
    WHERE id_animal = @id_animal
      AND peso_kg IS NOT NULL
    ORDER BY fecha_atencion DESC, id_atencion DESC;

    RETURN @ultimo_peso;
END;
GO

-- Prueba 1: Ultimo peso del animal 1
SELECT dbo.fn_ultimo_peso_animal(1)
    AS Ultimo_peso_kg;

-- Prueba 2: Ultimo peso de todos los animales
SELECT
    a.id_animal,
    a.Nombre,
    dbo.fn_ultimo_peso_animal(a.id_animal)
        AS Ultimo_peso_kg
FROM animal a;


--3_Tratamientos de un animal

CREATE OR ALTER FUNCTION dbo.fn_tratamientos_animal
(
    @id_animal INT
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        a.id_animal,
        a.nombre AS nombre_animal,
        t.id_tratamiento,
        d.descripcion AS diagnostico,
        t.tipo_tratamiento,
        t.medicamento,
        t.motivo,
        t.indicaciones,
        t.fecha_inicio,
        t.fecha_fin,
        t.fecha_proximo_control
    FROM tratamiento t
    INNER JOIN diagnostico d
        ON t.id_diagnostico = d.id_diagnostico
    INNER JOIN atencion_veterinaria av
        ON d.id_atencion = av.id_atencion
    INNER JOIN animal a
        ON av.id_animal = a.id_animal
    WHERE a.id_animal = @id_animal
);
GO

-- Prueba 1: Tratamientos del animal 1
SELECT *
FROM dbo.fn_tratamientos_animal(1);

-- Prueba 2: Ordenar los tratamientos por fecha
SELECT *
FROM dbo.fn_tratamientos_animal(1)
ORDER BY fecha_inicio DESC;

-- Prueba 3: Mostrar solo tratamientos que tengan un proximo control
SELECT *
FROM dbo.fn_tratamientos_animal(1)
WHERE fecha_proximo_control IS NOT NULL;
