-- S1. gastos que estan por encima del promedio de su categoria
SELECT g.id_gasto, g.categoria, g.descripcion, g.monto
FROM gasto g
WHERE g.monto > (SELECT AVG(g2.monto) FROM gasto g2 WHERE g2.categoria = g.categoria)
ORDER BY g.categoria, g.monto DESC;
GO

-- S2. albergues que gastan mas de lo que reciben en dinero
SELECT al.id_albergue, al.nombre,
       (SELECT SUM(monto) FROM gasto g WHERE g.id_albergue = al.id_albergue) AS total_gastos,
       (SELECT ISNULL(SUM(monto), 0) FROM donacion d
        WHERE d.id_albergue = al.id_albergue AND d.tipo_donacion = 'MONETARIA') AS total_donado
FROM albergue al
WHERE (SELECT SUM(monto) FROM gasto g WHERE g.id_albergue = al.id_albergue)
    > (SELECT ISNULL(SUM(monto), 0) FROM donacion d
       WHERE d.id_albergue = al.id_albergue AND d.tipo_donacion = 'MONETARIA');
GO

-- S3. administradores que todavia no han registrado ningun gasto
SELECT ad.id_administrador, CONCAT(ad.nombres, ' ', ad.apellidos) AS administrador, al.nombre AS albergue
FROM administrador ad
JOIN albergue al ON al.id_albergue = ad.id_albergue
WHERE ad.id_administrador NOT IN (SELECT id_administrador_registro FROM gasto);
GO