-- ÍNDICES 


/* Índice 1: Búsqueda de clínicas por veterinario */
CREATE NONCLUSTERED INDEX IX_veterinario_clinica_id_veterinario
ON dbo.veterinario_clinica (id_veterinario)
INCLUDE (fecha_inicio, fecha_fin);
GO

-- Prueba Índice 1
SELECT 
    id_veterinario,
    id_clinica,
    fecha_inicio,
    fecha_fin
FROM dbo.veterinario_clinica
WHERE id_veterinario = 1;
GO

/* Índice 2: Búsqueda de veterinarios por especialidad */
CREATE NONCLUSTERED INDEX IX_veterinario_especialidad_id_especialidad
ON dbo.veterinario_especialidad (id_especialidad)
INCLUDE (fecha_acreditacion);
GO

-- Prueba Índice 2
SELECT 
    id_especialidad,
    id_veterinario,
    fecha_acreditacion
FROM dbo.veterinario_especialidad
WHERE id_especialidad = 1;
GO

/* Índice 3: Búsqueda y filtrado de clínicas por distrito */
CREATE NONCLUSTERED INDEX IX_clinica_veterinaria_distrito
ON dbo.clinica_veterinaria (distrito)
INCLUDE (nombre, telefono, direccion);
GO

-- Prueba Índice 3
SELECT 
    distrito,
    nombre,
    telefono,
    direccion
FROM dbo.clinica_veterinaria
WHERE distrito = 'Miraflores';
GO