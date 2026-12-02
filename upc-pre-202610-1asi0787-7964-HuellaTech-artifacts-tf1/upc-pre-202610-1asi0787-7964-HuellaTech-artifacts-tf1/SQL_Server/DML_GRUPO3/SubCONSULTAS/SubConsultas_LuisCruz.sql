/* Subconsulta 1: donantes que donaron (en dinero) más que el promedio */
SELECT dn.id_donante,
       dn.nombre,
       SUM(d.monto) AS total_donado
FROM donante dn
JOIN donacion d ON d.id_donante = dn.id_donante
WHERE d.tipo_donacion = 'MONETARIA'
GROUP BY dn.id_donante, dn.nombre
HAVING SUM(d.monto) > (
        SELECT AVG(t.total)
        FROM (SELECT SUM(monto) AS total
              FROM donacion
              WHERE tipo_donacion = 'MONETARIA'
              GROUP BY id_donante) AS t
      )
ORDER BY total_donado DESC;
GO

/* Subconsulta 2: albergues sin donaciones */
SELECT a.id_albergue, a.nombre, a.distrito
FROM albergue a
WHERE NOT EXISTS (
        SELECT 1
        FROM donacion d
        WHERE d.id_albergue = a.id_albergue
      )
ORDER BY a.id_albergue;
GO

/* Subconsulta 3: donantes que ayudaron a más de un albergue */
SELECT dn.id_donante,
       dn.nombre,
       (SELECT COUNT(DISTINCT d.id_albergue)
        FROM donacion d
        WHERE d.id_donante = dn.id_donante) AS albergues_ayudados
FROM donante dn
WHERE dn.id_donante IN (
        SELECT id_donante
        FROM donacion
        GROUP BY id_donante
        HAVING COUNT(DISTINCT id_albergue) > 1
      )
ORDER BY albergues_ayudados DESC, dn.id_donante;
GO