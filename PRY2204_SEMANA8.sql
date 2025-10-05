-- =============================================================================
-- SECCION 0: LIMPIEZA DE OBJETOS
-- Se eliminan las tablas y secuencias para permitir una re-ejecución limpia.
-- =============================================================================

DROP SEQUENCE SEQ_SALUD_ID;
DROP TABLE DETALLE_VENTA;
DROP TABLE VENTA;
DROP TABLE PRODUCTO;
DROP TABLE VENDEDOR;
DROP TABLE ADMINISTRATIVO;
DROP TABLE PROVEEDOR;
DROP TABLE EMPLEADO;
DROP TABLE COMUNA;
DROP TABLE SALUD;
DROP TABLE AFP;
DROP TABLE REGION;
DROP TABLE CATEGORIA;
DROP TABLE MARCA;
DROP TABLE MEDIO_PAGO;

-- =============================================================================
-- SECCION 1: CREACIÓN DE TABLAS
-- =============================================================================

CREATE TABLE REGION (
    id_region       NUMBER(4)       NOT NULL,
    nom_region      VARCHAR2(255)   NOT NULL
);

CREATE TABLE CATEGORIA (
    id_categoria    NUMBER(3)       NOT NULL,
    nombre_categoria VARCHAR2(255)  NOT NULL
);

CREATE TABLE MARCA (
    id_marca        NUMBER(3)       NOT NULL,
    nombre_marca    VARCHAR2(25)    NOT NULL
);

CREATE TABLE MEDIO_PAGO (
    id_mpago        NUMBER(3)       NOT NULL,
    nombre_mpago    VARCHAR2(50)    NOT NULL
);

CREATE TABLE SALUD (
    id_salud        NUMBER(5)       NOT NULL, -- CORREGIDO: De NUMBER(4) a NUMBER(5) por consistencia
    nom_salud       VARCHAR2(40)    NOT NULL
);

CREATE TABLE AFP (
    id_afp          NUMBER(5)       GENERATED AS IDENTITY (START WITH 210 INCREMENT BY 6) NOT NULL,
    nom_afp         VARCHAR2(255)   NOT NULL
);

CREATE TABLE COMUNA (
    id_comuna       NUMBER(4)       NOT NULL,
    nom_comuna      VARCHAR2(100)   NOT NULL,
    cod_region      NUMBER(4)       NOT NULL
);

CREATE TABLE EMPLEADO (
    id_empleado     NUMBER(4)       NOT NULL,
    rut_empleado    VARCHAR2(10)    NOT NULL,
    nombre_empleado VARCHAR2(25)    NOT NULL,
    apellido_paterno VARCHAR2(25)   NOT NULL,
    apellido_materno VARCHAR2(25)   NOT NULL,
    fecha_contratacion DATE         NOT NULL,
    sueldo_base     NUMBER(10)      NOT NULL,
    bono_jefatura   NUMBER(10),
    activo          CHAR(1)         NOT NULL,
    tipo_empleado   VARCHAR2(25)    NOT NULL,
    cod_salud       NUMBER(5)       NOT NULL,
    cod_afp         NUMBER(5)       NOT NULL
);

CREATE TABLE PROVEEDOR (
    id_proveedor    NUMBER(5)       NOT NULL,
    nombre_proveedor VARCHAR2(150)  NOT NULL,
    rut_proveedor   VARCHAR2(10)    NOT NULL,
    telefono        VARCHAR2(10)    NOT NULL,
    email           VARCHAR2(200)   NOT NULL,
    direccion       VARCHAR2(200)   NOT NULL,
    cod_comuna      NUMBER(4)       NOT NULL
);

CREATE TABLE ADMINISTRATIVO (
    id_empleado     NUMBER(4)       NOT NULL
);

CREATE TABLE VENDEDOR (
    id_empleado     NUMBER(4)       NOT NULL,
    comision_venta  NUMBER(5,2)     NOT NULL
);

CREATE TABLE VENTA (
    id_venta        NUMBER(4)       GENERATED AS IDENTITY (START WITH 5050 INCREMENT BY 3) NOT NULL,
    fecha_venta     DATE            NOT NULL,
    total_venta     NUMBER(10)      NOT NULL,
    cod_mpago       NUMBER(3)       NOT NULL,
    cod_empleado    NUMBER(4)       NOT NULL
);

