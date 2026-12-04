DROP DATABASE IF EXISTS ecobarrio;
DROP USER IF EXISTS 'admin_eco'@'localhost';
DROP USER IF EXISTS 'monitor_pudahuel'@'localhost';
DROP ROLE IF EXISTS 'administrador_cooperativa', 'monitor_terreno';

CREATE DATABASE ecobarrio
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_spanish_ci;
USE ecobarrio;

CREATE TABLE sexo (
  id      INT AUTO_INCREMENT PRIMARY KEY,
  nombre  VARCHAR(50) NOT NULL,
  activo  NUMERIC(1) NOT NULL DEFAULT 1 COMMENT 'Campo obligatorio: debe iniciarse en 1 (1 = activo, 0 = inactivo)',
  CONSTRAINT sexo_nombre_un UNIQUE (nombre),
  CONSTRAINT chk_sexo_activo CHECK (activo IN (0,1))
) ENGINE = InnoDB;

CREATE TABLE nacionalidad (
  id                   INT AUTO_INCREMENT PRIMARY KEY,
  gentilicio_femenino  VARCHAR(50) NOT NULL,
  gentilicio_masculino VARCHAR(50) NOT NULL,
  plural_masculino     VARCHAR(50) NOT NULL,
  plural_femenino      VARCHAR(50) NOT NULL,
  activo               NUMERIC(1) NOT NULL DEFAULT 1 COMMENT 'Campo obligatorio: debe iniciarse en 1 (1 = activo, 0 = inactivo)',
  CONSTRAINT nacionalidad_masc_un UNIQUE (gentilicio_masculino),
  CONSTRAINT chk_nacionalidad_activo CHECK (activo IN (0,1))
) ENGINE = InnoDB;

CREATE TABLE visa_tipo (
  id      INT AUTO_INCREMENT PRIMARY KEY,
  nombre  VARCHAR(50) NOT NULL,
  activo  NUMERIC(1) NOT NULL DEFAULT 1 COMMENT 'Campo obligatorio: debe iniciarse en 1 (1 = activo, 0 = inactivo)',
  CONSTRAINT visa_tipo_nombre_un UNIQUE (nombre),
  CONSTRAINT chk_visa_activo CHECK (activo IN (0,1))
) ENGINE = InnoDB;

CREATE TABLE documento_identidad (
  id                INT AUTO_INCREMENT PRIMARY KEY,
  sexo_id           INT NOT NULL,
  nacionalidad_id   INT NOT NULL,
  visa_tipo_id      INT NULL,
  nombre            VARCHAR(50) NOT NULL,
  apellido_paterno  VARCHAR(50) NOT NULL,
  apellido_materno  VARCHAR(50) NULL,
  rut               VARCHAR(12) NULL,
  numero_pasaporte  VARCHAR(20) NULL,
  fecha_nacimiento  DATE NOT NULL,
  activo            NUMERIC(1) NOT NULL DEFAULT 1 COMMENT 'Campo obligatorio: debe iniciarse en 1 (1 = activo, 0 = inactivo)',
  CONSTRAINT docid_rut_un        UNIQUE (rut),
  CONSTRAINT docid_pasaporte_un  UNIQUE (numero_pasaporte),
  CONSTRAINT docid_sexo_fk         FOREIGN KEY (sexo_id)         REFERENCES sexo(id),
  CONSTRAINT docid_nacionalidad_fk FOREIGN KEY (nacionalidad_id) REFERENCES nacionalidad(id),
  CONSTRAINT docid_visa_tipo_fk    FOREIGN KEY (visa_tipo_id)    REFERENCES visa_tipo(id),

  CONSTRAINT chk_docid_documento CHECK (rut IS NOT NULL OR numero_pasaporte IS NOT NULL),
  CONSTRAINT chk_docid_activo    CHECK (activo IN (0,1))
) ENGINE = InnoDB;

CREATE TABLE comuna (
  id_comuna   INT AUTO_INCREMENT PRIMARY KEY,
  nombre      VARCHAR(60) NOT NULL UNIQUE,
  region      VARCHAR(60) NOT NULL DEFAULT 'Metropolitana',
  activo      NUMERIC(1) NOT NULL DEFAULT 1 COMMENT 'Campo obligatorio: debe iniciarse en 1 (1 = activo, 0 = inactivo)',
  CONSTRAINT chk_comuna_activo CHECK (activo IN (0,1))
) ENGINE = InnoDB;

CREATE TABLE punto_acopio (
  id_punto    INT AUTO_INCREMENT PRIMARY KEY,
  nombre      VARCHAR(100) NOT NULL,
  tipo        ENUM('SEDE','ZONAL','BARRIAL') NOT NULL,
  direccion   VARCHAR(150) NOT NULL,
  id_comuna   INT NOT NULL,
  id_padre    INT NULL,
  capacidad_kg DECIMAL(10,2) NULL,
  activo      NUMERIC(1) NOT NULL DEFAULT 1 COMMENT 'Campo obligatorio: debe iniciarse en 1 (1 = activo, 0 = inactivo)',
  CONSTRAINT fk_punto_comuna FOREIGN KEY (id_comuna) REFERENCES comuna(id_comuna),
  CONSTRAINT fk_punto_padre  FOREIGN KEY (id_padre)  REFERENCES punto_acopio(id_punto),

  CONSTRAINT chk_jerarquia CHECK (
    (tipo = 'SEDE' AND id_padre IS NULL) OR
    (tipo <> 'SEDE' AND id_padre IS NOT NULL)
  ),
  CONSTRAINT chk_punto_activo CHECK (activo IN (0,1))
) ENGINE = InnoDB;

