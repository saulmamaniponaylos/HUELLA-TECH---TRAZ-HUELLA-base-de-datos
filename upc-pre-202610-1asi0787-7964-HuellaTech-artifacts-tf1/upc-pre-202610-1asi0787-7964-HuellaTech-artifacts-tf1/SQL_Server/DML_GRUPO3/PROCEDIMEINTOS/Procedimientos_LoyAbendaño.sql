-- ============================================================================
-- PROCEDIMIENTOS ALMACENADOS - Módulo: Albergues, Administradores, Especies, Razas y Animales
-- Base de Datos: TrazHuella (SQL Server)
-- ============================================================================

/* Procedimiento 1: Registrar un nuevo animal.
   Sirve para dar de alta a un animal rescatado en un albergue, validando que 
   el albergue esté activo y que el administrador pertenezca a dicho albergue.*/
CREATE OR ALTER PROCEDURE sp_registrar_animal
    @id_raza                   INT,
    @id_albergue               INT,
    @id_administrador_registro INT,
    @nombre                    NVARCHAR(60),
    @fecha_nacimiento          DATE = NULL,
    @sexo                      CHAR(1),
    @tamanio                   VARCHAR(10) = NULL,
    @color                     NVARCHAR(40),
    @temperamento              NVARCHAR(200) = NULL,
    @peso_kg                   DECIMAL(6,2) = NULL,
    @lugar_rescate             NVARCHAR(150) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (
        SELECT 1 FROM albergue 
        WHERE id_albergue = @id_albergue AND estado_albergue = 'ACTIVO'
    )
    BEGIN
        RAISERROR('El albergue no existe o no se encuentra ACTIVO.', 16, 1);
        RETURN;
    END

    IF NOT EXISTS (
        SELECT 1 FROM administrador 
        WHERE id_administrador = @id_administrador_registro AND id_albergue = @id_albergue
    )
    BEGIN
        RAISERROR('El administrador no pertenece al albergue indicado.', 16, 1);
        RETURN;
    END

    INSERT INTO animal (
        id_raza, id_albergue, id_administrador_registro, nombre,
        fecha_nacimiento, sexo, tamanio, color, temperamento,
        peso_kg, fecha_ingreso, lugar_rescate, estado_animal
    )
    VALUES (
        @id_raza, @id_albergue, @id_administrador_registro, @nombre,
        @fecha_nacimiento, @sexo, @tamanio, @color, @temperamento,
        @peso_kg, CONVERT(DATE, GETDATE()), @lugar_rescate, 'EN_ALBERGUE'
    );

    SELECT SCOPE_IDENTITY() AS id_animal_registrado;
END;
GO

-- Prueba
-- EXEC sp_registrar_animal 1, 1, 1, N'Max', '2024-03-10', 'M', 'MEDIANO', N'Marrón', N'Dócil', 14.50, N'Av. Arequipa';
GO


/* Procedimiento 2: Cambiar el estado de un animal.
   Sirve para actualizar el ciclo de vida del animal ('EN_ALBERGUE', 
   'EN_ADOPCION', 'ADOPTADO', 'FALLECIDO'), evitando cambios sobre animales fallecidos.*/
CREATE OR ALTER PROCEDURE sp_cambiar_estado_animal
    @id_animal    INT,
    @nuevo_estado VARCHAR(15)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @estado_actual VARCHAR(15);

    SELECT @estado_actual = estado_animal
    FROM animal
    WHERE id_animal = @id_animal;

    IF @estado_actual IS NULL
    BEGIN
        RAISERROR('El animal especificado no existe.', 16, 1);
        RETURN;
    END

    IF @estado_actual = 'FALLECIDO'
    BEGIN
        RAISERROR('No se puede cambiar el estado de un animal fallecido.', 16, 1);
        RETURN;
    END

    UPDATE animal
    SET estado_animal = @nuevo_estado
    WHERE id_animal = @id_animal;
END;
GO

-- Prueba
-- EXEC sp_cambiar_estado_animal @id_animal = 1, @nuevo_estado = 'EN_ADOPCION';
GO


/* Procedimiento 3: Pasar un animal a otro albergue.
   Sirve para trasladar un animal hacia un albergue destino que esté ACTIVO, 
   actualizando además el administrador responsable del registro en el nuevo albergue.*/
CREATE OR ALTER PROCEDURE sp_trasladar_animal_albergue
    @id_animal                INT,
    @id_albergue_destino      INT,
    @id_administrador_destino INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM animal WHERE id_animal = @id_animal)
    BEGIN
        RAISERROR('El animal especificado no existe.', 16, 1);
        RETURN;
    END

    IF NOT EXISTS (
        SELECT 1 FROM albergue 
        WHERE id_albergue = @id_albergue_destino AND estado_albergue = 'ACTIVO'
    )
    BEGIN
        RAISERROR('El albergue de destino no existe o no está ACTIVO.', 16, 1);
        RETURN;
    END

    IF NOT EXISTS (
        SELECT 1 FROM administrador 
        WHERE id_administrador = @id_administrador_destino AND id_albergue = @id_albergue_destino
    )
    BEGIN
        RAISERROR('El administrador destino no pertenece al albergue destino.', 16, 1);
        RETURN;
    END

    UPDATE animal
    SET id_albergue               = @id_albergue_destino,
        id_administrador_registro = @id_administrador_destino
    WHERE id_animal = @id_animal;
END;
GO

-- Prueba
-- EXEC sp_trasladar_animal_albergue @id_animal = 1, @id_albergue_destino = 2, @id_administrador_destino = 3;
GO