CREATE TABLE PRODUCTO (
    id_producto     NUMBER(8)       NOT NULL,
    nombre_producto VARCHAR2(100)   NOT NULL,
    precio_unitario NUMBER(8)       NOT NULL,
    origen_nacional CHAR(1)         NOT NULL,
    stock_minimo    NUMBER(6)       NOT NULL,
    activo          CHAR(1)         NOT NULL,
    cod_marca       NUMBER(3)       NOT NULL,
    cod_categoria   NUMBER(3)       NOT NULL,
    cod_proveedor   NUMBER(5)       NOT NULL
);

CREATE TABLE DETALLE_VENTA (
    cod_venta       NUMBER(4)       NOT NULL,
    cod_producto    NUMBER(8)       NOT NULL,
    cantidad        NUMBER(6)       NOT NULL
);

-- =============================================================================
-- SECCION 2: CREACIÓN DE CLAVES PRIMARIAS (PK)
-- =============================================================================

ALTER TABLE REGION ADD CONSTRAINT PK_REGION PRIMARY KEY (id_region);
ALTER TABLE CATEGORIA ADD CONSTRAINT PK_CATEGORIA PRIMARY KEY (id_categoria);
ALTER TABLE MARCA ADD CONSTRAINT PK_MARCA PRIMARY KEY (id_marca);
ALTER TABLE MEDIO_PAGO ADD CONSTRAINT PK_MEDIO_PAGO PRIMARY KEY (id_mpago);
ALTER TABLE SALUD ADD CONSTRAINT PK_SALUD PRIMARY KEY (id_salud);
ALTER TABLE AFP ADD CONSTRAINT PK_AFP PRIMARY KEY (id_afp);
ALTER TABLE COMUNA ADD CONSTRAINT PK_COMUNA PRIMARY KEY (id_comuna);
ALTER TABLE EMPLEADO ADD CONSTRAINT PK_EMPLEADO PRIMARY KEY (id_empleado);
ALTER TABLE PROVEEDOR ADD CONSTRAINT PK_PROVEEDOR PRIMARY KEY (id_proveedor);
ALTER TABLE ADMINISTRATIVO ADD CONSTRAINT PK_ADMINISTRATIVO PRIMARY KEY (id_empleado);
ALTER TABLE VENDEDOR ADD CONSTRAINT PK_VENDEDOR PRIMARY KEY (id_empleado);
ALTER TABLE VENTA ADD CONSTRAINT PK_VENTA PRIMARY KEY (id_venta);
ALTER TABLE PRODUCTO ADD CONSTRAINT PK_PRODUCTO PRIMARY KEY (id_producto);
ALTER TABLE DETALLE_VENTA ADD CONSTRAINT PK_DETALLE_VENTA PRIMARY KEY (cod_venta, cod_producto);

-- =============================================================================
-- SECCION 3: CREACIÓN DE CLAVES FORÁNEAS (FK) Y OTRAS RESTRICCIONES
-- =============================================================================

ALTER TABLE COMUNA ADD CONSTRAINT FK_COMUNA_REGION FOREIGN KEY (cod_region) REFERENCES REGION(id_region);

ALTER TABLE EMPLEADO ADD CONSTRAINT FK_EMPLEADO_SALUD FOREIGN KEY (cod_salud) REFERENCES SALUD(id_salud);
ALTER TABLE EMPLEADO ADD CONSTRAINT FK_EMPLEADO_AFP FOREIGN KEY (cod_afp) REFERENCES AFP(id_afp);
ALTER TABLE EMPLEADO ADD CONSTRAINT UN_EMPLEADO_RUT UNIQUE (rut_empleado);
ALTER TABLE EMPLEADO ADD CONSTRAINT CK_EMPLEADO_ACTIVO CHECK (activo IN ('S', 'N'));

ALTER TABLE PROVEEDOR ADD CONSTRAINT FK_PROVEEDOR_COMUNA FOREIGN KEY (cod_comuna) REFERENCES COMUNA(id_comuna);
ALTER TABLE PROVEEDOR ADD CONSTRAINT UN_PROVEEDOR_RUT UNIQUE (rut_proveedor);

ALTER TABLE ADMINISTRATIVO ADD CONSTRAINT FK_ADMIN_EMPLEADO FOREIGN KEY (id_empleado) REFERENCES EMPLEADO(id_empleado);

ALTER TABLE VENDEDOR ADD CONSTRAINT FK_VENDEDOR_EMPLEADO FOREIGN KEY (id_empleado) REFERENCES EMPLEADO(id_empleado);

ALTER TABLE VENTA ADD CONSTRAINT FK_VENTA_EMPLEADO FOREIGN KEY (cod_empleado) REFERENCES EMPLEADO(id_empleado);

