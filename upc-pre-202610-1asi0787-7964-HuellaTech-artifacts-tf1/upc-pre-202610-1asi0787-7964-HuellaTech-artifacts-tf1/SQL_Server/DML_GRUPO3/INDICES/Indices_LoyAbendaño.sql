-- ============================================================================
-- ÍNDICES - Módulo: Albergues, Administradores, Especies, Razas y Animales
-- Base de Datos: TrazHuella (SQL Server)
-- ============================================================================

/* Índice 1: Búsqueda rápida de animales por su estado.
   Acelera las consultas de catálogo público ('EN_ADOPCION') y reportes generales 
   que filtran por estado_animal.*/
CREATE NONCLUSTERED INDEX IX_animal_estado_animal
ON animal (estado_animal)
INCLUDE (nombre, id_raza, id_albergue, sexo, tamanio);
GO

-- Prueba de uso
SELECT id_animal, nombre, id_raza, id_albergue
FROM animal
WHERE estado_animal = 'EN_ADOPCION';
GO


/* Índice 2: Índice compuesto por albergue y estado del animal.
   Optimiza el conteo y filtrado de animales dentro de un albergue específico 
   (usado en vistas de resumen, funciones de conteo y traslados por clausura).*/
CREATE NONCLUSTERED INDEX IX_animal_albergue_estado
ON animal (id_albergue, estado_animal)
INCLUDE (nombre, fecha_ingreso);
GO

-- Prueba de uso
SELECT id_animal, nombre, fecha_ingreso
FROM animal
WHERE id_albergue = 1 AND estado_animal = 'EN_ALBERGUE';
GO


/* Índice 3: Clave foránea en tabla raza hacia especie.
   Mejora el rendimiento de los JOIN entre especie y raza, así como el filtrado 
   de razas pertenecientes a una especie concreta.*/
CREATE NONCLUSTERED INDEX IX_raza_id_especie
ON raza (id_especie)
INCLUDE (nombre_raza);
GO

-- Prueba de uso
SELECT id_raza, nombre_raza
FROM raza
WHERE id_especie = 1;
GO
