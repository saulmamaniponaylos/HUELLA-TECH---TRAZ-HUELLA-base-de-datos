--TRANSACCIONES 


/* Transacción 1: Registrar veterinario, asignarlo a una clínica y acreditar su especialidad */
CREATE OR ALTER PROCEDURE dbo.usp_tx_registrar_vet_clinica_especialidad
    @documento_identidad VARCHAR(15),
    @nombres             NVARCHAR(80),
    @apellidos           NVARCHAR(80),
    @correo              NVARCHAR(120),
    @telefono            VARCHAR(15),
    @numero_colegiatura  VARCHAR(15),
    @id_clinica          INT,
    @id_especialidad     INT,
    @fecha_inicio        DATE = NULL,
    @fecha_acreditacion  DATE = NULL,
    @id_veterinario      INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRAN;

            INSERT INTO veterinario (documento_identidad, nombres, apellidos, correo, telefono, numero_colegiatura)
            VALUES (@documento_identidad, @nombres, @apellidos, @correo, @telefono, @numero_colegiatura);
            SET @id_veterinario = SCOPE_IDENTITY();

            INSERT INTO veterinario_clinica (id_clinica, id_veterinario, fecha_inicio, fecha_fin)
            VALUES (@id_clinica, @id_veterinario, ISNULL(@fecha_inicio, CONVERT(date, GETDATE())), NULL);

            INSERT INTO veterinario_especialidad (id_veterinario, id_especialidad, fecha_acreditacion)
            VALUES (@id_veterinario, @id_especialidad, ISNULL(@fecha_acreditacion, CONVERT(date, GETDATE())));

        COMMIT;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK;
        SET @id_veterinario = NULL;
        THROW;
    END CATCH
END;
GO

-- Prueba Transaccion
DECLARE @nuevo_vet INT;
EXEC dbo.usp_tx_registrar_vet_clinica_especialidad
    @documento_identidad = '41999999',
    @nombres = N'Carlos',
    @apellidos = N'Mendoza Ruiz',
    @correo = 'cmendoza@vetsf.pe',
    @telefono = '963999999',
    @numero_colegiatura = 'CMVP-10999',
    @id_clinica = 1,
    @id_especialidad = 3,
    @id_veterinario = @nuevo_vet OUTPUT;
GO



/* Transacción 2: Dar de baja a un veterinario en todas sus clínicas activas */
CREATE OR ALTER PROCEDURE dbo.usp_tx_baja_veterinario_clinicas
    @id_veterinario     INT,
    @fecha_fin          DATE = NULL,
    @clinicas_cerradas  INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRAN;

            IF NOT EXISTS (SELECT 1 FROM veterinario WITH (UPDLOCK, HOLDLOCK) WHERE id_veterinario = @id_veterinario)
                THROW 50141, 'El veterinario no existe.', 1;

            UPDATE veterinario_clinica
            SET fecha_fin = ISNULL(@fecha_fin, CONVERT(date, GETDATE()))
            WHERE id_veterinario = @id_veterinario
              AND fecha_fin IS NULL;

            SET @clinicas_cerradas = @@ROWCOUNT;

            IF @clinicas_cerradas = 0
                THROW 50142, 'El veterinario no tiene vínculos activos en ninguna clínica.', 1;

        COMMIT;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK;
        SET @clinicas_cerradas = NULL;
        THROW;
    END CATCH
END;
GO

-- Pruebas Transacciones
DECLARE @id_vet INT = 6;
DECLARE @cerradas INT;

EXEC dbo.usp_tx_baja_veterinario_clinicas
    @id_veterinario = @id_vet,
    @clinicas_cerradas = @cerradas OUTPUT;

SELECT 
    v.id_veterinario,
    v.nombres + N' ' + v.apellidos AS veterinario,
    @cerradas                      AS clinicas_cerradas
FROM veterinario v
WHERE v.id_veterinario = @id_vet;
GO


select * from veterinario


/* Transacción 3: Cambiar a un veterinario de clínica (cerrar vínculo actual y abrir nuevo) */

CREATE OR ALTER PROCEDURE dbo.usp_tx_cambiar_veterinario_clinica
    @id_veterinario     INT,
    @id_clinica_origen  INT,
    @id_clinica_destino INT,
    @fecha_cambio       DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @fecha DATE = ISNULL(@fecha_cambio, CONVERT(date, GETDATE()));

    BEGIN TRY
        BEGIN TRAN;

            IF @id_clinica_origen = @id_clinica_destino
                THROW 50151, 'La clínica de destino debe ser distinta a la de origen.', 1;

            IF NOT EXISTS (
                SELECT 1 FROM veterinario_clinica WITH (UPDLOCK, HOLDLOCK)
                WHERE id_veterinario = @id_veterinario
                  AND id_clinica = @id_clinica_origen
                  AND fecha_fin IS NULL
            )
                THROW 50152, 'El veterinario no tiene un vínculo activo en la clínica de origen.', 1;

            UPDATE veterinario_clinica
            SET fecha_fin = @fecha
            WHERE id_veterinario = @id_veterinario
              AND id_clinica = @id_clinica_origen;

            IF EXISTS (SELECT 1 FROM veterinario_clinica WHERE id_clinica = @id_clinica_destino AND id_veterinario = @id_veterinario)
            BEGIN
                UPDATE veterinario_clinica
                SET fecha_inicio = @fecha,
                    fecha_fin = NULL
                WHERE id_clinica = @id_clinica_destino
                  AND id_veterinario = @id_veterinario;
            END
            ELSE
            BEGIN
                INSERT INTO veterinario_clinica (id_clinica, id_veterinario, fecha_inicio, fecha_fin)
                VALUES (@id_clinica_destino, @id_veterinario, @fecha, NULL);
            END

        COMMIT;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK;
        THROW;
    END CATCH
END;
GO

-- Pruebas Transacciones

Select * From veterinario_clinica

DECLARE @nuevo_vet INT;

EXEC dbo.usp_tx_cambiar_veterinario_clinica
    @id_veterinario = 21,
    @id_clinica_origen = 1,
    @id_clinica_destino = 2;
GO