ALTER TABLE VENTA ADD CONSTRAINT FK_VENTA_MEDIO_PAGO FOREIGN KEY (cod_mpago) REFERENCES MEDIO_PAGO(id_mpago);

ALTER TABLE PRODUCTO ADD CONSTRAINT FK_PRODUCTO_MARCA FOREIGN KEY (cod_marca) REFERENCES MARCA(id_marca);
ALTER TABLE PRODUCTO ADD CONSTRAINT FK_PRODUCTO_CATEGORIA FOREIGN KEY (cod_categoria) REFERENCES CATEGORIA(id_categoria);
ALTER TABLE PRODUCTO ADD CONSTRAINT FK_PRODUCTO_PROVEEDOR FOREIGN KEY (cod_proveedor) REFERENCES PROVEEDOR(id_proveedor);
ALTER TABLE PRODUCTO ADD CONSTRAINT CK_PRODUCTO_ACTIVO CHECK (activo IN ('S', 'N'));

ALTER TABLE DETALLE_VENTA ADD CONSTRAINT FK_DET_VENTA_VENTA FOREIGN KEY (cod_venta) REFERENCES VENTA(id_venta);
ALTER TABLE DETALLE_VENTA ADD CONSTRAINT FK_DET_VENTA_PRODUCTO FOREIGN KEY (cod_producto) REFERENCES PRODUCTO(id_producto);

-- ================================================================================
-- SECCION 4: REGLAS DE NEGOCIO ADICIONALES (Caso2)
-- ================================================================================

ALTER TABLE EMPLEADO ADD CONSTRAINT CK_EMPLEADO_SUELDO_MINIMO CHECK (sueldo_base >= 400000);
ALTER TABLE VENDEDOR ADD CONSTRAINT CK_VENDEDOR_COMISION_RANGO CHECK (comision_venta BETWEEN 0 AND 0.25);
ALTER TABLE PRODUCTO ADD CONSTRAINT CK_PRODUCTO_STOCK_MINIMO CHECK (stock_minimo >= 3);
ALTER TABLE PROVEEDOR ADD CONSTRAINT UN_PROVEEDOR_EMAIL UNIQUE (email);
ALTER TABLE MARCA ADD CONSTRAINT UN_MARCA_NOMBRE UNIQUE (nombre_marca);
ALTER TABLE DETALLE_VENTA ADD CONSTRAINT CK_DETALLE_VENTA_CANTIDAD CHECK (cantidad >= 1);

-- =============================================================================
-- SECCION 5: POBLAMIENTO DE TABLAS (Caso 3)
-- =============================================================================

-- Poblando SALUD
CREATE SEQUENCE SEQ_SALUD_ID START WITH 2050 INCREMENT BY 10;
INSERT INTO SALUD (id_salud, nom_salud) VALUES (SEQ_SALUD_ID.NEXTVAL, 'Fonasa');
INSERT INTO SALUD (id_salud, nom_salud) VALUES (SEQ_SALUD_ID.NEXTVAL, 'Isapre Colmena');
INSERT INTO SALUD (id_salud, nom_salud) VALUES (SEQ_SALUD_ID.NEXTVAL, 'Isapre Banmédica');
INSERT INTO SALUD (id_salud, nom_salud) VALUES (SEQ_SALUD_ID.NEXTVAL, 'Isapre Cruz Blanca');

-- Poblando AFP
INSERT INTO AFP (nom_afp) VALUES ('AFP Habitat');
INSERT INTO AFP (nom_afp) VALUES ('AFP Cuprum');
INSERT INTO AFP (nom_afp) VALUES ('AFP Provida');
INSERT INTO AFP (nom_afp) VALUES ('AFP PlanVital');