CREATE TABLE socio (
  id_socio         INT AUTO_INCREMENT PRIMARY KEY,
  id_persona       INT NOT NULL,
  tipo_socio       ENUM('VECINO','COMERCIO','JUNTA_VECINOS') NOT NULL,
  razon_social     VARCHAR(120) NULL,
  rut_organizacion VARCHAR(12) NULL UNIQUE,
  email            VARCHAR(100) NULL,
  telefono         VARCHAR(20) NULL,
  direccion        VARCHAR(150) NOT NULL,
  id_comuna        INT NOT NULL,
  fecha_registro   DATE NOT NULL DEFAULT (CURRENT_DATE),
  saldo_puntos     DECIMAL(12,2) NOT NULL DEFAULT 0,
  activo           NUMERIC(1) NOT NULL DEFAULT 1 COMMENT 'Campo obligatorio: debe iniciarse en 1 (1 = activo, 0 = inactivo)',
  CONSTRAINT fk_socio_persona FOREIGN KEY (id_persona) REFERENCES documento_identidad(id),
  CONSTRAINT fk_socio_comuna  FOREIGN KEY (id_comuna)  REFERENCES comuna(id_comuna),

  CONSTRAINT chk_socio_tipo CHECK (
    (tipo_socio = 'VECINO'  AND razon_social IS NULL     AND rut_organizacion IS NULL) OR
    (tipo_socio <> 'VECINO' AND razon_social IS NOT NULL AND rut_organizacion IS NOT NULL)
  ),
  CONSTRAINT chk_saldo CHECK (saldo_puntos >= 0),
  CONSTRAINT chk_socio_activo CHECK (activo IN (0,1))
) ENGINE = InnoDB;

CREATE TABLE monitor (
  id_monitor  INT AUTO_INCREMENT PRIMARY KEY,
  id_persona  INT NOT NULL UNIQUE,
  telefono    VARCHAR(20) NULL,
  id_punto    INT NOT NULL,
  activo      NUMERIC(1) NOT NULL DEFAULT 1 COMMENT 'Campo obligatorio: debe iniciarse en 1 (1 = activo, 0 = inactivo)',
  CONSTRAINT fk_monitor_persona FOREIGN KEY (id_persona) REFERENCES documento_identidad(id),
  CONSTRAINT fk_monitor_punto   FOREIGN KEY (id_punto)   REFERENCES punto_acopio(id_punto),
  CONSTRAINT chk_monitor_activo CHECK (activo IN (0,1))
) ENGINE = InnoDB;

CREATE TABLE categoria_material (
  id_categoria INT AUTO_INCREMENT PRIMARY KEY,
  nombre       VARCHAR(50) NOT NULL UNIQUE,
  activo       NUMERIC(1) NOT NULL DEFAULT 1 COMMENT 'Campo obligatorio: debe iniciarse en 1 (1 = activo, 0 = inactivo)',
  CONSTRAINT chk_categoria_activo CHECK (activo IN (0,1))
) ENGINE = InnoDB;

CREATE TABLE material (
  id_material   INT AUTO_INCREMENT PRIMARY KEY,
  nombre        VARCHAR(80) NOT NULL UNIQUE,
  id_categoria  INT NOT NULL,
  puntos_por_kg DECIMAL(8,2) NOT NULL,
  precio_ref_kg DECIMAL(10,2) NOT NULL,
  ficha_tecnica JSON NOT NULL,
  activo        NUMERIC(1) NOT NULL DEFAULT 1 COMMENT 'Campo obligatorio: debe iniciarse en 1 (1 = activo, 0 = inactivo)',
  CONSTRAINT fk_material_categoria FOREIGN KEY (id_categoria) REFERENCES categoria_material(id_categoria),
  CONSTRAINT chk_puntos CHECK (puntos_por_kg >= 0),
  CONSTRAINT chk_precio CHECK (precio_ref_kg >= 0),
  CONSTRAINT chk_material_activo CHECK (activo IN (0,1))
) ENGINE = InnoDB;

CREATE TABLE campana (
  id_campana    INT AUTO_INCREMENT PRIMARY KEY,
  nombre        VARCHAR(100) NOT NULL,
  tipo          ENUM('ORDINARIA','EMERGENCIA') NOT NULL,
  descripcion   VARCHAR(255) NULL,
  fecha_inicio  DATE NOT NULL,
  fecha_fin     DATE NOT NULL,
  multiplicador_puntos DECIMAL(4,2) NOT NULL DEFAULT 1.00,
  activo        NUMERIC(1) NOT NULL DEFAULT 1 COMMENT 'Campo obligatorio: debe iniciarse en 1 (1 = activo, 0 = inactivo)',
  CONSTRAINT chk_fechas_campana CHECK (fecha_fin >= fecha_inicio),
  CONSTRAINT chk_multiplicador  CHECK (multiplicador_puntos BETWEEN 1.00 AND 5.00),
  CONSTRAINT chk_campana_activo CHECK (activo IN (0,1))
) ENGINE = InnoDB;

CREATE TABLE entrega (
  id_entrega  INT AUTO_INCREMENT PRIMARY KEY,
  fecha       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  id_socio    INT NOT NULL,
  id_punto    INT NOT NULL,
  id_monitor  INT NOT NULL,
  id_campana  INT NULL,
  observacion VARCHAR(255) NULL,
  activo      NUMERIC(1) NOT NULL DEFAULT 1 COMMENT 'Campo obligatorio: debe iniciarse en 1 (1 = activo, 0 = inactivo)',
  CONSTRAINT fk_entrega_socio   FOREIGN KEY (id_socio)   REFERENCES socio(id_socio),
  CONSTRAINT fk_entrega_punto   FOREIGN KEY (id_punto)   REFERENCES punto_acopio(id_punto),
  CONSTRAINT fk_entrega_monitor FOREIGN KEY (id_monitor) REFERENCES monitor(id_monitor),
  CONSTRAINT fk_entrega_campana FOREIGN KEY (id_campana) REFERENCES campana(id_campana),
  CONSTRAINT chk_entrega_activo CHECK (activo IN (0,1))
) ENGINE = InnoDB;

CREATE TABLE detalle_entrega (
  id_entrega       INT NOT NULL,
  id_material      INT NOT NULL,
  peso_kg          DECIMAL(8,2) NOT NULL,
  puntos_otorgados DECIMAL(10,2) NOT NULL DEFAULT 0,
  activo           NUMERIC(1) NOT NULL DEFAULT 1 COMMENT 'Campo obligatorio: debe iniciarse en 1 (1 = activo, 0 = inactivo)',
  PRIMARY KEY (id_entrega, id_material),
  CONSTRAINT fk_det_entrega  FOREIGN KEY (id_entrega)  REFERENCES entrega(id_entrega) ON DELETE CASCADE,
  CONSTRAINT fk_det_material FOREIGN KEY (id_material) REFERENCES material(id_material),
  CONSTRAINT chk_peso CHECK (peso_kg > 0),
  CONSTRAINT chk_detalle_activo CHECK (activo IN (0,1))
) ENGINE = InnoDB;

