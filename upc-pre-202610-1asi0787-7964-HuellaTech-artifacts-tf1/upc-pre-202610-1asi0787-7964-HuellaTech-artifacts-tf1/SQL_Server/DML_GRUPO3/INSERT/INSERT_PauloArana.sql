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

/* ---------- solicitud_adopcion (30 registros) ---------- */
SET IDENTITY_INSERT solicitud_adopcion ON;
INSERT INTO solicitud_adopcion (id_solicitud, id_animal, id_adoptante, id_administrador_evaluador, fecha_solicitud, estado_solicitud, motivo_solicitud, fecha_resolucion) VALUES
    (1, 1, 1, 1, '2025-01-08', 'APROBADA', 'Deseo darle un hogar responsable', '2025-01-15'),
    (2, 2, 2, 2, '2025-01-11', 'APROBADA', 'Deseo darle un hogar responsable', '2025-01-18'),
    (3, 3, 3, 3, '2025-01-14', 'APROBADA', 'Deseo darle un hogar responsable', '2025-01-21'),
    (4, 4, 4, 4, '2025-01-17', 'APROBADA', 'Deseo darle un hogar responsable', '2025-01-24'),
    (5, 5, 5, 5, '2025-01-20', 'APROBADA', 'Deseo darle un hogar responsable', '2025-01-27'),
    (6, 6, 6, 6, '2025-01-23', 'APROBADA', 'Deseo darle un hogar responsable', '2025-01-30'),
    (7, 7, 7, 7, '2025-01-26', 'APROBADA', 'Deseo darle un hogar responsable', '2025-02-02'),
    (8, 8, 8, 8, '2025-01-29', 'APROBADA', 'Deseo darle un hogar responsable', '2025-02-05'),
    (9, 9, 9, 9, '2025-02-01', 'APROBADA', 'Deseo darle un hogar responsable', '2025-02-08'),
    (10, 10, 10, 10, '2025-02-04', 'APROBADA', 'Deseo darle un hogar responsable', '2025-02-11'),
    (11, 11, 11, 11, '2025-02-07', 'APROBADA', 'Deseo darle un hogar responsable', '2025-02-14'),
    (12, 12, 12, 12, '2025-02-10', 'APROBADA', 'Deseo darle un hogar responsable', '2025-02-17'),
    (13, 13, 13, 13, '2025-02-13', 'APROBADA', 'Deseo darle un hogar responsable', '2025-02-20'),
    (14, 14, 14, 14, '2025-02-16', 'APROBADA', 'Deseo darle un hogar responsable', '2025-02-23'),
    (15, 15, 15, 15, '2025-02-19', 'APROBADA', 'Deseo darle un hogar responsable', '2025-02-26'),
    (16, 16, 16, 16, '2025-02-22', 'APROBADA', 'Deseo darle un hogar responsable', '2025-03-01'),
    (17, 17, 17, 17, '2025-02-25', 'APROBADA', 'Deseo darle un hogar responsable', '2025-03-04'),
    (18, 18, 18, 18, '2025-02-28', 'APROBADA', 'Deseo darle un hogar responsable', '2025-03-07'),
    (19, 19, 19, 19, '2025-03-03', 'APROBADA', 'Deseo darle un hogar responsable', '2025-03-10'),
    (20, 20, 20, 20, '2025-03-06', 'APROBADA', 'Deseo darle un hogar responsable', '2025-03-13'),
    (21, 1, 8, 1, '2025-09-22', 'APROBADA', 'Deseo darle un hogar responsable', '2025-09-29'),
    (22, 2, 9, 2, '2025-09-23', 'APROBADA', 'Deseo darle un hogar responsable', '2025-09-30'),
    (23, 3, 10, 3, '2025-09-24', 'APROBADA', 'Deseo darle un hogar responsable', '2025-10-01'),
    (24, 4, 11, 4, '2025-09-25', 'APROBADA', 'Deseo darle un hogar responsable', '2025-10-02'),
    (25, 5, 12, 5, '2025-09-26', 'APROBADA', 'Deseo darle un hogar responsable', '2025-10-03'),
    (26, 6, 13, 6, '2025-09-27', 'APROBADA', 'Deseo darle un hogar responsable', '2025-10-04'),
    (27, 7, 14, 7, '2025-09-28', 'APROBADA', 'Deseo darle un hogar responsable', '2025-10-05'),
    (28, 8, 15, 8, '2025-09-29', 'APROBADA', 'Deseo darle un hogar responsable', '2025-10-06'),
    (29, 9, 16, 9, '2025-09-30', 'APROBADA', 'Deseo darle un hogar responsable', '2025-10-07'),
    (30, 10, 17, 10, '2025-10-01', 'APROBADA', 'Deseo darle un hogar responsable', '2025-10-08');
SET IDENTITY_INSERT solicitud_adopcion OFF;
GO

