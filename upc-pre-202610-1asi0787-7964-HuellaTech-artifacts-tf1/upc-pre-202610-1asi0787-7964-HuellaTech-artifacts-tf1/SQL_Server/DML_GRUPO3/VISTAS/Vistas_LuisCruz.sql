-- VISTAS

/*Vista 1: Sirve para saber cuánto dinero entró, quién lo donó y con qué comprobante se sustenta. 
           Cada fila une la donación con su boleta, recibo o voucher.*/
CREATE OR ALTER VIEW vw_donaciones_dinero_comprobante AS
SELECT
    d.id_donacion,
    d.fecha_donacion,
    dn.nombre              AS donante,
    a.nombre               AS albergue,
    d.medio_pago,
    d.monto                AS monto_donado,
    c.tipo_comprobante,
    c.numero_comprobante,
    c.fecha_emision,
    c.monto                AS monto_comprobante,
    c.archivo_url
FROM donacion d
JOIN donante  dn ON dn.id_donante  = d.id_donante
JOIN albergue a  ON a.id_albergue  = d.id_albergue
JOIN comprobante c ON c.id_comprobante = d.id_comprobante
WHERE d.tipo_donacion = 'MONETARIA';

-- Prueba
SELECT * FROM vw_donaciones_dinero_comprobante ORDER BY fecha_donacion;


/* Vista 2: Sirve para saber qué bienes recibió el albergue (alimento, mantas, medicinas, etc.), 
            en qué cantidad y de quién. El dinero no aplica aquí, porque estas donaciones no tienen monto. */
CREATE OR ALTER VIEW vw_donaciones_especie_detalle AS
SELECT
    d.id_donacion,
    d.fecha_donacion,
    dn.nombre            AS donante,
    a.nombre             AS albergue,
    dd.id_detalle,
    dd.descripcion_bien,
    dd.cantidad,
    dd.unidad
FROM donacion d
JOIN donante  dn ON dn.id_donante = d.id_donante
JOIN albergue a  ON a.id_albergue = d.id_albergue
LEFT JOIN detalle_donacion dd ON dd.id_donacion = d.id_donacion
WHERE d.tipo_donacion = 'ESPECIE';

-- Prueba
SELECT * FROM vw_donaciones_especie_detalle    ORDER BY id_donacion, id_detalle;


/* Vista 3: Sirve para comparar los albergues entre sí: cuántas donaciones recibió cada uno, 
            de qué tipo (dinero o especie) y cuánto dinero acumuló. Incluye también los 
            albergues sin donaciones, que aparecen con 0.*/
CREATE OR ALTER VIEW vw_total_donado_por_albergue AS
SELECT
    a.id_albergue,
    a.nombre                                                        AS albergue,
    COUNT(d.id_donacion)                                            AS total_donaciones,
    SUM(CASE WHEN d.tipo_donacion = 'MONETARIA' THEN 1 ELSE 0 END)  AS donaciones_dinero,
    SUM(CASE WHEN d.tipo_donacion = 'ESPECIE'   THEN 1 ELSE 0 END)  AS donaciones_especie,
    ISNULL(SUM(d.monto), 0)                                         AS monto_total_dinero
FROM albergue a
LEFT JOIN donacion d ON d.id_albergue = a.id_albergue
GROUP BY a.id_albergue, a.nombre;

-- Prueba
SELECT * FROM vw_total_donado_por_albergue     ORDER BY monto_total_dinero DESC;