CREATE TABLE alerta_entrega (
  id_alerta     INT AUTO_INCREMENT PRIMARY KEY,
  id_entrega    INT NOT NULL UNIQUE,
  peso_total_kg DECIMAL(10,2) NOT NULL,
  motivo        VARCHAR(255) NOT NULL,
  fecha_alerta  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  revisada      NUMERIC(1) NOT NULL DEFAULT 0,
  activo        NUMERIC(1) NOT NULL DEFAULT 1 COMMENT 'Campo obligatorio: debe iniciarse en 1 (1 = activo, 0 = inactivo)',
  CONSTRAINT fk_alerta_entrega FOREIGN KEY (id_entrega) REFERENCES entrega(id_entrega) ON DELETE CASCADE,
  CONSTRAINT chk_alerta_revisada CHECK (revisada IN (0,1)),
  CONSTRAINT chk_alerta_activo   CHECK (activo IN (0,1))
) ENGINE = InnoDB;

CREATE TABLE planta_recicladora (
  id_planta           INT AUTO_INCREMENT PRIMARY KEY,
  rut                 VARCHAR(12) NOT NULL UNIQUE,
  razon_social        VARCHAR(120) NOT NULL,
  id_persona_contacto INT NULL,
  telefono            VARCHAR(20) NULL,
  id_comuna           INT NOT NULL,
  activo              NUMERIC(1) NOT NULL DEFAULT 1 COMMENT 'Campo obligatorio: debe iniciarse en 1 (1 = activo, 0 = inactivo)',
  CONSTRAINT fk_planta_contacto FOREIGN KEY (id_persona_contacto) REFERENCES documento_identidad(id),
  CONSTRAINT fk_planta_comuna   FOREIGN KEY (id_comuna) REFERENCES comuna(id_comuna),
  CONSTRAINT chk_planta_activo  CHECK (activo IN (0,1))
) ENGINE = InnoDB;

CREATE TABLE orden_despacho (
  id_orden       INT AUTO_INCREMENT PRIMARY KEY,
  id_planta      INT NOT NULL,
  id_punto_origen INT NOT NULL,
  fecha_emision  DATE NOT NULL,
  fecha_retiro   DATE NULL,
  estado         ENUM('PENDIENTE','RETIRADA','ANULADA') NOT NULL DEFAULT 'PENDIENTE',
  monto_total    DECIMAL(14,2) NOT NULL DEFAULT 0,
  activo         NUMERIC(1) NOT NULL DEFAULT 1 COMMENT 'Campo obligatorio: debe iniciarse en 1 (1 = activo, 0 = inactivo)',
  CONSTRAINT fk_orden_planta FOREIGN KEY (id_planta) REFERENCES planta_recicladora(id_planta),
  CONSTRAINT fk_orden_punto  FOREIGN KEY (id_punto_origen) REFERENCES punto_acopio(id_punto),
  CONSTRAINT chk_retiro CHECK (fecha_retiro IS NULL OR fecha_retiro >= fecha_emision),
  CONSTRAINT chk_orden_activo CHECK (activo IN (0,1))
) ENGINE = InnoDB;

CREATE TABLE detalle_despacho (
  id_orden     INT NOT NULL,
  id_material  INT NOT NULL,
  kg_vendidos  DECIMAL(10,2) NOT NULL,
  precio_kg    DECIMAL(10,2) NOT NULL,
  activo       NUMERIC(1) NOT NULL DEFAULT 1 COMMENT 'Campo obligatorio: debe iniciarse en 1 (1 = activo, 0 = inactivo)',
  PRIMARY KEY (id_orden, id_material),
  CONSTRAINT fk_dd_orden    FOREIGN KEY (id_orden)    REFERENCES orden_despacho(id_orden) ON DELETE CASCADE,
  CONSTRAINT fk_dd_material FOREIGN KEY (id_material) REFERENCES material(id_material),
  CONSTRAINT chk_kg_vendidos CHECK (kg_vendidos > 0),
  CONSTRAINT chk_precio_kg   CHECK (precio_kg >= 0),
  CONSTRAINT chk_dd_activo   CHECK (activo IN (0,1))
) ENGINE = InnoDB;

CREATE INDEX idx_entrega_fecha  ON entrega(fecha);
CREATE INDEX idx_entrega_socio  ON entrega(id_socio);
CREATE INDEX idx_punto_padre    ON punto_acopio(id_padre);

CREATE VIEW v_socio_basico AS
SELECT s.id_socio,
       COALESCE(s.rut_organizacion, p.rut, p.numero_pasaporte)       AS documento,
       COALESCE(s.razon_social, CONCAT(p.nombre, ' ', p.apellido_paterno)) AS nombre,
       s.tipo_socio,
       s.id_comuna
FROM socio s
JOIN documento_identidad p ON p.id = s.id_persona
WHERE s.activo = 1;

DELIMITER $$

CREATE TRIGGER trg_detalle_calcular_puntos
BEFORE INSERT ON detalle_entrega
FOR EACH ROW
BEGIN
  DECLARE v_puntos_kg     DECIMAL(8,2) DEFAULT 0;
  DECLARE v_multiplicador DECIMAL(4,2) DEFAULT 1.00;

  SELECT puntos_por_kg INTO v_puntos_kg
  FROM material
  WHERE id_material = NEW.id_material;

  SELECT COALESCE(c.multiplicador_puntos, 1.00) INTO v_multiplicador
  FROM entrega e
  LEFT JOIN campana c
         ON c.id_campana = e.id_campana
        AND DATE(e.fecha) BETWEEN c.fecha_inicio AND c.fecha_fin
  WHERE e.id_entrega = NEW.id_entrega;

  SET NEW.puntos_otorgados = ROUND(NEW.peso_kg * v_puntos_kg * v_multiplicador, 2);
END$$

