/*==============================================================*/
/* Creación de usuario si estás trabajando con BD Oracle Local  */
/* (Oracle XE)                                                  */
/*==============================================================*/
/*
ALTER SESSION SET "_ORACLE_SCRIPT"=TRUE;

CREATE USER PRY2204_S8 
IDENTIFIED BY "PRY202204.semana_8" 
DEFAULT TABLESPACE USERS
TEMPORARY TABLESPACE TEMP
QUOTA UNLIMITED ON USERS;

GRANT CREATE SESSION TO PRY2204_S8;
GRANT RESOURCE TO PRY2204_S8;
ALTER USER PRY2204_S8 DEFAULT ROLE RESOURCE;
*/
/*==============================================================*/
/* Creación de usuario si está trabajando con BD Oracle Cloud   */
/*==============================================================*/

CREATE USER PRY2204_S8 
IDENTIFIED BY "PRY2204.semana_8"
DEFAULT TABLESPACE DATA
TEMPORARY TABLESPACE TEMP
QUOTA UNLIMITED ON DATA;

GRANT CREATE SESSION TO PRY2204_S8;
GRANT RESOURCE TO PRY2204_S8;
ALTER USER PRY2204_S8 DEFAULT ROLE RESOURCE;

/*==============================================================*/
/* Borrado de Tablas                                            */
/*==============================================================*/
DROP TABLE DETALLE_VENTA CASCADE CONSTRAINTS PURGE;
DROP TABLE VENTA CASCADE CONSTRAINTS PURGE;
DROP TABLE VENDEDOR CASCADE CONSTRAINTS PURGE;
DROP TABLE ADMINISTRATIVO CASCADE CONSTRAINTS PURGE;
DROP TABLE EMPLEADO CASCADE CONSTRAINTS PURGE;
DROP TABLE PRODUCTO CASCADE CONSTRAINTS PURGE;
DROP TABLE PROVEEDOR CASCADE CONSTRAINTS PURGE;
DROP TABLE COMUNA CASCADE CONSTRAINTS PURGE;
DROP TABLE MEDIO_PAGO CASCADE CONSTRAINTS PURGE;
DROP TABLE AFP CASCADE CONSTRAINTS PURGE;
DROP TABLE SALUD CASCADE CONSTRAINTS PURGE;
DROP TABLE CATEGORIA CASCADE CONSTRAINTS PURGE;
DROP TABLE MARCA CASCADE CONSTRAINTS PURGE;
DROP TABLE REGION CASCADE CONSTRAINTS PURGE;
DROP SEQUENCE seq_salud;
DROP SEQUENCE seq_empleado;
DROP SEQUENCE seq_medio_pago;
DROP SEQUENCE seq_region;


/*==============================================================*/
/* Creación de Tablas                                           */
/*==============================================================*/

-- Creación de tablas sin dependencias externas
CREATE TABLE REGION (
    id_region   NUMBER(4)       NOT NULL,
    nom_region  VARCHAR2(255)   NOT NULL,
    CONSTRAINT REGION_PK PRIMARY KEY (id_region)
);

CREATE TABLE MARCA (
    id_marca        NUMBER(3)       NOT NULL,
    nombre_marca    VARCHAR2(25)    NOT NULL,
    CONSTRAINT MARCA_PK PRIMARY KEY (id_marca)
);

CREATE TABLE CATEGORIA (
    id_categoria        NUMBER(3)       NOT NULL,
    nombre_categoria    VARCHAR2(255)   NOT NULL,
    CONSTRAINT CATEGORIA_PK PRIMARY KEY (id_categoria)
);

CREATE TABLE SALUD (
    id_salud    NUMBER(4)       NOT NULL,
    nom_salud   VARCHAR2(40)    NOT NULL,
    CONSTRAINT SALUD_PK PRIMARY KEY (id_salud)
);

CREATE TABLE AFP (
    id_afp      NUMBER(5)       GENERATED AS IDENTITY (START WITH 210 INCREMENT BY 6) NOT NULL,
    nom_afp     VARCHAR2(255)   NOT NULL,
    CONSTRAINT AFP_PK PRIMARY KEY (id_afp)
);

