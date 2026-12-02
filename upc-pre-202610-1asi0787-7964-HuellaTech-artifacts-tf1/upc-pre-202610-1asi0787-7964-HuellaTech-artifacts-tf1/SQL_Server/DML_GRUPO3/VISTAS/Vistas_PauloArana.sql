USE TrazHuella;
GO

--Solicitudes pendientes
CREATE OR ALTER VIEW dbo.vw_solicitudes_pendientes
AS
SELECT s.id_solicitud,
       s.fecha_solicitud,
       DATEDIFF(DAY, s.fecha_solicitud, GETDATE()) AS dias_en_espera,
       s.estado_solicitud,
       CONCAT(adp.nombres, ' ', adp.apellidos) AS adoptante,
       adp.documento_identidad,
       adp.telefono,
       adp.correo,
       a.id_animal,
       a.nombre AS animal,
       e.nombre_especie AS especie,
       r.nombre_raza AS raza,
       al.nombre AS albergue,
       s.motivo_solicitud
FROM solicitud_adopcion s
JOIN adoptante adp ON adp.id_adoptante = s.id_adoptante
JOIN animal a      ON a.id_animal      = s.id_animal
JOIN raza r        ON r.id_raza        = a.id_raza
JOIN especie e     ON e.id_especie     = r.id_especie
JOIN albergue al   ON al.id_albergue   = a.id_albergue
WHERE s.estado_solicitud = 'PENDIENTE';
GO

--Adopciones vigentes con adoptante y animal
CREATE OR ALTER VIEW dbo.vw_adopciones_vigentes
AS
SELECT ad.id_adopcion,
       ad.numero_contrato,
       ad.fecha_adopcion,
       ad.fecha_entrega,
       ad.estado_adopcion,
       adp.id_adoptante,
       CONCAT(adp.nombres, ' ', adp.apellidos) AS adoptante,
       adp.documento_identidad,
       adp.distrito_residencia,
       a.id_animal,
       a.nombre AS animal,
       e.nombre_especie AS especie,
       r.nombre_raza AS raza,
       al.nombre AS albergue_origen
FROM adopcion ad
JOIN solicitud_adopcion s ON s.id_solicitud   = ad.id_solicitud
JOIN adoptante adp        ON adp.id_adoptante = s.id_adoptante
JOIN animal a             ON a.id_animal      = ad.id_animal
JOIN raza r               ON r.id_raza        = a.id_raza
JOIN especie e            ON e.id_especie     = r.id_especie
JOIN albergue al          ON al.id_albergue   = a.id_albergue
WHERE ad.estado_adopcion = 'VIGENTE';
GO

--Seguimientos vencidos
CREATE OR ALTER VIEW dbo.vw_seguimientos_vencidos
AS
SELECT sp.id_seguimiento,
       sp.fecha_programada,
       DATEDIFF(DAY, sp.fecha_programada, CAST(GETDATE() AS DATE)) AS dias_vencido,
       sp.estado_seguimiento,
       ad.id_adopcion,
       ad.numero_contrato,
       a.nombre AS animal,
       CONCAT(adp.nombres, ' ', adp.apellidos) AS adoptante,
       adp.telefono,
       adp.correo,
       sp.observaciones
FROM seguimiento_post_adopcion sp
JOIN adopcion ad          ON ad.id_adopcion   = sp.id_adopcion
JOIN solicitud_adopcion s ON s.id_solicitud   = ad.id_solicitud
JOIN adoptante adp        ON adp.id_adoptante = s.id_adoptante
JOIN animal a             ON a.id_animal      = ad.id_animal
WHERE sp.estado_seguimiento = 'VENCIDO'
   OR (sp.estado_seguimiento = 'PENDIENTE' AND sp.fecha_programada < CAST(GETDATE() AS DATE));
GO