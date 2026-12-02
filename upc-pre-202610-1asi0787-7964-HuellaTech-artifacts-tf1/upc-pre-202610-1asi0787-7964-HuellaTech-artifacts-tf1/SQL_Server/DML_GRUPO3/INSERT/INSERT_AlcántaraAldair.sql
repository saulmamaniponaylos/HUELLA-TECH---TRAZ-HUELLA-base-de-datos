 -- Tablas: clinica_veterinaria, veterinario, especialidad, clinica_albergue, veterinario_clinica, --veterinario_especialidad


/* ---------- clinica_veterinaria (20 registros) ---------- */
SET IDENTITY_INSERT clinica_veterinaria ON;
INSERT INTO clinica_veterinaria (id_clinica, nombre, direccion, distrito, telefono, correo) VALUES
    (1, N'Clínica Veterinaria San Francisco Miraflores', 'Jr. Las Mascotas 201', 'Miraflores', '015000001', 'clinica01@vetsf.pe'),
    (2, N'Clínica Veterinaria San Francisco San Isidro', 'Jr. Las Mascotas 202', 'San Isidro', '015000002', 'clinica02@vetsf.pe'),
    (3, N'Clínica Veterinaria San Francisco Surco', 'Jr. Las Mascotas 203', 'Surco', '015000003', 'clinica03@vetsf.pe'),
    (4, N'Clínica Veterinaria San Francisco La Molina', 'Jr. Las Mascotas 204', 'La Molina', '015000004', 'clinica04@vetsf.pe'),
    (5, N'Clínica Veterinaria San Francisco San Borja', 'Jr. Las Mascotas 205', 'San Borja', '015000005', 'clinica05@vetsf.pe'),
    (6, N'Clínica Veterinaria San Francisco Barranco', 'Jr. Las Mascotas 206', 'Barranco', '015000006', 'clinica06@vetsf.pe'),
    (7, N'Clínica Veterinaria San Francisco Lince', 'Jr. Las Mascotas 207', 'Lince', '015000007', 'clinica07@vetsf.pe'),
    (8, N'Clínica Veterinaria San Francisco Jesús María', 'Jr. Las Mascotas 208', N'Jesús María', '015000008', 'clinica08@vetsf.pe'),
    (9, N'Clínica Veterinaria San Francisco Pueblo Libre', 'Jr. Las Mascotas 209', 'Pueblo Libre', '015000009', 'clinica09@vetsf.pe'),
    (10, N'Clínica Veterinaria San Francisco Magdalena', 'Jr. Las Mascotas 210', 'Magdalena', '015000010', 'clinica10@vetsf.pe'),
    (11, N'Clínica Veterinaria San Francisco San Miguel', 'Jr. Las Mascotas 211', 'San Miguel', '015000011', 'clinica11@vetsf.pe'),
    (12, N'Clínica Veterinaria San Francisco Chorrillos', 'Jr. Las Mascotas 212', 'Chorrillos', '015000012', 'clinica12@vetsf.pe'),
    (13, N'Clínica Veterinaria San Francisco Los Olivos', 'Jr. Las Mascotas 213', 'Los Olivos', '015000013', 'clinica13@vetsf.pe'),
    (14, N'Clínica Veterinaria San Francisco Comas', 'Jr. Las Mascotas 214', 'Comas', '015000014', 'clinica14@vetsf.pe'),
    (15, N'Clínica Veterinaria San Francisco Ate', 'Jr. Las Mascotas 215', 'Ate', '015000015', 'clinica15@vetsf.pe'),
    (16, N'Clínica Veterinaria San Francisco San Juan de Lurigancho', 'Jr. Las Mascotas 216', 'San Juan de Lurigancho', '015000016', 'clinica16@vetsf.pe'),
    (17, N'Clínica Veterinaria San Francisco Villa El Salvador', 'Jr. Las Mascotas 217', 'Villa El Salvador', '015000017', 'clinica17@vetsf.pe'),
    (18, N'Clínica Veterinaria San Francisco Breña', 'Jr. Las Mascotas 218', N'Breña', '015000018', 'clinica18@vetsf.pe'),
    (19, N'Clínica Veterinaria San Francisco Rímac', 'Jr. Las Mascotas 219', N'Rímac', '015000019', 'clinica19@vetsf.pe'),
    (20, N'Clínica Veterinaria San Francisco Callao', 'Jr. Las Mascotas 220', 'Callao', '015000020', 'clinica20@vetsf.pe');