CREATE TABLE MEDIO_PAGO (
    id_mpago        NUMBER(3)       NOT NULL,
    nombre_mpago    VARCHAR2(50)    NOT NULL,
    CONSTRAINT MEDIO_PAGO_PK PRIMARY KEY (id_mpago)
);

-- Creación de tablas con dependencias
CREATE TABLE COMUNA (
    id_comuna   NUMBER(4)       NOT NULL,
    nom_comuna  VARCHAR2(100)   NOT NULL,
    cod_region  NUMBER(4)       NOT NULL,
    CONSTRAINT COMUNA_PK PRIMARY KEY (id_comuna),
    CONSTRAINT COMUNA_FK_REGION FOREIGN KEY (cod_region) REFERENCES REGION(id_region)
);

CREATE TABLE PROVEEDOR (
    id_proveedor        NUMBER(5)       NOT NULL,
    nombre_proveedor    VARCHAR2(150)   NOT NULL,
    rut_proveedor       VARCHAR2(10)    NOT NULL,
    telefono            VARCHAR2(10),
    email               VARCHAR2(200),
    direccion           VARCHAR2(200),
    cod_comuna          NUMBER(4)       NOT NULL,
    CONSTRAINT PROVEEDOR_PK PRIMARY KEY (id_proveedor),
    CONSTRAINT PROVEEDOR_FK_COMUNA FOREIGN KEY (cod_comuna) REFERENCES COMUNA(id_comuna)
);

CREATE TABLE PRODUCTO (
    id_producto         NUMBER(4)       NOT NULL,
    nombre_producto     VARCHAR2(100)   NOT NULL,
    precio_unitario     NUMBER          NOT NULL,
    origen_nacional     CHAR(1),
    stock_minimo        NUMBER(3),
    activo              CHAR(1),
    cod_marca           NUMBER(3)       NOT NULL,
    cod_categoria       NUMBER(3)       NOT NULL,
    cod_proveedor       NUMBER(5)       NOT NULL,
    CONSTRAINT PRODUCTO_PK PRIMARY KEY (id_producto),
    CONSTRAINT PRODUCTO_FK_MARCA FOREIGN KEY (cod_marca) REFERENCES MARCA(id_marca),
    CONSTRAINT PRODUCTO_FK_CATEGORIA FOREIGN KEY (cod_categoria) REFERENCES CATEGORIA(id_categoria),
    CONSTRAINT PRODUCTO_FK_PROVEEDOR FOREIGN KEY (cod_proveedor) REFERENCES PROVEEDOR(id_proveedor)
);

CREATE TABLE EMPLEADO (
    id_empleado         NUMBER(4)       NOT NULL,
    rut_empleado        VARCHAR2(10)    NOT NULL,
    nombre_empleado     VARCHAR2(25)    NOT NULL,
    apellido_paterno    VARCHAR2(25)    NOT NULL,
    apellido_materno    VARCHAR2(25),
    fecha_contratacion  DATE,
    sueldo_base         NUMBER(10),
    bono_jefatura       NUMBER(10),
    activo              CHAR(1),
    tipo_empleado       VARCHAR2(25),
    cod_empleado        NUMBER(4),      -- Corresponde a la auto-referencia (jefe)
    cod_salud           NUMBER(4)       NOT NULL,
    cod_afp             NUMBER(5)       NOT NULL,
    CONSTRAINT EMPLEADO_PK PRIMARY KEY (id_empleado),
    CONSTRAINT EMPLEADO_FK_SALUD FOREIGN KEY (cod_salud) REFERENCES SALUD(id_salud),
    CONSTRAINT EMPLEADO_FK_AFP FOREIGN KEY (cod_afp) REFERENCES AFP(id_afp),
    CONSTRAINT EMPLEADO_FK_EMPLEADO FOREIGN KEY (cod_empleado) REFERENCES EMPLEADO(id_empleado)
);