/* ---------- adopcion (30 registros) ---------- */
SET IDENTITY_INSERT adopcion ON;
INSERT INTO adopcion (id_adopcion, id_solicitud, id_animal, fecha_adopcion, fecha_entrega, numero_contrato, estado_adopcion) VALUES
    (1, 1, 1, '2025-01-15', '2025-01-18', 'CT-2025-0001', 'DEVUELTA'),
    (2, 2, 2, '2025-01-18', '2025-01-21', 'CT-2025-0002', 'REVOCADA'),
    (3, 3, 3, '2025-01-21', '2025-01-24', 'CT-2025-0003', 'DEVUELTA'),
    (4, 4, 4, '2025-01-24', '2025-01-27', 'CT-2025-0004', 'REVOCADA'),
    (5, 5, 5, '2025-01-27', '2025-01-30', 'CT-2025-0005', 'DEVUELTA'),
    (6, 6, 6, '2025-01-30', '2025-02-02', 'CT-2025-0006', 'REVOCADA'),
    (7, 7, 7, '2025-02-02', '2025-02-05', 'CT-2025-0007', 'DEVUELTA'),
    (8, 8, 8, '2025-02-05', '2025-02-08', 'CT-2025-0008', 'REVOCADA'),
    (9, 9, 9, '2025-02-08', '2025-02-11', 'CT-2025-0009', 'DEVUELTA'),
    (10, 10, 10, '2025-02-11', '2025-02-14', 'CT-2025-0010', 'REVOCADA'),
    (11, 11, 11, '2025-02-14', '2025-02-17', 'CT-2025-0011', 'DEVUELTA'),
    (12, 12, 12, '2025-02-17', '2025-02-20', 'CT-2025-0012', 'REVOCADA'),
    (13, 13, 13, '2025-02-20', '2025-02-23', 'CT-2025-0013', 'DEVUELTA'),
    (14, 14, 14, '2025-02-23', '2025-02-26', 'CT-2025-0014', 'REVOCADA'),
    (15, 15, 15, '2025-02-26', '2025-03-01', 'CT-2025-0015', 'DEVUELTA'),
    (16, 16, 16, '2025-03-01', '2025-03-04', 'CT-2025-0016', 'REVOCADA'),
    (17, 17, 17, '2025-03-04', '2025-03-07', 'CT-2025-0017', 'DEVUELTA'),
    (18, 18, 18, '2025-03-07', '2025-03-10', 'CT-2025-0018', 'REVOCADA'),
    (19, 19, 19, '2025-03-10', '2025-03-13', 'CT-2025-0019', 'VIGENTE'),
    (20, 20, 20, '2025-03-13', '2025-03-16', 'CT-2025-0020', 'VIGENTE'),
    (21, 21, 1, '2025-09-29', '2025-10-02', 'CT-2025-0021', 'VIGENTE'),
    (22, 22, 2, '2025-09-30', '2025-10-03', 'CT-2025-0022', 'VIGENTE'),
    (23, 23, 3, '2025-10-01', '2025-10-04', 'CT-2025-0023', 'VIGENTE'),
    (24, 24, 4, '2025-10-02', '2025-10-05', 'CT-2025-0024', 'VIGENTE'),
    (25, 25, 5, '2025-10-03', '2025-10-06', 'CT-2025-0025', 'VIGENTE'),
    (26, 26, 6, '2025-10-04', '2025-10-07', 'CT-2025-0026', 'VIGENTE'),
    (27, 27, 7, '2025-10-05', '2025-10-08', 'CT-2025-0027', 'VIGENTE'),
    (28, 28, 8, '2025-10-06', '2025-10-09', 'CT-2025-0028', 'VIGENTE'),
    (29, 29, 9, '2025-10-07', '2025-10-10', 'CT-2025-0029', 'VIGENTE'),
    (30, 30, 10, '2025-10-08', '2025-10-11', 'CT-2025-0030', 'VIGENTE');
SET IDENTITY_INSERT adopcion OFF;
GO

