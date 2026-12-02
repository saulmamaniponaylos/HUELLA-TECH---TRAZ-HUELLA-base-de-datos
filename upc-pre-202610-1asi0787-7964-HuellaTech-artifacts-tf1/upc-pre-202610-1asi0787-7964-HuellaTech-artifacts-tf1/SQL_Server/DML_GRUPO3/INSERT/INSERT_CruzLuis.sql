/* ==================================================================
   05. INTEGRANTE: CRUZ LOZANO, LUIS ANGEL
   Tablas: donante, comprobante, donacion, detalle_donacion
   ================================================================== */

/* ---------- donante (20 registros) ---------- */
SET IDENTITY_INSERT donante ON;
INSERT INTO donante (id_donante, tipo_donante, documento_identidad, nombre, correo, telefono) VALUES
    (1, 'PERSONA', '48004321', N'Óscar Mendoza Castillo', 'donante01@hotmail.com', '954000001'),
    (2, 'PERSONA', '48008642', N'Liliana Vargas Ríos', 'donante02@hotmail.com', '954000002'),
    (3, 'PERSONA', '48012963', N'Víctor Chávez Paredes', 'donante03@hotmail.com', '954000003'),
    (4, 'EMPRESA', '20500004936', 'Empresa Solidaria 4 S.A.C.', 'rse04@empresa4.com.pe', '016000004'),
    (5, 'PERSONA', '48021605', N'Manuel Gutiérrez Vega', 'donante05@hotmail.com', '954000005'),
    (6, 'PERSONA', '48025926', N'Claudia Sánchez Ruiz', 'donante06@hotmail.com', '954000006'),
    (7, 'PERSONA', '48030247', N'Javier Díaz Cárdenas', 'donante07@hotmail.com', '954000007'),
    (8, 'EMPRESA', '20500009872', 'Empresa Solidaria 8 S.A.C.', 'rse08@empresa8.com.pe', '016000008'),
    (9, 'PERSONA', '48038889', 'Eduardo Herrera Salas', 'donante09@hotmail.com', '954000009'),
    (10, 'PERSONA', '48043210', N'Verónica Castro León', 'donante10@hotmail.com', '954000010'),
    (11, 'PERSONA', '48047531', 'Gustavo Silva Ortiz', 'donante11@hotmail.com', '954000011'),
    (12, 'EMPRESA', '20500014808', 'Empresa Solidaria 12 S.A.C.', 'rse12@empresa12.com.pe', '016000012'),
    (13, 'PERSONA', '48056173', N'Iván Navarro Ibáñez', 'donante13@hotmail.com', '954000013'),
    (14, 'PERSONA', '48060494', 'Daniela Ramos Aguilar', 'donante14@hotmail.com', '954000014'),
    (15, 'PERSONA', '48064815', N'Ricardo Medina Núñez', 'donante15@hotmail.com', '954000015'),
    (16, 'EMPRESA', '20500019744', 'Empresa Solidaria 16 S.A.C.', 'rse16@empresa16.com.pe', '016000016'),
    (17, 'PERSONA', '48073457', N'Alberto Huertas Vílchez', 'donante17@hotmail.com', '954000017'),
    (18, 'PERSONA', '48077778', N'Mónica Quispe Huamán', 'donante18@hotmail.com', '954000018'),
    (19, 'PERSONA', '48082099', N'Hugo García Torres', 'donante19@hotmail.com', '954000019'),
    (20, 'EMPRESA', '20500024680', 'Empresa Solidaria 20 S.A.C.', 'rse20@empresa20.com.pe', '016000020');
SET IDENTITY_INSERT donante OFF;
GO

