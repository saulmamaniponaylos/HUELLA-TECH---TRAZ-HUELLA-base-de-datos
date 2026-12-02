--TRIGGERS 


/* Trigger 1: Validar que fecha_fin no sea menor que fecha_inicio en veterinario_clinica */
CREATE OR ALTER TRIGGER dbo.trg_veterinario_clinica_validar_fechas
ON dbo.veterinario_clinica
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT (UPDATE(fecha_inicio) OR UPDATE(fecha_fin)) RETURN;

    IF EXISTS (
        SELECT 1
        FROM inserted
        WHERE fecha_fin IS NOT NULL
          AND fecha_fin < fecha_inicio
    )
    BEGIN
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW 50131, 'La fecha de fin no puede ser menor que la fecha de inicio en la clínica.', 1;
    END
END;
GO

/* Trigger 2: No dejar borrar una clínica que tiene atenciones veterinarias registradas */
CREATE OR ALTER TRIGGER dbo.trg_clinica_no_borrar_con_atenciones
ON dbo.clinica_veterinaria
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM deleted d
        JOIN atencion_veterinaria av ON av.id_clinica = d.id_clinica
    )
        THROW 50132, 'No se puede eliminar una clínica veterinaria que tiene atenciones registradas.', 1;

    DELETE cv
    FROM clinica_veterinaria cv
    JOIN deleted d ON d.id_clinica = cv.id_clinica;
END;
GO

/* Trigger 3: Validar formato de colegiatura CMVP- seguido de dígitos */
CREATE OR ALTER TRIGGER dbo.trg_veterinario_validar_colegiatura
ON dbo.veterinario
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT UPDATE(numero_colegiatura) RETURN;

    IF EXISTS (
        SELECT 1
        FROM inserted
        WHERE numero_colegiatura NOT LIKE 'CMVP-[0-9]%'
           OR LEN(numero_colegiatura) < 6
           OR SUBSTRING(numero_colegiatura, 6, LEN(numero_colegiatura)) LIKE '%[^0-9]%'
    )
    BEGIN
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW 50133, 'El número de colegiatura debe iniciar con CMVP- seguido únicamente de números (ej. CMVP-10201).', 1;
    END
END;
GO