/* ---------- seguimiento_post_adopcion (30 registros) ---------- */
SET IDENTITY_INSERT seguimiento_post_adopcion ON;
INSERT INTO seguimiento_post_adopcion (id_seguimiento, id_adopcion, fecha_programada, fecha_reporte, estado_seguimiento, estado_salud, puntaje_bienestar, observaciones, id_documento_mongo) VALUES
    (1, 1, '2025-02-17', '2025-02-19', 'COMPLETADO', 'BUENO', 4, 'Mascota adaptada al nuevo hogar', '66a000000000000000000001'),
    (2, 2, '2025-02-20', '2025-02-22', 'COMPLETADO', 'REGULAR', 5, 'Mascota adaptada al nuevo hogar', '66a000000000000000000002'),
    (3, 3, '2025-02-23', '2025-02-25', 'COMPLETADO', 'BUENO', 3, 'Mascota adaptada al nuevo hogar', '66a000000000000000000003'),
    (4, 4, '2025-02-26', '2025-02-28', 'COMPLETADO', 'EXCELENTE', 4, 'Mascota adaptada al nuevo hogar', '66a000000000000000000004'),
    (5, 5, '2025-03-01', '2025-03-03', 'COMPLETADO', 'EXCELENTE', 5, 'Mascota adaptada al nuevo hogar', '66a000000000000000000005'),
    (6, 6, '2025-03-04', '2025-03-06', 'COMPLETADO', 'BUENO', 3, 'Mascota adaptada al nuevo hogar', '66a000000000000000000006'),
    (7, 7, '2025-03-07', '2025-03-09', 'COMPLETADO', 'REGULAR', 4, 'Mascota adaptada al nuevo hogar', '66a000000000000000000007'),
    (8, 8, '2025-03-10', '2025-03-12', 'COMPLETADO', 'BUENO', 5, 'Mascota adaptada al nuevo hogar', '66a000000000000000000008'),
    (9, 9, '2025-03-13', '2025-03-15', 'COMPLETADO', 'EXCELENTE', 3, 'Mascota adaptada al nuevo hogar', '66a000000000000000000009'),
    (10, 10, '2025-03-16', '2025-03-18', 'COMPLETADO', 'EXCELENTE', 4, 'Mascota adaptada al nuevo hogar', '66a000000000000000000010'),
    (11, 11, '2025-03-19', '2025-03-21', 'COMPLETADO', 'BUENO', 5, 'Mascota adaptada al nuevo hogar', '66a000000000000000000011'),
    (12, 12, '2025-03-22', '2025-03-24', 'COMPLETADO', 'REGULAR', 3, 'Mascota adaptada al nuevo hogar', '66a000000000000000000012'),
    (13, 13, '2025-03-25', '2025-03-27', 'COMPLETADO', 'BUENO', 4, 'Mascota adaptada al nuevo hogar', '66a000000000000000000013'),
    (14, 14, '2025-03-28', '2025-03-30', 'COMPLETADO', 'EXCELENTE', 5, 'Mascota adaptada al nuevo hogar', '66a000000000000000000014'),
    (15, 15, '2025-03-31', '2025-04-02', 'COMPLETADO', 'EXCELENTE', 3, 'Mascota adaptada al nuevo hogar', '66a000000000000000000015'),
    (16, 16, '2025-04-03', '2025-04-05', 'COMPLETADO', 'BUENO', 4, 'Mascota adaptada al nuevo hogar', '66a000000000000000000016'),
    (17, 17, '2025-04-06', '2025-04-08', 'COMPLETADO', 'REGULAR', 5, 'Mascota adaptada al nuevo hogar', '66a000000000000000000017'),
    (18, 18, '2025-04-09', '2025-04-11', 'COMPLETADO', 'BUENO', 3, 'Mascota adaptada al nuevo hogar', '66a000000000000000000018'),
    (19, 19, '2025-04-12', '2025-04-14', 'COMPLETADO', 'EXCELENTE', 4, 'Mascota adaptada al nuevo hogar', '66a000000000000000000019'),
    (20, 20, '2025-04-15', '2025-04-17', 'COMPLETADO', 'EXCELENTE', 5, 'Mascota adaptada al nuevo hogar', '66a000000000000000000020'),
    (21, 21, '2025-11-01', '2025-11-03', 'COMPLETADO', 'BUENO', 3, 'Mascota adaptada al nuevo hogar', '66a000000000000000000021'),
    (22, 22, '2025-11-02', '2025-11-04', 'COMPLETADO', 'REGULAR', 4, 'Mascota adaptada al nuevo hogar', '66a000000000000000000022'),
    (23, 23, '2025-11-03', '2025-11-05', 'COMPLETADO', 'BUENO', 5, 'Mascota adaptada al nuevo hogar', '66a000000000000000000023'),
    (24, 24, '2025-11-04', '2025-11-06', 'COMPLETADO', 'EXCELENTE', 3, 'Mascota adaptada al nuevo hogar', '66a000000000000000000024'),
    (25, 25, '2025-11-05', NULL, 'VENCIDO', NULL, NULL, N'Adoptante no respondió', NULL),
    (26, 26, '2025-11-06', NULL, 'VENCIDO', NULL, NULL, N'Adoptante no respondió', NULL),
    (27, 27, '2025-11-07', NULL, 'VENCIDO', NULL, NULL, N'Adoptante no respondió', NULL),
    (28, 28, '2025-11-08', NULL, 'PENDIENTE', NULL, NULL, NULL, NULL),
    (29, 29, '2025-11-09', NULL, 'PENDIENTE', NULL, NULL, NULL, NULL),
    (30, 30, '2025-11-10', NULL, 'PENDIENTE', NULL, NULL, NULL, NULL);
SET IDENTITY_INSERT seguimiento_post_adopcion OFF;
GO