CREATE TABLE ADMINISTRATIVO (
    id_empleado NUMBER(4) NOT NULL,
    CONSTRAINT ADMINISTRATIVO_PK PRIMARY KEY (id_empleado),
    CONSTRAINT ADMIN_FK_EMPLEADO FOREIGN KEY (id_empleado) REFERENCES EMPLEADO(id_empleado)
);

CREATE TABLE VENDEDOR (
    id_empleado     NUMBER(4)       NOT NULL,
    comision_venta  NUMBER(5,2),
    CONSTRAINT VENDEDOR_PK PRIMARY KEY (id_empleado),
    CONSTRAINT VENDEDOR_FK_EMPLEADO FOREIGN KEY (id_empleado) REFERENCES EMPLEADO(id_empleado)
);

CREATE TABLE VENTA (
    id_venta        NUMBER(4)   GENERATED AS IDENTITY (START WITH 5050 INCREMENT BY 3) NOT NULL,
    fecha_venta     DATE        NOT NULL,
    total_venta     NUMBER(10),
    cod_mpago       NUMBER(3)   NOT NULL,
    cod_empleado    NUMBER(4)   NOT NULL,
    CONSTRAINT VENTA_PK PRIMARY KEY (id_venta),
    CONSTRAINT VENTA_FK_MEDIO_PAGO FOREIGN KEY (cod_mpago) REFERENCES MEDIO_PAGO(id_mpago),
    CONSTRAINT VENTA_FK_EMPLEADO FOREIGN KEY (cod_empleado) REFERENCES EMPLEADO(id_empleado)
);

CREATE TABLE DETALLE_VENTA (
    cod_venta       NUMBER(4)   NOT NULL,
    cod_producto    NUMBER(4)   NOT NULL,
    cantidad        NUMBER(6)   NOT NULL,
    CONSTRAINT DETALLE_VENTA_PK PRIMARY KEY (cod_venta, cod_producto),
    CONSTRAINT DET_VENTA_FK_VENTA FOREIGN KEY (cod_venta) REFERENCES VENTA(id_venta),
    CONSTRAINT DET_VENTA_FK_PRODUCTO FOREIGN KEY (cod_producto) REFERENCES PRODUCTO(id_producto)
);

/*==============================================================*/
/* Alteracion de Tablas                                         */
/*==============================================================*/

-- Empleado debe tener un sueldo base >= 400.000
ALTER TABLE EMPLEADO
ADD CONSTRAINT CHK_SUELDO_EMPLEADO CHECK(sueldo_base >= 400000);

-- Comision entre 0 y 0.25
ALTER TABLE VENDEDOR
ADD CONSTRAINT CHK_COM_VENDEDOR CHECK(comision_venta >= 0 AND comision_venta <= 0.25);

-- Producto debe tener minimo 3 de stock
ALTER TABLE PRODUCTO
ADD CONSTRAINT CHK_STOCK_PRODUCTO CHECK(stock_minimo >= 3);

-- Proveedor debe tener email unico
ALTER TABLE PROVEEDOR
ADD CONSTRAINT CHK_UNQ_EMAIL UNIQUE(email);

-- Nombre de marca debe ser unico
ALTER TABLE MARCA
ADD CONSTRAINT CHK_UNQ_NOMBRE UNIQUE(nombre_marca);

-- Detalle de venta debe tener cantidad >= 1
ALTER TABLE DETALLE_VENTA
ADD CONSTRAINT CHK_CANTIDAD_VENTA CHECK(cantidad >=1);

/*==============================================================*/
/* Poblamiento de modelo                                        */
/*==============================================================*/

-- Poblar tabla SALUD
CREATE SEQUENCE seq_salud START WITH 2050 INCREMENT BY 10;
INSERT INTO SALUD (id_salud, nom_salud) VALUES (seq_salud.NEXTVAL, 'Fonasa');
INSERT INTO SALUD (id_salud, nom_salud) VALUES (seq_salud.NEXTVAL, 'Isapre Colmena');
INSERT INTO SALUD (id_salud, nom_salud) VALUES (seq_salud.NEXTVAL, 'Isapre Banmédica');
INSERT INTO SALUD (id_salud, nom_salud) VALUES (seq_salud.NEXTVAL, 'Isapre Cruz Blanca');