/* ---------- comprobante (30 registros) ---------- */
SET IDENTITY_INSERT comprobante ON;
INSERT INTO comprobante (id_comprobante, tipo_comprobante, numero_comprobante, fecha_emision, monto, archivo_url) VALUES
    (1, 'RECIBO', 'R001-000001', '2025-02-10', 75.0, 'https://storage.huellitas.pe/recibos/R001-000001.pdf'),
    (2, 'RECIBO', 'R001-000002', '2025-03-10', 100.0, 'https://storage.huellitas.pe/recibos/R001-000002.pdf'),
    (3, 'RECIBO', 'R001-000003', '2025-04-10', 125.0, 'https://storage.huellitas.pe/recibos/R001-000003.pdf'),
    (4, 'RECIBO', 'R001-000004', '2025-05-10', 150.0, 'https://storage.huellitas.pe/recibos/R001-000004.pdf'),
    (5, 'RECIBO', 'R001-000005', '2025-06-10', 175.0, 'https://storage.huellitas.pe/recibos/R001-000005.pdf'),
    (6, 'RECIBO', 'R001-000006', '2025-07-10', 200.0, 'https://storage.huellitas.pe/recibos/R001-000006.pdf'),
    (7, 'RECIBO', 'R001-000007', '2025-08-10', 225.0, 'https://storage.huellitas.pe/recibos/R001-000007.pdf'),
    (8, 'RECIBO', 'R001-000008', '2025-09-10', 250.0, 'https://storage.huellitas.pe/recibos/R001-000008.pdf'),
    (9, 'RECIBO', 'R001-000009', '2025-10-10', 275.0, 'https://storage.huellitas.pe/recibos/R001-000009.pdf'),
    (10, 'RECIBO', 'R001-000010', '2025-11-10', 300.0, 'https://storage.huellitas.pe/recibos/R001-000010.pdf'),
    (11, 'RECIBO', 'R001-000011', '2025-12-10', 325.0, 'https://storage.huellitas.pe/recibos/R001-000011.pdf'),
    (12, 'RECIBO', 'R001-000012', '2025-01-10', 350.0, 'https://storage.huellitas.pe/recibos/R001-000012.pdf'),
    (13, 'RECIBO', 'R001-000013', '2025-02-10', 375.0, 'https://storage.huellitas.pe/recibos/R001-000013.pdf'),
    (14, 'RECIBO', 'R001-000014', '2025-03-10', 400.0, 'https://storage.huellitas.pe/recibos/R001-000014.pdf'),
    (15, 'RECIBO', 'R001-000015', '2025-04-10', 425.0, 'https://storage.huellitas.pe/recibos/R001-000015.pdf'),
    (16, 'FACTURA', 'F001-000001', '2025-02-15', 230.5, NULL),
    (17, 'BOLETA', 'B001-000002', '2025-03-15', 324.5, NULL),
    (18, 'FACTURA', 'F001-000003', '2025-04-15', 418.5, NULL),
    (19, 'BOLETA', 'B001-000004', '2025-05-15', 512.5, NULL),
    (20, 'FACTURA', 'F001-000005', '2025-06-15', 606.5, NULL),
    (21, 'BOLETA', 'B001-000006', '2025-07-15', 700.5, NULL),
    (22, 'FACTURA', 'F001-000007', '2025-08-15', 794.5, NULL),
    (23, 'BOLETA', 'B001-000008', '2025-09-15', 888.5, NULL),
    (24, 'FACTURA', 'F001-000009', '2025-10-15', 982.5, NULL),
    (25, 'BOLETA', 'B001-000010', '2025-11-15', 1076.5, NULL),
    (26, 'FACTURA', 'F001-000011', '2025-12-15', 1170.5, NULL),
    (27, 'BOLETA', 'B001-000012', '2025-01-15', 1264.5, NULL),
    (28, 'FACTURA', 'F001-000013', '2025-02-15', 1358.5, NULL),
    (29, 'BOLETA', 'B001-000014', '2025-03-15', 1452.5, NULL),
    (30, 'FACTURA', 'F001-000015', '2025-04-15', 1546.5, NULL);
SET IDENTITY_INSERT comprobante OFF;
GO

