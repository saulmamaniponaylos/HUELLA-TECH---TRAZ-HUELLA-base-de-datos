--PROCEDIMIENTOS ALMACENADOS 


/* Procedimiento 1: Asignar veterinario a una clínica */
CREATE OR ALTER PROCEDURE dbo.usp_asignar_veterinario_clinica
    @id_clinica     INT,
    @id_veterinario INT,
    @fecha_inicio   DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM clinica_veterinaria WHERE id_clinica = @id_clinica)
        THROW 50101, 'La clínica veterinaria no existe.', 1;

    IF NOT EXISTS (SELECT 1 FROM veterinario WHERE id_veterinario = @id_veterinario)
        THROW 50102, 'El veterinario no existe.', 1;

    IF EXISTS (SELECT 1 FROM veterinario_clinica WHERE id_clinica = @id_clinica AND id_veterinario = @id_veterinario)
        THROW 50103, 'El veterinario ya tiene un vínculo registrado con esta clínica.', 1;

    INSERT INTO veterinario_clinica (id_clinica, id_veterinario, fecha_inicio, fecha_fin)
    VALUES (@id_clinica, @id_veterinario, ISNULL(@fecha_inicio, CONVERT(date, GETDATE())), NULL);
END;
GO

-- Prueba Procedimiento
EXEC dbo.usp_asignar_veterinario_clinica @id_clinica = 1, @id_veterinario = 2;
GO


/* Procedimiento 2: Acreditar una especialidad a un veterinario */
CREATE OR ALTER PROCEDURE dbo.usp_acreditar_especialidad_vet
    @id_veterinario     INT,
    @id_especialidad    INT,
    @fecha_acreditacion DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM veterinario WHERE id_veterinario = @id_veterinario)
        THROW 50111, 'El veterinario no existe.', 1;

    IF NOT EXISTS (SELECT 1 FROM especialidad WHERE id_especialidad = @id_especialidad)
        THROW 50112, 'La especialidad no existe.', 1;

    IF EXISTS (SELECT 1 FROM veterinario_especialidad WHERE id_veterinario = @id_veterinario AND id_especialidad = @id_especialidad)
        THROW 50113, 'El veterinario ya cuenta con esta especialidad acreditada.', 1;

    INSERT INTO veterinario_especialidad (id_veterinario, id_especialidad, fecha_acreditacion)
    VALUES (@id_veterinario, @id_especialidad, ISNULL(@fecha_acreditacion, CONVERT(date, GETDATE())));
END;
GO

-- Pruebas Procedimientos
EXEC dbo.usp_acreditar_especialidad_vet @id_veterinario = 1, @id_especialidad = 2;
GO


/* Procedimiento 3: Registrar convenio entre clínica y albergue */
CREATE OR ALTER PROCEDURE dbo.usp_registrar_convenio_clinica_albergue
    @id_clinica     INT,
    @id_albergue    INT,
    @fecha_convenio DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM clinica_veterinaria WHERE id_clinica = @id_clinica)
        THROW 50121, 'La clínica veterinaria no existe.', 1;

    IF NOT EXISTS (SELECT 1 FROM albergue WHERE id_albergue = @id_albergue)
        THROW 50122, 'El albergue no existe.', 1;

    IF EXISTS (SELECT 1 FROM albergue WHERE id_albergue = @id_albergue AND estado_albergue = 'CLAUSURADO')
        THROW 50123, 'No se puede registrar convenio con un albergue clausurado.', 1;

    IF EXISTS (SELECT 1 FROM clinica_albergue WHERE id_clinica = @id_clinica AND id_albergue = @id_albergue)
        THROW 50124, 'Ya existe un convenio entre esta clínica y este albergue.', 1;

    INSERT INTO clinica_albergue (id_clinica, id_albergue, fecha_convenio)
    VALUES (@id_clinica, @id_albergue, ISNULL(@fecha_convenio, CONVERT(date, GETDATE())));
END;
GO

-- Pruebas Procedimientos
EXEC dbo.usp_registrar_convenio_clinica_albergue @id_clinica = 1, @id_albergue = 2;
GO