-- poblar tabla AFP
INSERT INTO AFP (nom_afp) VALUES ('AFP Habitat');
INSERT INTO AFP (nom_afp) VALUES ('AFP Cuprum');
INSERT INTO AFP (nom_afp) VALUES ('AFP Provida');
INSERT INTO AFP (nom_afp) VALUES ('AFP PlanVital');

-- poblar tabla MEDIO_PAGO
CREATE SEQUENCE seq_medio_pago START WITH 11 INCREMENT BY 1;
INSERT INTO MEDIO_PAGO (id_mpago, nombre_mpago) VALUES (seq_medio_pago.NEXTVAL, 'Efectivo');
INSERT INTO MEDIO_PAGO (id_mpago, nombre_mpago) VALUES (seq_medio_pago.NEXTVAL, 'Tarjeta Débito');
INSERT INTO MEDIO_PAGO (id_mpago, nombre_mpago) VALUES (seq_medio_pago.NEXTVAL, 'Tarjeta Crédito');
INSERT INTO MEDIO_PAGO (id_mpago, nombre_mpago) VALUES (seq_medio_pago.NEXTVAL, 'Cheque');


-- poblar tabla REGION
CREATE SEQUENCE seq_region START WITH 1 INCREMENT BY 1;
INSERT INTO REGION (id_region, nom_region) VALUES (seq_region.NEXTVAL, 'Región Metropolitana');
INSERT INTO REGION (id_region, nom_region) VALUES (seq_region.NEXTVAL, 'Valparaíso');
INSERT INTO REGION (id_region, nom_region) VALUES (seq_region.NEXTVAL, 'Biobío');
INSERT INTO REGION (id_region, nom_region) VALUES (seq_region.NEXTVAL, 'Los Lagos');


-- Poblar tabla EMPLEADO
CREATE SEQUENCE seq_empleado START WITH 750 INCREMENT BY 3;
INSERT INTO EMPLEADO VALUES (seq_empleado.NEXTVAL, '11111111-1', 'Marcela', 'González', 'Pérez', TO_DATE('15-03-2022', 'DD-MM-YYYY'), 950000, 80000, 'S', 'Administrativo', NULL, 2050, 210);
INSERT INTO EMPLEADO VALUES (seq_empleado.NEXTVAL, '22222222-2', 'José', 'Muñoz', 'Ramirez', TO_DATE('10-07-2021', 'DD-MM-YYYY'), 900000, 75000, 'S', 'Administrativo', NULL, 2060, 216);
INSERT INTO EMPLEADO VALUES (seq_empleado.NEXTVAL, '33333333-3', 'Verónica', 'Soto', 'Alarcón', TO_DATE('05-01-2020', 'DD-MM-YYYY'), 880000, 70000, 'S', 'Vendedor', NULL, 2060, 216);
INSERT INTO EMPLEADO VALUES (seq_empleado.NEXTVAL, '44444444-4', 'Luis', 'Reyes', 'Fuentes', TO_DATE('01-04-2023', 'DD-MM-YYYY'), 560000, NULL, 'S', 'Vendedor', 750, 2070, 216);
INSERT INTO EMPLEADO VALUES (seq_empleado.NEXTVAL, '55555555-5', 'Claudia', 'Fernández', 'Lagos', TO_DATE('15-04-2023', 'DD-MM-YYYY'), 600000, NULL, 'S', 'Vendedor', 753, 2070, 216);
INSERT INTO EMPLEADO VALUES (seq_empleado.NEXTVAL, '66666666-6', 'Carlos', 'Navarro', 'Vega', TO_DATE('01-05-2023', 'DD-MM-YYYY'), 610000, NULL, 'S', 'Administrativo', 753, 2060, 210);
INSERT INTO EMPLEADO VALUES (seq_empleado.NEXTVAL, '77777777-7', 'Javiera', 'Pino', 'Rojas', TO_DATE('10-05-2023', 'DD-MM-YYYY'), 650000, NULL, 'S', 'Administrativo', 750, 2050, 210);
INSERT INTO EMPLEADO VALUES (seq_empleado.NEXTVAL, '88888888-8', 'Diego', 'Mella', 'Contreras', TO_DATE('12-05-2023', 'DD-MM-YYYY'), 620000, NULL, 'S', 'Vendedor', 750, 2070, 216);
INSERT INTO EMPLEADO VALUES (seq_empleado.NEXTVAL, '99999999-9', 'Fernanda', 'Salas', 'Herrera', TO_DATE('18-05-2023', 'DD-MM-YYYY'), 570000, NULL, 'S', 'Vendedor', 753, 2070, 222);
INSERT INTO EMPLEADO VALUES (seq_empleado.NEXTVAL, '10101010-0', 'Tomás', 'Vidal', 'Espinoza', TO_DATE('01-06-2023', 'DD-MM-YYYY'), 530000, NULL, 'S', 'Vendedor', NULL, 2050, 222);