/* ---------- donacion (30 registros) ---------- */
SET IDENTITY_INSERT donacion ON;
INSERT INTO donacion (id_donacion, id_albergue, id_donante, id_comprobante, fecha_donacion, tipo_donacion, medio_pago, monto) VALUES
    (1, 1, 1, 1, '2025-02-10T11:00:00', 'MONETARIA', 'BILLETERA_DIGITAL', 75.0),
    (2, 2, 2, 2, '2025-03-10T12:00:00', 'MONETARIA', 'EFECTIVO', 100.0),
    (3, 3, 3, 3, '2025-04-10T13:00:00', 'MONETARIA', 'DEPOSITO', 125.0),
    (4, 4, 4, 4, '2025-05-10T14:00:00', 'MONETARIA', 'BANCARIO_DIGITAL', 150.0),
    (5, 5, 5, 5, '2025-06-10T15:00:00', 'MONETARIA', 'BILLETERA_DIGITAL', 175.0),
    (6, 6, 6, 6, '2025-07-10T16:00:00', 'MONETARIA', 'EFECTIVO', 200.0),
    (7, 7, 7, 7, '2025-08-10T17:00:00', 'MONETARIA', 'DEPOSITO', 225.0),
    (8, 8, 8, 8, '2025-09-10T10:00:00', 'MONETARIA', 'BANCARIO_DIGITAL', 250.0),
    (9, 9, 9, 9, '2025-10-10T11:00:00', 'MONETARIA', 'BILLETERA_DIGITAL', 275.0),
    (10, 10, 10, 10, '2025-11-10T12:00:00', 'MONETARIA', 'EFECTIVO', 300.0),
    (11, 11, 11, 11, '2025-12-10T13:00:00', 'MONETARIA', 'DEPOSITO', 325.0),
    (12, 12, 12, 12, '2025-01-10T14:00:00', 'MONETARIA', 'BANCARIO_DIGITAL', 350.0),
    (13, 13, 13, 13, '2025-02-10T15:00:00', 'MONETARIA', 'BILLETERA_DIGITAL', 375.0),
    (14, 14, 14, 14, '2025-03-10T16:00:00', 'MONETARIA', 'EFECTIVO', 400.0),
    (15, 15, 15, 15, '2025-04-10T17:00:00', 'MONETARIA', 'DEPOSITO', 425.0),
    (16, 16, 16, NULL, '2025-05-10T10:00:00', 'ESPECIE', NULL, NULL),
    (17, 17, 17, NULL, '2025-06-10T11:00:00', 'ESPECIE', NULL, NULL),
    (18, 18, 18, NULL, '2025-07-10T12:00:00', 'ESPECIE', NULL, NULL),
    (19, 19, 19, NULL, '2025-08-10T13:00:00', 'ESPECIE', NULL, NULL),
    (20, 20, 20, NULL, '2025-09-10T14:00:00', 'ESPECIE', NULL, NULL),
    (21, 1, 1, NULL, '2025-10-10T15:00:00', 'ESPECIE', NULL, NULL),
    (22, 2, 2, NULL, '2025-11-10T16:00:00', 'ESPECIE', NULL, NULL),
    (23, 3, 3, NULL, '2025-12-10T17:00:00', 'ESPECIE', NULL, NULL),
    (24, 4, 4, NULL, '2025-01-10T10:00:00', 'ESPECIE', NULL, NULL),
    (25, 5, 5, NULL, '2025-02-10T11:00:00', 'ESPECIE', NULL, NULL),
    (26, 6, 6, NULL, '2025-03-10T12:00:00', 'ESPECIE', NULL, NULL),
    (27, 7, 7, NULL, '2025-04-10T13:00:00', 'ESPECIE', NULL, NULL),
    (28, 8, 8, NULL, '2025-05-10T14:00:00', 'ESPECIE', NULL, NULL),
    (29, 9, 9, NULL, '2025-06-10T15:00:00', 'ESPECIE', NULL, NULL),
    (30, 10, 10, NULL, '2025-07-10T16:00:00', 'ESPECIE', NULL, NULL);
SET IDENTITY_INSERT donacion OFF;
GO

/* ---------- detalle_donacion (30 registros) ---------- */
SET IDENTITY_INSERT detalle_donacion ON;
INSERT INTO detalle_donacion (id_detalle, id_donacion, descripcion_bien, cantidad, unidad) VALUES
    (1, 16, 'Alimento para gato', 6.0, 'KG'),
    (2, 16, 'Mantas', 7.0, 'UNIDAD'),
    (3, 17, 'Collares', 8.0, 'UNIDAD'),
    (4, 17, 'Arena sanitaria', 9.0, 'KG'),
    (5, 18, 'Desinfectante', 10.0, 'LITRO'),
    (6, 18, 'Platos de acero', 11.0, 'UNIDAD'),
    (7, 19, 'Medicamentos antiparasitarios', 12.0, 'CAJA'),
    (8, 19, 'Alimento balanceado para perro', 13.0, 'KG'),
    (9, 20, 'Alimento para gato', 14.0, 'KG'),
    (10, 20, 'Mantas', 5.0, 'UNIDAD'),
    (11, 21, 'Collares', 6.0, 'UNIDAD'),
    (12, 21, 'Arena sanitaria', 7.0, 'KG'),
    (13, 22, 'Desinfectante', 8.0, 'LITRO'),
    (14, 22, 'Platos de acero', 9.0, 'UNIDAD'),
    (15, 23, 'Medicamentos antiparasitarios', 10.0, 'CAJA'),
    (16, 23, 'Alimento balanceado para perro', 11.0, 'KG'),
    (17, 24, 'Alimento para gato', 12.0, 'KG'),
    (18, 24, 'Mantas', 13.0, 'UNIDAD'),
    (19, 25, 'Collares', 14.0, 'UNIDAD'),
    (20, 25, 'Arena sanitaria', 5.0, 'KG'),
    (21, 26, 'Desinfectante', 6.0, 'LITRO'),
    (22, 26, 'Platos de acero', 7.0, 'UNIDAD'),
    (23, 27, 'Medicamentos antiparasitarios', 8.0, 'CAJA'),
    (24, 27, 'Alimento balanceado para perro', 9.0, 'KG'),
    (25, 28, 'Alimento para gato', 10.0, 'KG'),
    (26, 28, 'Mantas', 11.0, 'UNIDAD'),
    (27, 29, 'Collares', 12.0, 'UNIDAD'),
    (28, 29, 'Arena sanitaria', 13.0, 'KG'),
    (29, 30, 'Desinfectante', 14.0, 'LITRO'),
    (30, 30, 'Platos de acero', 5.0, 'UNIDAD');
SET IDENTITY_INSERT detalle_donacion OFF;
GO