CREATE TRIGGER trg_detalle_saldo_y_alerta
AFTER INSERT ON detalle_entrega
FOR EACH ROW
BEGIN
  DECLARE v_total_kg DECIMAL(10,2) DEFAULT 0;

  UPDATE socio s
  JOIN entrega e ON e.id_socio = s.id_socio
  SET s.saldo_puntos = s.saldo_puntos + NEW.puntos_otorgados
  WHERE e.id_entrega = NEW.id_entrega;

  SELECT SUM(peso_kg) INTO v_total_kg
  FROM detalle_entrega
  WHERE id_entrega = NEW.id_entrega;

  IF v_total_kg > 50 THEN
    INSERT INTO alerta_entrega (id_entrega, peso_total_kg, motivo)
    VALUES (NEW.id_entrega, v_total_kg,
            CONCAT('Entrega de ', v_total_kg,
                   ' kg supera el umbral de 50 kg: revisar posible acopio comercial no declarado'))
    ON DUPLICATE KEY UPDATE
      peso_total_kg = v_total_kg,
      motivo = CONCAT('Entrega de ', v_total_kg,
                      ' kg supera el umbral de 50 kg: revisar posible acopio comercial no declarado'),
      fecha_alerta = CURRENT_TIMESTAMP;
  END IF;
END$$

DELIMITER ;

INSERT INTO sexo (id, nombre) VALUES
 (1,'Femenino'), (2,'Masculino'), (3,'No binario');

INSERT INTO nacionalidad (id, gentilicio_femenino, gentilicio_masculino, plural_masculino, plural_femenino) VALUES
 (1,'chilena',   'chileno',   'chilenos',   'chilenas'),
 (2,'peruana',   'peruano',   'peruanos',   'peruanas'),
 (3,'venezolana','venezolano','venezolanos','venezolanas'),
 (4,'colombiana','colombiano','colombianos','colombianas'),
 (5,'haitiana',  'haitiano',  'haitianos',  'haitianas');

INSERT INTO visa_tipo (id, nombre) VALUES
 (1,'Residencia temporal'), (2,'Residencia definitiva'), (3,'Permanencia transitoria');

INSERT INTO documento_identidad
 (id, sexo_id, nacionalidad_id, visa_tipo_id, nombre, apellido_paterno, apellido_materno, rut, numero_pasaporte, fecha_nacimiento) VALUES

 (1, 1,1,NULL,'María',     'González', 'Tapia',   '15234567-8',NULL,        '1985-04-12'),
 (2, 2,1,NULL,'Juan',      'Pérez',    'Lagos',   '16345678-9',NULL,        '1987-09-03'),
 (3, 1,1,NULL,'Carolina',  'Muñoz',    'Rivas',   '17456789-0',NULL,        '1990-01-25'),
 (4, 2,1,NULL,'Pedro',     'Soto',     NULL,      '14567890-1',NULL,        '1979-06-18'),
 (5, 1,2,2,   'Ana',       'Rojas',    'Quispe',  NULL,        'PE4829173', '1988-08-09'),
 (6, 2,1,NULL,'Luis',      'Fuentes',  'Mora',    '13789012-3',NULL,        '1975-11-30'),
 (7, 1,1,NULL,'Camila',    'Díaz',     'Pino',    '19890123-4',NULL,        '1996-02-14'),
 (8, 2,3,1,   'Jorge',     'Contreras','Blanco',  NULL,        'VE1234567', '1984-05-27'),
 (9, 1,1,NULL,'Valentina', 'Silva',    'Araya',   '20012345-6',NULL,        '1999-07-07'),
 (10,1,1,NULL,'Rosa',      'Martínez', 'Vega',    '11123456-7',NULL,        '1962-03-21'),
 (11,2,1,NULL,'Felipe',    'Vargas',   'Cortés',  '21567890-5',NULL,        '2003-10-10'),

 (12,2,1,NULL,'Luis',      'Ramírez',  'Olave',   '12345678-5',NULL,        '1970-12-01'),
 (13,1,1,NULL,'Patricia',  'Herrera',  'Salas',   '13456789-2',NULL,        '1973-02-17'),
 (14,1,1,NULL,'Marta',     'Sepúlveda','Ríos',    '10234567-4',NULL,        '1958-09-29'),
 (15,2,5,2,   'Jean',      'Baptiste', NULL,      '25678901-3','HT5521098', '1986-04-04'),

 (16,1,1,NULL,'Daniela',   'Reyes',    'Castro',  '17111222-3',NULL,        '1991-03-15'),
 (17,2,1,NULL,'Matías',    'Herrera',  'Fuentes', '16222333-4',NULL,        '1989-10-02'),
 (18,1,1,NULL,'Javiera',   'Castro',   'León',    '18333444-5',NULL,        '1993-06-23'),
 (19,2,1,NULL,'Tomás',     'Navarro',  'Gómez',   '15444555-6',NULL,        '1986-01-11'),
 (20,1,1,NULL,'Francisca', 'Pinto',    'Soto',    '19555666-7',NULL,        '1997-08-30'),
 (21,2,1,NULL,'Ignacio',   'Morales',  'Vidal',   '14666777-8',NULL,        '1982-12-19'),
 (22,1,1,NULL,'Constanza', 'Vera',     'Muñoz',   '20777888-9',NULL,        '2000-05-05'),

 (23,2,1,NULL,'Rodrigo',   'Lagos',    'Pardo',   '15888999-0',NULL,        '1980-07-14'),
 (24,1,1,NULL,'Paula',     'Bravo',    'Cid',     '16999000-1',NULL,        '1983-11-08'),
 (25,2,4,2,   'Sergio',    'Ortiz',    'Mejía',   NULL,        'CO98765432','1977-03-03');

INSERT INTO comuna (id_comuna, nombre) VALUES
 (1,'Maipú'), (2,'Pudahuel'), (3,'Cerrillos'), (4,'La Florida'),
 (5,'Puente Alto'), (6,'Peñalolén'), (7,'Macul');

INSERT INTO punto_acopio (id_punto, nombre, tipo, direccion, id_comuna, id_padre, capacidad_kg) VALUES
 (1, 'Sede Central - Planta de Clasificación', 'SEDE',   'Camino Industrial 1200',   1, NULL, 50000),
 (2, 'Centro Zonal Poniente',                  'ZONAL',  'Av. Principal 3450',       2, 1,    8000),
 (3, 'Centro Zonal Sur',                       'ZONAL',  'Av. Los Quillayes 980',    4, 1,    8000),
 (4, 'Centro Zonal Oriente',                   'ZONAL',  'Calle Los Robles 2210',    6, 1,    8000),
 (5, 'Punto Limpio JV Los Aromos',             'BARRIAL','Pasaje Los Aromos 145',    2, 2,    600),
 (6, 'Punto Limpio Villa Esperanza',           'BARRIAL','Calle Esperanza 88',       1, 2,    600),
 (7, 'Punto Limpio Plaza Central',             'BARRIAL','Plaza Central s/n',        3, 2,    500),
 (8, 'Punto Limpio Las Acacias',               'BARRIAL','Av. Las Acacias 1320',     4, 3,    600),
 (9, 'Punto Limpio Villa Nueva',               'BARRIAL','Pasaje Nueva Vida 56',     5, 3,    600),
 (10,'Punto Limpio Lo Arrayán',                'BARRIAL','Calle El Arrayán 410',     6, 4,    500),
 (11,'Punto Limpio Parque Norte',              'BARRIAL','Av. Parque Norte 777',     7, 4,    500);