-- Poblar tabla ADMINISTRATIVO (Basado en los empleados ya insertados)
INSERT INTO ADMINISTRATIVO (id_empleado) VALUES (750);
INSERT INTO ADMINISTRATIVO (id_empleado) VALUES (753);
INSERT INTO ADMINISTRATIVO (id_empleado) VALUES (765);
INSERT INTO ADMINISTRATIVO (id_empleado) VALUES (768);

-- Poblar tabla VENDEDOR (Basado en los empleados ya insertados)
INSERT INTO VENDEDOR (id_empleado, comision_venta) VALUES (756, 0.15);
INSERT INTO VENDEDOR (id_empleado, comision_venta) VALUES (759, 0.10);
INSERT INTO VENDEDOR (id_empleado, comision_venta) VALUES (762, 0.12);
INSERT INTO VENDEDOR (id_empleado, comision_venta) VALUES (771, 0.10);
INSERT INTO VENDEDOR (id_empleado, comision_venta) VALUES (774, 0.11);
INSERT INTO VENDEDOR (id_empleado, comision_venta) VALUES (777, 0.13);

-- Poblar tabla VENTA
INSERT INTO VENTA (fecha_venta, total_venta, cod_mpago, cod_empleado) VALUES (TO_DATE('12-05-2023', 'DD-MM-YYYY'), 225990, 12, 771);
INSERT INTO VENTA (fecha_venta, total_venta, cod_mpago, cod_empleado) VALUES (TO_DATE('23-10-2023', 'DD-MM-YYYY'), 524990, 13, 777);
INSERT INTO VENTA (fecha_venta, total_venta, cod_mpago, cod_empleado) VALUES (TO_DATE('17-02-2023', 'DD-MM-YYYY'), 466990, 11, 759);


/*==============================================================*/
/* Recuperación de Datos                                        */
/*==============================================================*/

-- Informe 1
SELECT 
    e.id_empleado "IDENTIFICADOR",
    (e.nombre_empleado || ' ' || e.apellido_materno || ' ' || e.apellido_materno) AS "NOMBRE COMPLETO",
    e.sueldo_base "SALARIO",
    e.bono_jefatura "BONIFICACION",
    (e.sueldo_base + e.bono_jefatura) "SALARIO SIMULADO"
FROM EMPLEADO e 
WHERE 
    activo = 'S'
    AND bono_jefatura IS NOT NULL
ORDER BY
    "SALARIO SIMULADO" DESC,
    e.apellido_paterno DESC;

-- Informe 2
SELECT 
    (e.nombre_empleado || ' ' || e.apellido_materno || ' ' || e.apellido_materno) AS "EMPLEADO",
    e.sueldo_base "SUELDO",
    e.sueldo_base*0.08 "POSIBLE AUMENTO",
    e.sueldo_base*1.08 "SALARIO SIMULADO"
FROM EMPLEADO e 
WHERE 
    e.sueldo_base >= 55000 AND e.sueldo_base <= 800000
ORDER BY "SUELDO" ASC;