SET IDENTITY_INSERT clinica_veterinaria OFF;
GO

/* ---------- veterinario (20 registros) ---------- */
SET IDENTITY_INSERT veterinario ON;
INSERT INTO veterinario (id_veterinario, documento_identidad, nombres, apellidos, correo, telefono, numero_colegiatura) VALUES
    (1, '41003131', 'Ricardo', N'Morales Peña', 'vet01@vetsf.pe', '963000001', 'CMVP-10201'),
    (2, '41006262', 'Patricia', 'Herrera Salas', 'vet02@vetsf.pe', '963000002', 'CMVP-10202'),
    (3, '41009393', 'Alberto', N'Castro León', 'vet03@vetsf.pe', '963000003', 'CMVP-10203'),
    (4, '41012524', N'Mónica', 'Silva Ortiz', 'vet04@vetsf.pe', '963000004', 'CMVP-10204'),
    (5, '41015655', 'Hugo', 'Romero Cruz', 'vet05@vetsf.pe', '963000005', 'CMVP-10205'),
    (6, '41018786', 'Silvia', N'Navarro Ibáñez', 'vet06@vetsf.pe', '963000006', 'CMVP-10206'),
    (7, '41021917', N'Óscar', 'Ramos Aguilar', 'vet07@vetsf.pe', '963000007', 'CMVP-10207'),
    (8, '41025048', 'Liliana', N'Medina Núñez', 'vet08@vetsf.pe', '963000008', 'CMVP-10208'),
    (9, '41028179', N'Víctor', 'Espinoza Lazo', 'vet09@vetsf.pe', '963000009', 'CMVP-10209'),
    (10, '41031310', 'Teresa', N'Huertas Vílchez', 'vet10@vetsf.pe', '963000010', 'CMVP-10210'),
    (11, '41034441', 'Manuel', N'Quispe Huamán', 'vet11@vetsf.pe', '963000011', 'CMVP-10211'),
    (12, '41037572', 'Claudia', N'García Torres', 'vet12@vetsf.pe', '963000012', 'CMVP-10212'),
    (13, '41040703', 'Javier', 'Rojas Flores', 'vet13@vetsf.pe', '963000013', 'CMVP-10213'),
    (14, '41043834', 'Natalia', 'Mendoza Castillo', 'vet14@vetsf.pe', '963000014', 'CMVP-10214'),
    (15, '41046965', 'Eduardo', N'Vargas Ríos', 'vet15@vetsf.pe', '963000015', 'CMVP-10215'),
    (16, '41050096', N'Verónica', N'Chávez Paredes', 'vet16@vetsf.pe', '963000016', 'CMVP-10216'),
    (17, '41053227', 'Gustavo', N'Ramírez Soto', 'vet17@vetsf.pe', '963000017', 'CMVP-10217'),
    (18, '41056358', 'Mariela', N'Gutiérrez Vega', 'vet18@vetsf.pe', '963000018', 'CMVP-10218'),
    (19, '41059489', N'Iván', N'Sánchez Ruiz', 'vet19@vetsf.pe', '963000019', 'CMVP-10219'),
    (20, '41062620', 'Daniela', N'Díaz Cárdenas', 'vet20@vetsf.pe', '963000020', 'CMVP-10220');
SET IDENTITY_INSERT veterinario OFF;
GO