-- Poblando EMPLEADO
INSERT INTO EMPLEADO (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno, fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_salud, cod_afp) VALUES (750, '11111111-1', 'Marcela', 'González', 'Pérez', TO_DATE('15-03-2022', 'DD-MM-YYYY'), 950000, 80000, 'S', 'Administrativo', 2050, 210);
INSERT INTO EMPLEADO (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno, fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_salud, cod_afp) VALUES (753, '22222222-2', 'José', 'Muñoz', 'Ramirez', TO_DATE('10-07-2021', 'DD-MM-YYYY'), 900000, 75000, 'S', 'Administrativo', 2060, 216);
INSERT INTO EMPLEADO (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno, fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_salud, cod_afp) VALUES (756, '33333333-3', 'Verónica', 'Soto', 'Alarcón', TO_DATE('05-01-2020', 'DD-MM-YYYY'), 880000, 70000, 'S', 'Vendedor', 2060, 228);
INSERT INTO EMPLEADO (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno, fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_salud, cod_afp) VALUES (759, '44444444-4', 'Luis', 'Reyes', 'Fuentes', TO_DATE('01-04-2023', 'DD-MM-YYYY'), 560000, NULL, 'S', 'Vendedor', 2070, 228);
INSERT INTO EMPLEADO (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno, fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_salud, cod_afp) VALUES (762, '55555555-5', 'Claudia', 'Fernández', 'Lagos', TO_DATE('15-04-2023', 'DD-MM-YYYY'), 600000, NULL, 'S', 'Vendedor', 2070, 216);
INSERT INTO EMPLEADO (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno, fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_salud, cod_afp) VALUES (765, '66666666-6', 'Carlos', 'Navarro', 'Vega', TO_DATE('01-05-2023', 'DD-MM-YYYY'), 610000, NULL, 'S', 'Administrativo', 2060, 210);
INSERT INTO EMPLEADO (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno, fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_salud, cod_afp) VALUES (768, '77777777-7', 'Javiera', 'Pino', 'Rojas', TO_DATE('10-05-2023', 'DD-MM-YYYY'), 650000, NULL, 'S', 'Administrativo', 2050, 210);
INSERT INTO EMPLEADO (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno, fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_salud, cod_afp) VALUES (771, '88888888-8', 'Diego', 'Mella', 'Contreras', TO_DATE('12-05-2023', 'DD-MM-YYYY'), 620000, NULL, 'S', 'Vendedor', 2060, 216);
INSERT INTO EMPLEADO (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno, fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_salud, cod_afp) VALUES (774, '99999999-9', 'Fernanda', 'Salas', 'Herrera', TO_DATE('18-05-2023', 'DD-MM-YYYY'), 570000, NULL, 'S', 'Vendedor', 2070, 228);
INSERT INTO EMPLEADO (id_empleado, rut_empleado, nombre_empleado, apellido_paterno, apellido_materno, fecha_contratacion, sueldo_base, bono_jefatura, activo, tipo_empleado, cod_salud, cod_afp) VALUES (777, '10101010-0', 'Tomás', 'Vidal', 'Espinoza', TO_DATE('01-06-2023', 'DD-MM-YYYY'), 530000, NULL, 'S', 'Vendedor', 2050, 222);

-- Poblando MEDIO_PAGO
INSERT INTO MEDIO_PAGO (id_mpago, nombre_mpago) VALUES (11, 'Efectivo');
INSERT INTO MEDIO_PAGO (id_mpago, nombre_mpago) VALUES (12, 'Tarjeta Débito');
INSERT INTO MEDIO_PAGO (id_mpago, nombre_mpago) VALUES (13, 'Tarjeta Crédito');
INSERT INTO MEDIO_PAGO (id_mpago, nombre_mpago) VALUES (14, 'Cheque');

-- Poblando VENDEDOR y ADMINISTRATIVO a partir de EMPLEADO
INSERT INTO VENDEDOR (id_empleado, comision_venta)
SELECT id_empleado, 0.20
FROM EMPLEADO
WHERE tipo_empleado = 'Vendedor';

INSERT INTO ADMINISTRATIVO (id_empleado)
SELECT id_empleado
FROM EMPLEADO
WHERE tipo_empleado = 'Administrativo'; 

-- Poblando tablas maestras para PRODUCTO (Marcas, Categorías, Proveedor)
INSERT INTO MARCA (id_marca, nombre_marca) VALUES (10, 'Soprole');
INSERT INTO MARCA (id_marca, nombre_marca) VALUES (11, 'Nestlé');
INSERT INTO MARCA (id_marca, nombre_marca) VALUES (12, 'Carozzi');
INSERT INTO CATEGORIA (id_categoria, nombre_categoria) VALUES (1, 'Lácteos');
INSERT INTO CATEGORIA (id_categoria, nombre_categoria) VALUES (2, 'Abarrotes');
INSERT INTO CATEGORIA (id_categoria, nombre_categoria) VALUES (3, 'Bebestibles');
INSERT INTO REGION (id_region, nom_region) VALUES (13, 'Metropolitana');
INSERT INTO COMUNA (id_comuna, nom_comuna, cod_region) VALUES (131, 'Santiago', 13);
INSERT INTO PROVEEDOR (id_proveedor, nombre_proveedor, rut_proveedor, telefono, email, direccion, cod_comuna) VALUES (101, 'Distribuidora Central', '76123456-7', '225554433', 'contacto@distcentral.cl', 'Av. Siempre Viva 742', 131);

