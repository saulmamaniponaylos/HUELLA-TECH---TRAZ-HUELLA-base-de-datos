/* ==================================================================
   INTEGRANTE: ABENDAÑO HUARANCCA, LOY BERRY
   Tablas: especie, raza, albergue, administrador, adoptante
   ================================================================== */

/* ================== TABLAS MAESTRAS (20) ================== */
SET IDENTITY_INSERT especie ON;
INSERT INTO especie (id_especie, nombre_especie, descripcion) VALUES
    (1, 'Perro', 'Canis lupus familiaris'),
    (2, 'Gato', 'Felis catus'),
    (3, 'Conejo', 'Oryctolagus cuniculus'),
    (4, N'Hámster', N'Roedor pequeño doméstico'),
    (5, 'Cuy', 'Cavia porcellus'),
    (6, 'Loro', 'Ave psitaciforme'),
    (7, 'Tortuga', 'Reptil quelonio'),
    (8, N'Hurón', 'Mustela putorius furo'),
    (9, 'Chinchilla', 'Roedor andino'),
    (10, 'Periquito', 'Melopsittacus undulatus'),
    (11, 'Canario', 'Serinus canaria'),
    (12, 'Erizo', 'Erizo pigmeo africano'),
    (13, 'Iguana', 'Iguana iguana'),
    (14, 'Pato', 'Anas platyrhynchos'),
    (15, 'Gallina', 'Gallus gallus domesticus'),
    (16, 'Caballo', 'Equus ferus caballus'),
    (17, 'Burro', 'Equus africanus asinus'),
    (18, 'Cabra', 'Capra hircus'),
    (19, 'Oveja', 'Ovis aries'),
    (20, 'Cerdo vietnamita', 'Sus scrofa domesticus (mini)');
SET IDENTITY_INSERT especie OFF;
GO

/* ---------- raza (20 registros) ---------- */
SET IDENTITY_INSERT raza ON;
INSERT INTO raza (id_raza, id_especie, nombre_raza, descripcion) VALUES
    (1, 1, 'Mestizo', 'Raza mestizo'),
    (2, 1, 'Labrador Retriever', 'Raza labrador retriever'),
    (3, 1, N'Pastor Alemán', N'Raza pastor alemán'),
    (4, 1, 'Shih Tzu', 'Raza shih tzu'),
    (5, 1, 'Schnauzer', 'Raza schnauzer'),
    (6, 1, 'Pitbull', 'Raza pitbull'),
    (7, 1, 'Beagle', 'Raza beagle'),
    (8, 1, 'Chihuahua', 'Raza chihuahua'),
    (9, 1, N'Perro sin pelo del Perú', N'Raza perro sin pelo del perú'),
    (10, 1, 'Golden Retriever', 'Raza golden retriever'),
    (11, 2, 'Mestizo', 'Raza mestizo'),
    (12, 2, N'Siamés', N'Raza siamés'),
    (13, 2, 'Persa', 'Raza persa'),
    (14, 2, 'Angora', 'Raza angora'),
    (15, 2, N'Bengalí', N'Raza bengalí'),
    (16, 3, N'Cabeza de León', N'Raza cabeza de león'),
    (17, 4, 'Sirio', 'Raza sirio'),
    (18, 5, 'Peruano', 'Raza peruano'),
    (19, 6, 'Amazona', 'Raza amazona'),
    (20, 9, N'Estándar', N'Raza estándar');
SET IDENTITY_INSERT raza OFF;
GO

