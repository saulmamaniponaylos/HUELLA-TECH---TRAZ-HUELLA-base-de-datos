-- ============================================================================
-- VISTAS - Módulo: Albergues, Administradores, Especies, Razas y Animales
-- Base de Datos: TrazHuella (SQL Server)
-- ============================================================================

/* Vista 1: Animales en adopción con su raza, especie y albergue.
            Sirve para mostrar el catálogo público de mascotas disponibles, 
            incluyendo su edad calculada, tamaño, sexo y datos del albergue.*/
CREATE OR ALTER VIEW vw_animales_en_adopcion AS
SELECT
    an.id_animal,
    an.nombre                                          AS nombre_animal,
    e.nombre_especie                                   AS especie,
    r.nombre_raza                                      AS raza,
    an.sexo,
    an.tamanio,
    an.color,
    an.peso_kg,
    an.temperamento,
    an.fecha_nacimiento,
    DATEDIFF(YEAR, an.fecha_nacimiento, GETDATE())     AS edad_aprox_anios,
    an.fecha_ingreso,
    al.id_albergue,
    al.nombre                                          AS albergue,
    al.distrito                                        AS distrito_albergue
FROM animal an
JOIN raza r      ON r.id_raza     = an.id_raza
JOIN especie e   ON e.id_especie  = r.id_especie
JOIN albergue al ON al.id_albergue = an.id_albergue
WHERE an.estado_animal = 'EN_ADOPCION';
GO

-- Prueba
SELECT * FROM vw_animales_en_adopcion ORDER BY fecha_ingreso DESC;
GO


/* Vista 2: Cantidad de animales por albergue y estado.
            Sirve para conocer la distribución poblacional de cada albergue 
            (en albergue, en adopción, adoptados, fallecidos), incluyendo 
            albergues que aún no tienen animales registrados (aparecen con 0).*/
CREATE OR ALTER VIEW vw_cantidad_animales_por_albergue_estado AS
SELECT
    al.id_albergue,
    al.nombre                                                                AS albergue,
    al.estado_albergue,
    COUNT(an.id_animal)                                                      AS total_animales,
    SUM(CASE WHEN an.estado_animal = 'EN_ALBERGUE' THEN 1 ELSE 0 END)        AS en_albergue,
    SUM(CASE WHEN an.estado_animal = 'EN_ADOPCION' THEN 1 ELSE 0 END)        AS en_adopcion,
    SUM(CASE WHEN an.estado_animal = 'ADOPTADO'    THEN 1 ELSE 0 END)        AS adoptados,
    SUM(CASE WHEN an.estado_animal = 'FALLECIDO'   THEN 1 ELSE 0 END)        AS fallecidos
FROM albergue al
LEFT JOIN animal an ON an.id_albergue = al.id_albergue
GROUP BY al.id_albergue, al.nombre, al.estado_albergue;
GO

-- Prueba
SELECT * FROM vw_cantidad_animales_por_albergue_estado ORDER BY total_animales DESC;
GO


/* Vista 3: Administradores con su albergue.
            Sirve para listar al personal administrativo asignado a cada albergue, 
            junto con sus datos de contacto y el estado operativo del albergue.*/
CREATE OR ALTER VIEW vw_administradores_con_albergue AS
SELECT
    ad.id_administrador,
    ad.documento_identidad,
    ad.nombres + N' ' + ad.apellidos AS nombre_completo,
    ad.correo                        AS correo_admin,
    ad.telefono                      AS telefono_admin,
    ad.fecha_registro,
    al.id_albergue,
    al.nombre                        AS albergue,
    al.distrito,
    al.estado_albergue
FROM administrador ad
JOIN albergue al ON al.id_albergue = ad.id_albergue;
GO

-- Prueba
SELECT * FROM vw_administradores_con_albergue ORDER BY albergue, nombre_completo;
GO