INSERT INTO socio (id_socio, id_persona, tipo_socio, razon_social, rut_organizacion, email, telefono, direccion, id_comuna, fecha_registro) VALUES
 (1, 1, 'VECINO',NULL,NULL,'maria.g@correo.cl',  '+56911111111','Los Aromos 12',     2,'2026-08-01'),
 (2, 2, 'VECINO',NULL,NULL,'juan.p@correo.cl',   '+56922222222','Esperanza 45',      1,'2026-08-03'),
 (3, 3, 'VECINO',NULL,NULL,'caro.m@correo.cl',   '+56933333333','Las Acacias 310',   4,'2026-08-05'),
 (4, 4, 'VECINO',NULL,NULL,NULL,                 '+56944444444','Nueva Vida 22',     5,'2026-08-06'),
 (5, 5, 'VECINO',NULL,NULL,'ana.r@correo.cl',    '+56955555555','El Arrayán 15',     6,'2026-08-10'),
 (6, 6, 'VECINO',NULL,NULL,'luis.f@correo.cl',   NULL,          'Parque Norte 501',  7,'2026-08-12'),
 (7, 7, 'VECINO',NULL,NULL,'camila.d@correo.cl', '+56977777777','Plaza Central 9',   3,'2026-08-15'),
 (8, 8, 'VECINO',NULL,NULL,NULL,                 '+56988888888','Nueva Vida 80',     5,'2026-08-20'),
 (9, 9, 'VECINO',NULL,NULL,'vale.s@correo.cl',   '+56999999999','Parque Norte 120',  7,'2026-08-22'),
 (10,10,'VECINO',NULL,NULL,'rosa.m@correo.cl',   '+56910101010','Plaza Central 33',  3,'2026-08-25'),
 (11,12,'COMERCIO','Almacén Don Lucho',          '76123456-1','contacto@donlucho.cl','+56221111111','Esperanza 200',1,'2026-08-02'),
 (12,13,'COMERCIO','Minimarket La Esquina',      '76234567-2','ventas@laesquina.cl','+56222222222','Las Acacias 900',4,'2026-08-04'),
 (13,14,'JUNTA_VECINOS','Junta de Vecinos Lo Arrayán','65345678-3','jv.loarrayan@correo.cl','+56933330000','El Arrayán 1',6,'2026-08-07'),
 (14,15,'COMERCIO','Botillería El Roble',        '76456789-4','elroble@correo.cl','+56224444444','Los Aromos 300',   2,'2026-09-01'),
 (15,11,'VECINO',NULL,NULL,'felipe.v@correo.cl', '+56915151515','Esperanza 77',      1,'2026-11-28');

INSERT INTO monitor (id_monitor, id_persona, telefono, id_punto) VALUES
 (1,16,'+56960000001',5),
 (2,17,'+56960000002',6),
 (3,18,'+56960000003',8),
 (4,19,'+56960000004',9),
 (5,20,'+56960000005',10),
 (6,21,'+56960000006',11),
 (7,22,'+56960000007',7);

INSERT INTO categoria_material (id_categoria, nombre) VALUES
 (1,'Plásticos'), (2,'Vidrios'), (3,'Metales'), (4,'Cartones y papeles'), (5,'Electrónicos menores');

INSERT INTO material (id_material, nombre, id_categoria, puntos_por_kg, precio_ref_kg, ficha_tecnica) VALUES
 (1,'Botellas PET', 1, 10, 250,
   '{"polimero":"PET","codigo_resina":1,"limpieza":"enjuagado","retiro_etiquetas":true,"retiro_tapas":true,"compactar":true}'),
 (2,'Envases HDPE', 1, 8, 200,
   '{"polimero":"HDPE","codigo_resina":2,"limpieza":"sin restos de producto","retiro_etiquetas":false,"retiro_tapas":false,"compactar":true}'),
 (3,'Vidrio de envases', 2, 3, 40,
   '{"colores_aceptados":["verde","ámbar","transparente"],"sin_tapas":true,"acepta_vidrio_plano":false,"limpieza":"enjuagado"}'),
 (4,'Latas de aluminio', 3, 25, 900,
   '{"metal":"aluminio","magnetico":false,"aplastado":true,"limpieza":"sin líquidos"}'),
 (5,'Chatarra de fierro', 3, 4, 150,
   '{"metal":"fierro","magnetico":true,"largo_max_cm":100,"sin_pintura_toxica":true}'),
 (6,'Cartón corrugado', 4, 5, 90,
   '{"seco":true,"sin_cinta_adhesiva":true,"plegado":true,"acepta_encerado":false}'),
 (7,'Papel blanco', 4, 6, 120,
   '{"seco":true,"sin_corchetes":false,"acepta_triturado":true}'),
 (8,'Celulares y pequeños electrónicos', 5, 40, 1500,
   '{"bateria":{"incluida":false,"tipo":"litio","estado":"retirada por separado"},"componentes_peligrosos":["batería de litio","soldadura con plomo"],"voltaje_max_v":12,"manipulacion":"usar guantes"}'),
 (9,'Pequeños electrodomésticos', 5, 15, 300,
   '{"bateria":{"incluida":false},"componentes_peligrosos":[],"voltaje":"220V","cable_incluido":true}');

UPDATE material
SET ficha_tecnica = JSON_SET(ficha_tecnica, '$.retiro_tapas', false, '$.observacion', 'Tapas se reciben aparte desde oct-2026')
WHERE id_material = 1;