/* ---------- albergue (20 registros) ---------- */
SET IDENTITY_INSERT albergue ON;
INSERT INTO albergue (id_albergue, nombre, direccion, distrito, telefono, correo, estado_albergue) VALUES
    (1, 'Albergue Huellitas Miraflores', 'Av. Principal 107', 'Miraflores', '014000001', 'contacto01@huellitas.pe', 'ACTIVO'),
    (2, 'Albergue Huellitas San Isidro', 'Av. Principal 114', 'San Isidro', '014000002', 'contacto02@huellitas.pe', 'ACTIVO'),
    (3, 'Albergue Huellitas Surco', 'Av. Principal 121', 'Surco', '014000003', 'contacto03@huellitas.pe', 'ACTIVO'),
    (4, 'Albergue Huellitas La Molina', 'Av. Principal 128', 'La Molina', '014000004', 'contacto04@huellitas.pe', 'ACTIVO'),
    (5, 'Albergue Huellitas San Borja', 'Av. Principal 135', 'San Borja', '014000005', 'contacto05@huellitas.pe', 'ACTIVO'),
    (6, 'Albergue Huellitas Barranco', 'Av. Principal 142', 'Barranco', '014000006', 'contacto06@huellitas.pe', 'ACTIVO'),
    (7, 'Albergue Huellitas Lince', 'Av. Principal 149', 'Lince', '014000007', 'contacto07@huellitas.pe', 'ACTIVO'),
    (8, N'Albergue Huellitas Jesús María', 'Av. Principal 156', N'Jesús María', '014000008', 'contacto08@huellitas.pe', 'ACTIVO'),
    (9, 'Albergue Huellitas Pueblo Libre', 'Av. Principal 163', 'Pueblo Libre', '014000009', 'contacto09@huellitas.pe', 'ACTIVO'),
    (10, 'Albergue Huellitas Magdalena', 'Av. Principal 170', 'Magdalena', '014000010', 'contacto10@huellitas.pe', 'ACTIVO'),
    (11, 'Albergue Huellitas San Miguel', 'Av. Principal 177', 'San Miguel', '014000011', 'contacto11@huellitas.pe', 'ACTIVO'),
    (12, 'Albergue Huellitas Chorrillos', 'Av. Principal 184', 'Chorrillos', '014000012', 'contacto12@huellitas.pe', 'ACTIVO'),
    (13, 'Albergue Huellitas Los Olivos', 'Av. Principal 191', 'Los Olivos', '014000013', 'contacto13@huellitas.pe', 'ACTIVO'),
    (14, 'Albergue Huellitas Comas', 'Av. Principal 198', 'Comas', '014000014', 'contacto14@huellitas.pe', 'ACTIVO'),
    (15, 'Albergue Huellitas Ate', 'Av. Principal 205', 'Ate', '014000015', 'contacto15@huellitas.pe', 'ACTIVO'),
    (16, 'Albergue Huellitas San Juan de Lurigancho', 'Av. Principal 212', 'San Juan de Lurigancho', '014000016', 'contacto16@huellitas.pe', 'ACTIVO'),
    (17, 'Albergue Huellitas Villa El Salvador', 'Av. Principal 219', 'Villa El Salvador', '014000017', 'contacto17@huellitas.pe', 'ACTIVO'),
    (18, N'Albergue Huellitas Breña', 'Av. Principal 226', N'Breña', '014000018', 'contacto18@huellitas.pe', 'INACTIVO'),
    (19, N'Albergue Huellitas Rímac', 'Av. Principal 233', N'Rímac', '014000019', 'contacto19@huellitas.pe', 'INACTIVO'),
    (20, 'Albergue Huellitas Callao', 'Av. Principal 240', 'Callao', '014000020', 'contacto20@huellitas.pe', 'CLAUSURADO');
SET IDENTITY_INSERT albergue OFF;
GO

/* ---------- administrador (20 registros) ---------- */
SET IDENTITY_INSERT administrador ON;
INSERT INTO administrador (id_administrador, id_albergue, documento_identidad, nombres, apellidos, correo, telefono, fecha_registro) VALUES
    (1, 1, '70001111', 'Luis', N'Quispe Huamán', 'admin01@huellitas.pe', '981000001', '2024-01-01T09:00:00'),
    (2, 2, '70002222', N'María', N'García Torres', 'admin02@huellitas.pe', '981000002', '2024-01-02T09:00:00'),
    (3, 3, '70003333', 'Carlos', 'Rojas Flores', 'admin03@huellitas.pe', '981000003', '2024-01-03T09:00:00'),
    (4, 4, '70004444', 'Ana', 'Mendoza Castillo', 'admin04@huellitas.pe', '981000004', '2024-01-04T09:00:00'),
    (5, 5, '70005555', 'Jorge', N'Vargas Ríos', 'admin05@huellitas.pe', '981000005', '2024-01-05T09:00:00'),
    (6, 6, '70006666', N'Lucía', N'Chávez Paredes', 'admin06@huellitas.pe', '981000006', '2024-01-06T09:00:00'),
    (7, 7, '70007777', 'Pedro', N'Ramírez Soto', 'admin07@huellitas.pe', '981000007', '2024-01-07T09:00:00'),
    (8, 8, '70008888', 'Rosa', N'Gutiérrez Vega', 'admin08@huellitas.pe', '981000008', '2024-01-08T09:00:00'),
    (9, 9, '70009999', 'Miguel', N'Sánchez Ruiz', 'admin09@huellitas.pe', '981000009', '2024-01-09T09:00:00'),
    (10, 10, '70011110', 'Carmen', N'Díaz Cárdenas', 'admin10@huellitas.pe', '981000010', '2024-01-10T09:00:00'),
    (11, 11, '70012221', N'José', N'Morales Peña', 'admin11@huellitas.pe', '981000011', '2024-01-11T09:00:00'),
    (12, 12, '70013332', 'Elena', 'Herrera Salas', 'admin12@huellitas.pe', '981000012', '2024-01-12T09:00:00'),
    (13, 13, '70014443', N'Raúl', N'Castro León', 'admin13@huellitas.pe', '981000013', '2024-01-13T09:00:00'),
    (14, 14, '70015554', N'Sofía', 'Silva Ortiz', 'admin14@huellitas.pe', '981000014', '2024-01-14T09:00:00'),
    (15, 15, '70016665', 'Diego', 'Romero Cruz', 'admin15@huellitas.pe', '981000015', '2024-01-15T09:00:00'),
    (16, 16, '70017776', 'Valeria', N'Navarro Ibáñez', 'admin16@huellitas.pe', '981000016', '2024-01-16T09:00:00'),
    (17, 17, '70018887', N'Andrés', 'Ramos Aguilar', 'admin17@huellitas.pe', '981000017', '2024-01-17T09:00:00'),
    (18, 18, '70019998', 'Paola', N'Medina Núñez', 'admin18@huellitas.pe', '981000018', '2024-01-18T09:00:00'),
    (19, 19, '70021109', 'Fernando', 'Espinoza Lazo', 'admin19@huellitas.pe', '981000019', '2024-01-19T09:00:00'),
    (20, 20, '70022220', 'Gabriela', N'Huertas Vílchez', 'admin20@huellitas.pe', '981000020', '2024-01-20T09:00:00');
