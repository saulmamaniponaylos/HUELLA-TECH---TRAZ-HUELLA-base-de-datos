USE TrazHuella;
GO


  --VISTAS 

-- Vista 1: Veterinarios con sus especialidades y fechas de acreditación 
CREATE OR ALTER VIEW dbo.vw_veterinarios_especialidades AS
SELECT
    v.id_veterinario,
    v.numero_colegiatura,
    v.nombres + N' ' + v.apellidos AS veterinario,
    v.correo,
    v.telefono,
    e.id_especialidad,
    e.nombre_especialidad,
    ve.fecha_acreditacion
FROM veterinario v
JOIN veterinario_especialidad ve ON ve.id_veterinario = v.id_veterinario
JOIN especialidad e              ON e.id_especialidad = ve.id_especialidad;
GO

-- Prueba Vista 1
SELECT * FROM dbo.vw_veterinarios_especialidades ORDER BY id_veterinario, fecha_acreditacion;
GO

--Vista 2: Clínicas veterinarias que tienen convenio con algún albergue 
CREATE OR ALTER VIEW dbo.vw_clinicas_convenio_albergue AS
SELECT
    c.id_clinica,
    c.nombre           AS clinica,
    c.distrito         AS distrito_clinica,
    c.telefono         AS telefono_clinica,
    a.id_albergue,
    a.nombre           AS albergue,
    a.distrito         AS distrito_albergue,
    a.estado_albergue,
    ca.fecha_convenio
FROM clinica_veterinaria c
JOIN clinica_albergue ca ON ca.id_clinica  = c.id_clinica
JOIN albergue a          ON a.id_albergue  = ca.id_albergue;
GO

-- Prueba Vista 2
SELECT * FROM dbo.vw_clinicas_convenio_albergue ORDER BY fecha_convenio DESC;
GO

--Vista 3: Veterinarios que siguen trabajando actualmente en una clínica (fecha_fin IS NULL) 
CREATE OR ALTER VIEW dbo.vw_veterinarios_activos_clinica AS
SELECT
    v.id_veterinario,
    v.numero_colegiatura,
    v.nombres + N' ' + v.apellidos AS veterinario,
    c.id_clinica,
    c.nombre                       AS clinica,
    c.distrito,
    vc.fecha_inicio
FROM veterinario v
JOIN veterinario_clinica vc ON vc.id_veterinario = v.id_veterinario
JOIN clinica_veterinaria c  ON c.id_clinica      = vc.id_clinica
WHERE vc.fecha_fin IS NULL;
GO

-- Prueba Vista 3
SELECT * FROM dbo.vw_veterinarios_activos_clinica ORDER BY clinica, veterinario;
GO