INSERT INTO campana (id_campana, nombre, tipo, descripcion, fecha_inicio, fecha_fin, multiplicador_puntos) VALUES
 (1,'Operativo Post-Temporal Octubre','EMERGENCIA',
    'Recolección extraordinaria de residuos tras sistema frontal; puntos x1,5',
    '2026-10-05','2026-10-20',1.50);

INSERT INTO entrega (id_entrega, fecha, id_socio, id_punto, id_monitor, id_campana) VALUES
 (1, '2026-09-02 10:15:00', 1, 5, 1, NULL),
 (2, '2026-09-03 11:00:00', 2, 6, 2, NULL),
 (3, '2026-09-05 09:40:00', 3, 8, 3, NULL),
 (4, '2026-09-10 16:20:00', 4, 9, 4, NULL),
 (5, '2026-09-12 12:05:00', 5,10, 5, NULL),
 (6, '2026-09-15 17:30:00',11, 6, 2, NULL),
 (7, '2026-09-20 10:50:00', 6,11, 6, NULL),
 (8, '2026-09-25 15:10:00', 7, 7, 7, NULL),
 (9, '2026-10-01 18:00:00',12, 8, 3, NULL),
 (10,'2026-10-06 09:30:00', 1, 5, 1, 1),
 (11,'2026-10-08 11:45:00', 8, 9, 4, 1),
 (12,'2026-10-12 10:00:00',13,10, 5, 1),
 (13,'2026-10-15 13:20:00', 9,11, 6, 1),
 (14,'2026-10-22 16:40:00', 2, 6, 2, NULL),
 (15,'2026-10-28 10:10:00',10, 7, 7, NULL),
 (16,'2026-11-03 19:00:00',14, 5, 1, NULL),
 (17,'2026-11-06 09:15:00', 3, 8, 3, NULL),
 (18,'2026-11-10 12:30:00', 5,10, 5, NULL),
 (19,'2026-11-14 11:00:00', 6,11, 6, NULL),
 (20,'2026-11-20 15:45:00', 4, 9, 4, NULL),
 (21,'2026-12-01 10:30:00',10, 7, 7, NULL);

INSERT INTO detalle_entrega (id_entrega, id_material, peso_kg) VALUES
 (1,1,3.50),(1,3,6.00),
 (2,6,8.00),(2,7,2.50),
 (3,1,2.00),(3,4,1.20),
 (4,3,10.00),
 (5,8,1.50),(5,9,4.00),
 (6,6,35.00),(6,1,12.00),
 (7,7,5.00),(7,6,4.00),
 (8,2,3.00),(8,1,1.80),
 (9,6,40.00),(9,3,18.00),
 (10,5,15.00),(10,4,2.00),
 (11,3,12.00),(11,1,4.00),
 (12,6,30.00),(12,5,25.00),
 (13,8,0.80),
 (14,3,7.50),
 (15,2,2.20),(15,7,3.00),
 (16,4,52.00),
 (17,1,3.00),(17,6,5.00),
 (18,9,6.50),
 (19,3,9.00),(19,4,0.90),
 (20,1,2.50),(20,2,1.50),(20,7,4.00),
 (21,6,45.00),(21,3,8.00);

INSERT INTO planta_recicladora (id_planta, rut, razon_social, id_persona_contacto, telefono, id_comuna) VALUES
 (1,'77111222-3','Polímeros Andinos SpA (ficticia)',        23,'+56227000001',3),
 (2,'77222333-4','Vidriera del Valle Ltda. (ficticia)',     24,'+56227000002',2),
 (3,'77333444-5','Fibras y Metales Central S.A. (ficticia)',25,'+56227000003',1);

INSERT INTO orden_despacho (id_orden, id_planta, id_punto_origen, fecha_emision, fecha_retiro, estado) VALUES
 (1, 1, 1, '2026-10-05', '2026-10-07', 'RETIRADA'),
 (2, 3, 1, '2026-10-30', '2026-11-02', 'RETIRADA'),
 (3, 2, 1, '2026-11-25', NULL,         'PENDIENTE');

INSERT INTO detalle_despacho (id_orden, id_material, kg_vendidos, precio_kg) VALUES
 (1,1,20.00,260),(1,2,4.00,210),
 (2,6,100.00,95),(2,7,10.00,125),(2,4,50.00,920),
 (3,3,60.00,42);

UPDATE orden_despacho o
JOIN (SELECT id_orden, SUM(kg_vendidos * precio_kg) AS total
      FROM detalle_despacho GROUP BY id_orden) d ON d.id_orden = o.id_orden
SET o.monto_total = d.total;

SELECT m.nombre,
       m.ficha_tecnica->>'$.polimero'        AS polimero,
       m.ficha_tecnica->>'$.limpieza'        AS limpieza_requerida,
       m.ficha_tecnica->>'$.observacion'     AS observacion
FROM material m
WHERE m.ficha_tecnica->>'$.retiro_etiquetas' = 'true';

SELECT m.nombre AS material,
       jt.componente,
       m.ficha_tecnica->>'$.bateria.estado' AS estado_bateria,
       m.ficha_tecnica->>'$.manipulacion'   AS manipulacion
FROM material m
JOIN categoria_material c ON c.id_categoria = m.id_categoria
JOIN JSON_TABLE(m.ficha_tecnica, '$.componentes_peligrosos[*]'
       COLUMNS (componente VARCHAR(60) PATH '$')) AS jt
WHERE c.nombre = 'Electrónicos menores';

WITH RECURSIVE red AS (
  SELECT id_punto, nombre, tipo, id_padre, 0 AS nivel,
         CAST(nombre AS CHAR(500)) AS ruta
  FROM punto_acopio
  WHERE id_padre IS NULL
  UNION ALL
  SELECT p.id_punto, p.nombre, p.tipo, p.id_padre, r.nivel + 1,
         CONCAT(r.ruta, ' > ', p.nombre)
  FROM punto_acopio p
  JOIN red r ON p.id_padre = r.id_punto
)
SELECT nivel,
       CONCAT(REPEAT('    ', nivel), nombre) AS punto,
       tipo,
       ruta
FROM red
ORDER BY ruta;

WITH RECURSIVE ruta AS (
  SELECT id_punto, nombre, tipo, id_padre, 1 AS paso
  FROM punto_acopio
  WHERE id_punto = 9
  UNION ALL
  SELECT p.id_punto, p.nombre, p.tipo, p.id_padre, r.paso + 1
  FROM punto_acopio p
  JOIN ruta r ON p.id_punto = r.id_padre
)
SELECT paso, nombre, tipo FROM ruta ORDER BY paso;