SET IDENTITY_INSERT administrador OFF;
GO

/* ---------- adoptante (20 registros) ---------- */
SET IDENTITY_INSERT adoptante ON;
INSERT INTO adoptante (id_adoptante, documento_identidad, nombres, apellidos, correo, telefono, distrito_residencia) VALUES
    (1, '45002357', N'José', N'Chávez Paredes', 'adoptante01@gmail.com', '972000001', 'San Borja'),
    (2, '45004714', 'Elena', N'Ramírez Soto', 'adoptante02@gmail.com', '972000002', 'Barranco'),
    (3, '45007071', N'Raúl', N'Gutiérrez Vega', 'adoptante03@gmail.com', '972000003', 'Lince'),
    (4, '45009428', N'Sofía', N'Sánchez Ruiz', 'adoptante04@gmail.com', '972000004', N'Jesús María'),
    (5, '45011785', 'Diego', N'Díaz Cárdenas', 'adoptante05@gmail.com', '972000005', 'Pueblo Libre'),
    (6, '45014142', 'Valeria', N'Morales Peña', 'adoptante06@gmail.com', '972000006', 'Magdalena'),
    (7, '45016499', N'Andrés', 'Herrera Salas', 'adoptante07@gmail.com', '972000007', 'San Miguel'),
    (8, '45018856', 'Paola', N'Castro León', 'adoptante08@gmail.com', '972000008', 'Chorrillos'),
    (9, '45021213', 'Fernando', 'Silva Ortiz', 'adoptante09@gmail.com', '972000009', 'Los Olivos'),
    (10, '45023570', 'Gabriela', 'Romero Cruz', 'adoptante10@gmail.com', '972000010', 'Comas'),
    (11, '45025927', 'Luis', N'Navarro Ibáñez', 'adoptante11@gmail.com', '972000011', 'Ate'),
    (12, '45028284', N'María', 'Ramos Aguilar', 'adoptante12@gmail.com', '972000012', 'San Juan de Lurigancho'),
    (13, '45030641', 'Carlos', N'Medina Núñez', 'adoptante13@gmail.com', '972000013', 'Villa El Salvador'),
    (14, '45032998', 'Ana', 'Espinoza Lazo', 'adoptante14@gmail.com', '972000014', N'Breña'),
    (15, '45035355', 'Jorge', N'Huertas Vílchez', 'adoptante15@gmail.com', '972000015', N'Rímac'),
    (16, '45037712', N'Lucía', N'Quispe Huamán', 'adoptante16@gmail.com', '972000016', 'Callao'),
    (17, '45040069', 'Pedro', N'García Torres', 'adoptante17@gmail.com', '972000017', 'Miraflores'),
    (18, '45042426', 'Rosa', 'Rojas Flores', 'adoptante18@gmail.com', '972000018', 'San Isidro'),
    (19, '45044783', 'Miguel', 'Mendoza Castillo', 'adoptante19@gmail.com', '972000019', 'Surco'),
    (20, '45047140', 'Carmen', N'Vargas Ríos', 'adoptante20@gmail.com', '972000020', 'La Molina');
SET IDENTITY_INSERT adoptante OFF;
GO