-- Poblando PRODUCTO
INSERT INTO PRODUCTO (id_producto, nombre_producto, precio_unitario, origen_nacional, stock_minimo, activo, cod_marca, cod_categoria, cod_proveedor) VALUES (1001, 'Leche Entera 1L', 950, 'S', 20, 'S', 10, 1, 101);
INSERT INTO PRODUCTO (id_producto, nombre_producto, precio_unitario, origen_nacional, stock_minimo, activo, cod_marca, cod_categoria, cod_proveedor) VALUES (1002, 'Nescafé Fina Selección 170g', 4500, 'N', 10, 'S', 11, 2, 101);
INSERT INTO PRODUCTO (id_producto, nombre_producto, precio_unitario, origen_nacional, stock_minimo, activo, cod_marca, cod_categoria, cod_proveedor) VALUES (1003, 'Spaghetti N°5 Carozzi 400g', 890, 'S', 30, 'S', 12, 2, 101);
INSERT INTO PRODUCTO (id_producto, nombre_producto, precio_unitario, origen_nacional, stock_minimo, activo, cod_marca, cod_categoria, cod_proveedor) VALUES (1004, 'Yogurt Batido Frutilla 125g', 350, 'S', 50, 'S', 10, 1, 101);
INSERT INTO PRODUCTO (id_producto, nombre_producto, precio_unitario, origen_nacional, stock_minimo, activo, cod_marca, cod_categoria, cod_proveedor) VALUES (1005, 'Néctar Naranja Nestlé 1.5L', 1200, 'S', 15, 'S', 11, 3, 101);
INSERT INTO PRODUCTO (id_producto, nombre_producto, precio_unitario, origen_nacional, stock_minimo, activo, cod_marca, cod_categoria, cod_proveedor) VALUES (1006, 'Arroz Grado 1 Carozzi 1kg', 1500, 'S', 25, 'N', 12, 2, 101);

-- Poblando VENTA
INSERT INTO VENTA (fecha_venta, total_venta, cod_mpago, cod_empleado) VALUES (TO_DATE('12-05-2023', 'DD-MM-YYYY'), 225990, 12, 771);
INSERT INTO VENTA (fecha_venta, total_venta, cod_mpago, cod_empleado) VALUES (TO_DATE('23-10-2023', 'DD-MM-YYYY'), 524990, 13, 777);
INSERT INTO VENTA (fecha_venta, total_venta, cod_mpago, cod_empleado) VALUES (TO_DATE('17-02-2023', 'DD-MM-YYYY'), 466990, 11, 759);

-- Poblando DETALLE_VENTA
INSERT INTO DETALLE_VENTA (cod_venta, cod_producto, cantidad) VALUES (5050, 1001, 6);
INSERT INTO DETALLE_VENTA (cod_venta, cod_producto, cantidad) VALUES (5050, 1004, 12);
INSERT INTO DETALLE_VENTA (cod_venta, cod_producto, cantidad) VALUES (5050, 1003, 4);
INSERT INTO DETALLE_VENTA (cod_venta, cod_producto, cantidad) VALUES (5053, 1002, 2);
INSERT INTO DETALLE_VENTA (cod_venta, cod_producto, cantidad) VALUES (5053, 1006, 5);

-- Confirmar todas las transacciones
COMMIT;

-- =============================================================================
-- SECCION 6: INFORMES
-- =============================================================================

-- Informe 1

SELECT
    id_empleado AS "IDENTIFICADOR",
    nombre_empleado || ' ' || apellido_paterno || ' ' || apellido_materno AS "NOMBRE COMPLETO",
    sueldo_base AS "SALARIO",
    bono_jefatura AS "BONIFICACION",
    sueldo_base + bono_jefatura AS "SALARIO SIMULADO"
FROM
    EMPLEADO
WHERE
    activo = 'S' AND bono_jefatura IS NOT NULL
ORDER BY
    "SALARIO SIMULADO" DESC, apellido_paterno DESC;
    
    
    -- Informe 2
    
    
SELECT
    nombre_empleado || ' ' || apellido_paterno || ' ' || apellido_materno AS "EMPLEADO",
    sueldo_base AS "SUELDO",
    ROUND(sueldo_base * 0.08) AS "POSIBLE AUMENTO",
    ROUND(sueldo_base + (sueldo_base * 0.08)) AS "SUELDO SIMULADO"
FROM
    EMPLEADO
WHERE
    sueldo_base BETWEEN 550000 AND 800000
ORDER BY
    sueldo_base ASC;