WITH RECURSIVE dependientes AS (
  SELECT id_punto AS id_raiz, id_punto
  FROM punto_acopio
  UNION ALL
  SELECT d.id_raiz, p.id_punto
  FROM dependientes d
  JOIN punto_acopio p ON p.id_padre = d.id_punto
)
SELECT r.nombre AS centro,
       r.tipo,
       COUNT(DISTINCT e.id_entrega)        AS entregas,
       ROUND(COALESCE(SUM(de.peso_kg),0),2) AS kg_acumulados
FROM dependientes d
JOIN punto_acopio r          ON r.id_punto = d.id_raiz
LEFT JOIN entrega e          ON e.id_punto = d.id_punto
LEFT JOIN detalle_entrega de ON de.id_entrega = e.id_entrega
WHERE r.tipo IN ('SEDE','ZONAL')
GROUP BY r.id_punto, r.nombre, r.tipo
ORDER BY r.tipo DESC, kg_acumulados DESC;

SELECT e.id_entrega,
       DATE_FORMAT(e.fecha, '%d-%m-%Y') AS fecha,
       COALESCE(s.razon_social, CONCAT(ps.nombre, ' ', ps.apellido_paterno)) AS socio,
       p.nombre                         AS punto_limpio,
       CONCAT(pm.nombre, ' ', pm.apellido_paterno) AS monitor,
       m.nombre                         AS material,
       de.peso_kg,
       de.puntos_otorgados,
       COALESCE(c.nombre, '-')          AS campana
FROM entrega e
JOIN socio s                ON s.id_socio    = e.id_socio
JOIN documento_identidad ps ON ps.id         = s.id_persona
JOIN punto_acopio p         ON p.id_punto    = e.id_punto
JOIN monitor mo             ON mo.id_monitor = e.id_monitor
JOIN documento_identidad pm ON pm.id         = mo.id_persona
JOIN detalle_entrega de     ON de.id_entrega = e.id_entrega
JOIN material m             ON m.id_material = de.id_material
LEFT JOIN campana c         ON c.id_campana  = e.id_campana
ORDER BY e.fecha, m.nombre;

SELECT s.id_socio,
       COALESCE(s.razon_social, CONCAT(p.nombre, ' ', p.apellido_paterno)) AS nombre,
       s.tipo_socio, co.nombre AS comuna,
       DATE_FORMAT(s.fecha_registro, '%d-%m-%Y') AS fecha_registro
FROM socio s
JOIN documento_identidad p ON p.id = s.id_persona
JOIN comuna co             ON co.id_comuna = s.id_comuna
LEFT JOIN entrega e        ON e.id_socio = s.id_socio
WHERE e.id_entrega IS NULL;

SELECT h.nombre AS punto,
       h.tipo,
       COALESCE(sup.nombre, '(raíz de la red)') AS reporta_a
FROM punto_acopio h
LEFT JOIN punto_acopio sup ON sup.id_punto = h.id_padre
ORDER BY h.id_punto;

SELECT c.nombre                               AS categoria,
       COUNT(*)                               AS lineas_entrega,
       ROUND(SUM(de.peso_kg),2)               AS kg_totales,
       ROUND(AVG(de.peso_kg),2)               AS kg_promedio,
       ROUND(SUM(de.peso_kg * m.precio_ref_kg),0) AS valor_ref_clp
FROM detalle_entrega de
JOIN material m           ON m.id_material = de.id_material
JOIN categoria_material c ON c.id_categoria = m.id_categoria
GROUP BY c.nombre
ORDER BY kg_totales DESC;

SELECT RANK() OVER (ORDER BY s.saldo_puntos DESC) AS ranking,
       COALESCE(s.razon_social, CONCAT(p.nombre, ' ', p.apellido_paterno)) AS nombre,
       s.tipo_socio,
       COUNT(DISTINCT e.id_entrega)  AS entregas,
       ROUND(SUM(de.peso_kg),2)      AS kg_aportados,
       s.saldo_puntos
FROM socio s
JOIN documento_identidad p ON p.id = s.id_persona
JOIN entrega e             ON e.id_socio = s.id_socio
JOIN detalle_entrega de    ON de.id_entrega = e.id_entrega
GROUP BY s.id_socio, s.razon_social, p.nombre, p.apellido_paterno, s.tipo_socio, s.saldo_puntos
ORDER BY ranking;

SELECT co.nombre AS comuna,
       COUNT(DISTINCT s.id_socio)  AS socios_activos,
       ROUND(SUM(de.peso_kg),2)    AS kg_totales
FROM comuna co
JOIN socio s            ON s.id_comuna = co.id_comuna
JOIN entrega e          ON e.id_socio = s.id_socio
JOIN detalle_entrega de ON de.id_entrega = e.id_entrega
GROUP BY co.nombre
HAVING SUM(de.peso_kg) > 40
ORDER BY kg_totales DESC;

SELECT pl.razon_social,
       COUNT(DISTINCT o.id_orden)      AS ordenes,
       SUM(dd.kg_vendidos)             AS kg_vendidos,
       SUM(dd.kg_vendidos * dd.precio_kg) AS monto_clp,
       DATE_FORMAT(MAX(o.fecha_retiro), '%d-%m-%Y') AS ultimo_retiro
FROM planta_recicladora pl
JOIN orden_despacho o    ON o.id_planta = pl.id_planta AND o.estado <> 'ANULADA'
JOIN detalle_despacho dd ON dd.id_orden = o.id_orden
GROUP BY pl.razon_social
ORDER BY monto_clp DESC;

SELECT m.nombre,
       COALESCE(a.kg_acopiados,0)                          AS kg_acopiados,
       COALESCE(v.kg_vendidos,0)                           AS kg_vendidos,
       COALESCE(a.kg_acopiados,0) - COALESCE(v.kg_vendidos,0) AS kg_en_stock
FROM material m
LEFT JOIN (SELECT id_material, SUM(peso_kg) AS kg_acopiados
           FROM detalle_entrega GROUP BY id_material) a ON a.id_material = m.id_material
LEFT JOIN (SELECT dd.id_material, SUM(dd.kg_vendidos) AS kg_vendidos
           FROM detalle_despacho dd
           JOIN orden_despacho o ON o.id_orden = dd.id_orden
           WHERE o.estado <> 'ANULADA'
           GROUP BY dd.id_material) v ON v.id_material = m.id_material
