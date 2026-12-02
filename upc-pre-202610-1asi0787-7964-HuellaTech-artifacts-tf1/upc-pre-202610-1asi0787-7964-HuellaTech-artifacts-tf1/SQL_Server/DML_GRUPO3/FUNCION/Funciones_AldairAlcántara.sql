
--FUNCIONES 

/* Función 1: Cantidad de especialidades acreditadas de un veterinario */
CREATE OR ALTER FUNCTION dbo.fn_cantidad_especialidades_vet (@id_veterinario INT)
RETURNS INT
AS
BEGIN
    DECLARE @cantidad INT;

    SELECT @cantidad = COUNT(*)
    FROM veterinario_especialidad
    WHERE id_veterinario = @id_veterinario;

    RETURN ISNULL(@cantidad, 0);
END;
GO

-- Prueba Funcion
SELECT id_veterinario, nombres, apellidos, dbo.fn_cantidad_especialidades_vet(id_veterinario) AS total_especialidades
FROM veterinario;

/* Función 2: Clínicas con convenio de un albergue específico (devuelve tabla) */
CREATE OR ALTER FUNCTION dbo.fn_clinicas_por_albergue (@id_albergue INT)
RETURNS TABLE
AS
RETURN
(
    SELECT
        a.id_albergue,
        a.nombre          AS albergue,
        c.id_clinica,
        c.nombre          AS clinica,
        c.direccion,
        c.distrito,
        c.telefono,
        c.correo,
        ca.fecha_convenio
    FROM clinica_albergue ca
    JOIN clinica_veterinaria c ON c.id_clinica  = ca.id_clinica
    JOIN albergue a            ON a.id_albergue = ca.id_albergue
    WHERE ca.id_albergue = @id_albergue
);
GO


-- Prueba Funcion

SELECT * FROM dbo.fn_clinicas_por_albergue(6);

/* Función 3: Años transcurridos desde una fecha de acreditación */
CREATE OR ALTER FUNCTION dbo.fn_anios_desde_acreditacion (@fecha_acreditacion DATE)
RETURNS INT
AS
BEGIN
    IF @fecha_acreditacion IS NULL RETURN NULL;

    DECLARE @hoy DATE = CONVERT(date, GETDATE());

    RETURN (YEAR(@hoy) - YEAR(@fecha_acreditacion))
           - CASE
               WHEN (MONTH(@hoy) * 100 + DAY(@hoy)) < (MONTH(@fecha_acreditacion) * 100 + DAY(@fecha_acreditacion))
               THEN 1
               ELSE 0
             END;
END;
GO

-- Prueba Funcion

SELECT id_veterinario, id_especialidad, fecha_acreditacion,
       dbo.fn_anios_desde_acreditacion(fecha_acreditacion) AS anios_experiencia
FROM veterinario_especialidad;
GO