/* ---------- especialidad (20 registros) ---------- */
SET IDENTITY_INSERT especialidad ON;
INSERT INTO especialidad (id_especialidad, nombre_especialidad, descripcion) VALUES
    (1, 'Medicina interna', N'Diagnóstico y tratamiento de enfermedades internas'),
    (2, N'Cirugía general', N'Procedimientos quirúrgicos de tejidos blandos'),
    (3, N'Dermatología', 'Enfermedades de piel y pelaje'),
    (4, N'Cardiología', N'Enfermedades del corazón'),
    (5, N'Oftalmología', 'Enfermedades oculares'),
    (6, N'Odontología', 'Salud dental'),
    (7, N'Traumatología', N'Lesiones óseas y articulares'),
    (8, N'Neurología', 'Sistema nervioso'),
    (9, N'Oncología', N'Tratamiento del cáncer'),
    (10, N'Nutrición', N'Dietas y nutrición clínica'),
    (11, N'Etología', 'Comportamiento animal'),
    (12, N'Animales exóticos', 'Aves, reptiles y roedores'),
    (13, N'Anestesiología', N'Manejo anestésico y del dolor'),
    (14, N'Imagenología', N'Rayos X y ecografía'),
    (15, 'Medicina preventiva', N'Vacunación y desparasitación'),
    (16, N'Reproducción', N'Esterilización y reproducción'),
    (17, 'Urgencias', N'Atención de emergencias'),
    (18, 'Fisioterapia', N'Rehabilitación física'),
    (19, N'Endocrinología', 'Trastornos hormonales'),
    (20, N'Laboratorio clínico', N'Análisis de muestras');
SET IDENTITY_INSERT especialidad OFF;
GO

/* ---------- clinica_albergue (20 registros) ---------- */
INSERT INTO clinica_albergue (id_clinica, id_albergue, fecha_convenio) VALUES
    (1, 1, '2024-02-01'),
    (2, 2, '2024-02-02'),
    (3, 3, '2024-02-03'),
    (4, 4, '2024-02-04'),
    (5, 5, '2024-02-05'),
    (6, 6, '2024-02-06'),
    (7, 7, '2024-02-07'),
    (8, 8, '2024-02-08'),
    (9, 9, '2024-02-09'),
    (10, 10, '2024-02-10'),
    (11, 11, '2024-02-11'),
    (12, 12, '2024-02-12'),
    (13, 13, '2024-02-13'),
    (14, 14, '2024-02-14'),
    (15, 15, '2024-02-15'),
    (16, 16, '2024-02-16'),
    (17, 17, '2024-02-17'),
    (18, 18, '2024-02-18'),
    (19, 19, '2024-02-19'),
    (20, 20, '2024-02-20');
GO

/* ---------- veterinario_clinica (20 registros) ---------- */
INSERT INTO veterinario_clinica (id_clinica, id_veterinario, fecha_inicio, fecha_fin) VALUES
    (1, 1, '2023-02-01', NULL),
    (2, 2, '2023-03-01', NULL),
    (3, 3, '2023-04-01', NULL),
    (4, 4, '2023-05-01', NULL),
    (5, 5, '2023-06-01', NULL),
    (6, 6, '2023-07-01', NULL),
    (7, 7, '2023-08-01', NULL),
    (8, 8, '2023-09-01', NULL),
    (9, 9, '2023-10-01', NULL),
    (10, 10, '2023-11-01', NULL),
    (11, 11, '2023-12-01', NULL),
    (12, 12, '2023-01-01', NULL),
    (13, 13, '2023-02-01', NULL),
    (14, 14, '2023-03-01', NULL),
    (15, 15, '2023-04-01', NULL),
    (16, 16, '2023-05-01', NULL),
    (17, 17, '2023-06-01', NULL),
    (18, 18, '2023-07-01', NULL),
    (19, 19, '2023-08-01', NULL),
    (20, 20, '2023-09-01', NULL);
GO

/* ---------- veterinario_especialidad (20 registros) ---------- */
INSERT INTO veterinario_especialidad (id_veterinario, id_especialidad, fecha_acreditacion) VALUES
    (1, 1, '2022-02-10'),
    (2, 2, '2022-03-10'),
    (3, 3, '2022-04-10'),
    (4, 4, '2022-05-10'),
    (5, 5, '2022-06-10'),
    (6, 6, '2022-07-10'),
    (7, 7, '2022-08-10'),
    (8, 8, '2022-09-10'),
    (9, 9, '2022-10-10'),
    (10, 10, '2022-11-10'),
    (11, 11, '2022-12-10'),
    (12, 12, '2022-01-10'),
    (13, 13, '2022-02-10'),
    (14, 14, '2022-03-10'),
    (15, 15, '2022-04-10'),
    (16, 16, '2022-05-10'),
    (17, 17, '2022-06-10'),
    (18, 18, '2022-07-10'),
    (19, 19, '2022-08-10'),
    (20, 20, '2022-09-10');
GO