ORDER BY kg_en_stock DESC;

SELECT a.id_alerta, a.id_entrega,
       COALESCE(s.razon_social, CONCAT(p.nombre, ' ', p.apellido_paterno)) AS socio,
       s.tipo_socio, a.peso_total_kg,
       DATE_FORMAT(a.fecha_alerta, '%d-%m-%Y %H:%i') AS fecha_alerta,
       a.revisada, a.motivo
FROM alerta_entrega a
JOIN entrega e             ON e.id_entrega = a.id_entrega
JOIN socio s               ON s.id_socio = e.id_socio
JOIN documento_identidad p ON p.id = s.id_persona
ORDER BY a.peso_total_kg DESC;

SELECT COALESCE(c.nombre, 'Operación ordinaria') AS periodo,
       COUNT(DISTINCT e.id_entrega)  AS entregas,
       COUNT(DISTINCT e.id_socio)    AS socios,
       ROUND(SUM(de.peso_kg),2)      AS kg,
       ROUND(SUM(de.puntos_otorgados),2) AS puntos_entregados
FROM entrega e
JOIN detalle_entrega de ON de.id_entrega = e.id_entrega
LEFT JOIN campana c     ON c.id_campana = e.id_campana
GROUP BY COALESCE(c.nombre, 'Operación ordinaria');

SELECT s.id_socio, s.saldo_puntos,
       COALESCE(SUM(de.puntos_otorgados),0) AS suma_detalle
FROM socio s
LEFT JOIN entrega e          ON e.id_socio = s.id_socio
LEFT JOIN detalle_entrega de ON de.id_entrega = e.id_entrega
GROUP BY s.id_socio, s.saldo_puntos
HAVING s.saldo_puntos <> COALESCE(SUM(de.puntos_otorgados),0);

SELECT n.plural_masculino AS nacionalidad,
       COUNT(DISTINCT p.id)                                          AS personas,
       COUNT(DISTINCT CASE WHEN s.tipo_socio = 'VECINO' THEN p.id END) AS vecinos,
       COUNT(DISTINCT CASE WHEN s.tipo_socio <> 'VECINO' THEN p.id END) AS representantes,
       COUNT(DISTINCT mo.id_persona)                                 AS monitores,
       COUNT(DISTINCT CASE WHEN p.visa_tipo_id IS NOT NULL THEN p.id END) AS con_visa
FROM documento_identidad p
JOIN nacionalidad n   ON n.id = p.nacionalidad_id
LEFT JOIN socio s     ON s.id_persona = p.id
LEFT JOIN monitor mo  ON mo.id_persona = p.id
WHERE p.activo = 1
GROUP BY n.plural_masculino
ORDER BY personas DESC;

SELECT v.id_socio, v.nombre, s.saldo_puntos
FROM v_socio_basico v JOIN socio s ON s.id_socio = v.id_socio
WHERE v.id_socio = 9;

INSERT INTO entrega (fecha, id_socio, id_punto, id_monitor)
VALUES ('2026-12-03 21:05:00', 9, 11, 6);
SET @nueva = LAST_INSERT_ID();
INSERT INTO detalle_entrega (id_entrega, id_material, peso_kg) VALUES
 (@nueva, 6, 50.00), (@nueva, 3, 5.00);

SELECT v.nombre, s.saldo_puntos, d.id_material, d.peso_kg,
       d.puntos_otorgados, a.peso_total_kg AS alerta_kg
FROM socio s
JOIN v_socio_basico v      ON v.id_socio = s.id_socio
JOIN entrega e             ON e.id_socio = s.id_socio
JOIN detalle_entrega d     ON d.id_entrega = e.id_entrega
LEFT JOIN alerta_entrega a ON a.id_entrega = e.id_entrega
WHERE e.id_entrega = @nueva;

SELECT a.id_alerta, a.id_entrega,
       COALESCE(s.razon_social, CONCAT(p.nombre, ' ', p.apellido_paterno)) AS socio,
       s.tipo_socio, a.peso_total_kg,
       DATE_FORMAT(a.fecha_alerta, '%d-%m-%Y %H:%i') AS fecha_alerta,
       a.revisada, a.motivo
FROM alerta_entrega a
JOIN entrega e             ON e.id_entrega = a.id_entrega
JOIN socio s               ON s.id_socio = e.id_socio
JOIN documento_identidad p ON p.id = s.id_persona
ORDER BY a.peso_total_kg DESC;

CREATE ROLE 'administrador_cooperativa', 'monitor_terreno';

GRANT ALL PRIVILEGES ON ecobarrio.* TO 'administrador_cooperativa';

GRANT SELECT ON ecobarrio.material           TO 'monitor_terreno';
GRANT SELECT ON ecobarrio.categoria_material TO 'monitor_terreno';
GRANT SELECT ON ecobarrio.punto_acopio       TO 'monitor_terreno';
GRANT SELECT ON ecobarrio.comuna             TO 'monitor_terreno';
GRANT SELECT ON ecobarrio.campana            TO 'monitor_terreno';
GRANT SELECT ON ecobarrio.v_socio_basico     TO 'monitor_terreno';
GRANT INSERT ON ecobarrio.entrega            TO 'monitor_terreno';
GRANT INSERT ON ecobarrio.detalle_entrega    TO 'monitor_terreno';

CREATE USER 'admin_eco'@'localhost'        IDENTIFIED BY 'EcoAdmin#2026';
CREATE USER 'monitor_pudahuel'@'localhost' IDENTIFIED BY 'EcoMonitor#2026';

GRANT 'administrador_cooperativa' TO 'admin_eco'@'localhost';
GRANT 'monitor_terreno'           TO 'monitor_pudahuel'@'localhost';

SET DEFAULT ROLE ALL TO 'admin_eco'@'localhost', 'monitor_pudahuel'@'localhost';

SHOW GRANTS FOR 'monitor_pudahuel'@'localhost' USING 'monitor_terreno';
SHOW GRANTS FOR 'admin_eco'@'localhost' USING 'administrador_cooperativa';

REVOKE SELECT ON ecobarrio.campana FROM 'monitor_terreno';
GRANT  SELECT ON ecobarrio.campana TO   'monitor_terreno';
