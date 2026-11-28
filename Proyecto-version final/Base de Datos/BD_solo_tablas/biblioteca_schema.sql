-- ============================================================
-- SISTEMA DE CONTROL E INVENTARIO BIBLIOTECARIO
-- Script de creacion de tablas - Sin datos
-- UAJMS 2026
-- ============================================================

-- Tabla: personas
CREATE TABLE personas (
    codper  SERIAL PRIMARY KEY,
    nombre  VARCHAR(60) NOT NULL,
    ap      VARCHAR(40),
    am      VARCHAR(40),
    genero  VARCHAR(1) NOT NULL,
    estado  INTEGER NOT NULL DEFAULT 1,
    tipoper VARCHAR(1) NOT NULL CHECK (tipoper IN ('A', 'P')),
    foto    VARCHAR(40),
    CONSTRAINT personas_genero_check CHECK (genero IN ('M', 'F'))
);

-- Tabla: datos
CREATE TABLE datos (
    ci     INTEGER PRIMARY KEY,
    codper INTEGER NOT NULL,
    CONSTRAINT datos_codper_fkey FOREIGN KEY (codper) REFERENCES personas(codper)
);

-- Tabla: telefonos
CREATE TABLE telefonos (
    codper INTEGER NOT NULL,
    numero VARCHAR(20) NOT NULL,
    CONSTRAINT telefonos_pkey PRIMARY KEY (codper, numero),
    CONSTRAINT telefonos_codper_fkey FOREIGN KEY (codper) REFERENCES personas(codper)
);

-- Tabla: usuarios
CREATE TABLE usuarios (
    login  VARCHAR(15) PRIMARY KEY,
    passwd VARCHAR(200) NOT NULL,
    estado INTEGER NOT NULL,
    codper INTEGER NOT NULL,
    CONSTRAINT usuarios_codper_fkey FOREIGN KEY (codper) REFERENCES personas(codper)
);

-- Tabla: roles
CREATE TABLE roles (
    codr   SERIAL PRIMARY KEY,
    nombre VARCHAR(40) NOT NULL,
    estado INTEGER NOT NULL DEFAULT 1
);

-- Tabla: rolusu
CREATE TABLE rolusu (
    codr  INTEGER NOT NULL,
    login VARCHAR(15) NOT NULL,
    CONSTRAINT rolusu_pkey PRIMARY KEY (codr, login),
    CONSTRAINT rolusu_codr_fkey  FOREIGN KEY (codr)  REFERENCES roles(codr),
    CONSTRAINT rolusu_login_fkey FOREIGN KEY (login) REFERENCES usuarios(login)
);

-- Tabla: menus
CREATE TABLE menus (
    codm   SERIAL PRIMARY KEY,
    nombre VARCHAR(40) NOT NULL,
    estado INTEGER NOT NULL DEFAULT 1
);

-- Tabla: rolme
CREATE TABLE rolme (
    codr INTEGER NOT NULL,
    codm INTEGER NOT NULL,
    CONSTRAINT rolme_pkey PRIMARY KEY (codr, codm),
    CONSTRAINT rolme_codr_fkey FOREIGN KEY (codr) REFERENCES roles(codr),
    CONSTRAINT rolme_codm_fkey FOREIGN KEY (codm) REFERENCES menus(codm)
);

-- Tabla: procesos
CREATE TABLE procesos (
    codp   SERIAL PRIMARY KEY,
    nombre VARCHAR(40) NOT NULL,
    enlace VARCHAR(60) NOT NULL,
    estado INTEGER NOT NULL DEFAULT 1
);

-- Tabla: mepro
CREATE TABLE mepro (
    codm INTEGER NOT NULL,
    codp INTEGER NOT NULL,
    CONSTRAINT mepro_pkey PRIMARY KEY (codm, codp),
    CONSTRAINT mepro_codm_fkey FOREIGN KEY (codm) REFERENCES menus(codm),
    CONSTRAINT mepro_codp_fkey FOREIGN KEY (codp) REFERENCES procesos(codp)
);

-- Tabla: areas
CREATE TABLE areas (
    coda        SERIAL PRIMARY KEY,
    nombre      VARCHAR(40) NOT NULL,
    estado      INTEGER NOT NULL DEFAULT 1,
    observacion VARCHAR(500)
);

-- Tabla: editoriales
CREATE TABLE editoriales (
    code   SERIAL PRIMARY KEY,
    nombre VARCHAR(40) NOT NULL,
    estado INTEGER NOT NULL DEFAULT 1
);

-- Tabla: autores
CREATE TABLE autores (
    coda   SERIAL PRIMARY KEY,
    nombre VARCHAR(60) NOT NULL,
    ap     VARCHAR(40),
    am     VARCHAR(40),
    genero VARCHAR(1),
    estado INTEGER NOT NULL DEFAULT 1
);

-- Tabla: textos
CREATE TABLE textos (
    codt    SERIAL PRIMARY KEY,
    titulo  VARCHAR(150) NOT NULL,
    resumen VARCHAR(1000),
    isbn    VARCHAR(20),
    edicion INTEGER,
    fechapub DATE,
    coda    INTEGER NOT NULL,
    code    INTEGER NOT NULL,
    estado  INTEGER NOT NULL DEFAULT 1,
    CONSTRAINT textos_coda_fkey FOREIGN KEY (coda) REFERENCES areas(coda),
    CONSTRAINT textos_code_fkey FOREIGN KEY (code) REFERENCES editoriales(code)
);

-- Tabla: escriben
CREATE TABLE escriben (
    coda INTEGER NOT NULL,
    codt INTEGER NOT NULL,
    CONSTRAINT escriben_pkey PRIMARY KEY (coda, codt),
    CONSTRAINT escriben_coda_fkey FOREIGN KEY (coda) REFERENCES autores(coda),
    CONSTRAINT escriben_codt_fkey FOREIGN KEY (codt) REFERENCES textos(codt)
);

-- Tabla: tipos
CREATE TABLE tipos (
    codtipo SERIAL PRIMARY KEY,
    nombre  VARCHAR(40) NOT NULL,
    estado  INTEGER NOT NULL DEFAULT 1,
    sw      INTEGER NOT NULL
);

-- Tabla: tipotex
CREATE TABLE tipotex (
    codt    INTEGER NOT NULL,
    codtipo INTEGER NOT NULL,
    docum   VARCHAR(200),
    CONSTRAINT tipotex_pkey PRIMARY KEY (codt, codtipo),
    CONSTRAINT tipotex_codt_fkey   FOREIGN KEY (codt)    REFERENCES textos(codt),
    CONSTRAINT tipotex_codtipo_fkey FOREIGN KEY (codtipo) REFERENCES tipos(codtipo)
);

-- Tabla: ejemplares
CREATE TABLE ejemplares (
    codinv    SERIAL PRIMARY KEY,
    disponible INTEGER NOT NULL,
    estado    INTEGER NOT NULL DEFAULT 1,
    codt      INTEGER NOT NULL,
    per_resp  VARCHAR(15) NOT NULL,
    per_anula VARCHAR(15),
    CONSTRAINT ejemplares_codt_fkey      FOREIGN KEY (codt)      REFERENCES textos(codt),
    CONSTRAINT ejemplares_per_resp_fkey  FOREIGN KEY (per_resp)  REFERENCES usuarios(login),
    CONSTRAINT ejemplares_per_anula_fkey FOREIGN KEY (per_anula) REFERENCES usuarios(login)
);

-- Tabla: mprestamo
CREATE TABLE mprestamo (
    codp     SERIAL PRIMARY KEY,
    fecha    DATE NOT NULL,
    fini     DATE NOT NULL,
    ffin     DATE NOT NULL,
    tipopres INTEGER NOT NULL,
    estado   INTEGER NOT NULL DEFAULT 1,
    ci       INTEGER NOT NULL,
    login    VARCHAR(15) NOT NULL,
    CONSTRAINT mprestamo_ci_fkey    FOREIGN KEY (ci)    REFERENCES datos(ci),
    CONSTRAINT mprestamo_login_fkey FOREIGN KEY (login) REFERENCES usuarios(login)
);

-- Tabla: dprestamo
CREATE TABLE dprestamo (
    codp   INTEGER NOT NULL,
    codinv INTEGER NOT NULL,
    estado INTEGER NOT NULL DEFAULT 1,
    CONSTRAINT dprestamo_pkey        PRIMARY KEY (codp, codinv),
    CONSTRAINT dprestamo_codp_fkey   FOREIGN KEY (codp)   REFERENCES mprestamo(codp),
    CONSTRAINT dprestamo_codinv_fkey FOREIGN KEY (codinv) REFERENCES ejemplares(codinv)
);

-- Tabla: mdevol
CREATE TABLE mdevol (
    codd  SERIAL PRIMARY KEY,
    fecha DATE NOT NULL,
    estado INTEGER NOT NULL DEFAULT 1,
    login VARCHAR(15) NOT NULL,
    codp  INTEGER NOT NULL,
    CONSTRAINT mdevol_login_fkey FOREIGN KEY (login) REFERENCES usuarios(login),
    CONSTRAINT mdevol_codp_fkey  FOREIGN KEY (codp)  REFERENCES mprestamo(codp)
);

-- Tabla: ddevol
CREATE TABLE ddevol (
    codd   INTEGER NOT NULL,
    codinv INTEGER NOT NULL,
    CONSTRAINT ddevol_pkey        PRIMARY KEY (codd, codinv),
    CONSTRAINT ddevol_codd_fkey   FOREIGN KEY (codd)   REFERENCES mdevol(codd),
    CONSTRAINT ddevol_codinv_fkey FOREIGN KEY (codinv) REFERENCES ejemplares(codinv)
);

-- Tabla: prestamos (vista/tabla adicional)
CREATE TABLE prestamos (
    codpre         SERIAL PRIMARY KEY,
    codinv         INTEGER NOT NULL,
    codper         INTEGER NOT NULL,
    fecha_prestamo DATE NOT NULL DEFAULT CURRENT_DATE,
    fecha_devolucion DATE NOT NULL,
    fecha_entrega  DATE,
    per_resp       VARCHAR(15) NOT NULL,
    per_entrega    VARCHAR(15),
    estado         INTEGER NOT NULL DEFAULT 1,
    CONSTRAINT prestamos_codinv_fkey      FOREIGN KEY (codinv)      REFERENCES ejemplares(codinv),
    CONSTRAINT prestamos_codper_fkey      FOREIGN KEY (codper)      REFERENCES personas(codper),
    CONSTRAINT prestamos_per_resp_fkey    FOREIGN KEY (per_resp)    REFERENCES usuarios(login),
    CONSTRAINT prestamos_per_entrega_fkey FOREIGN KEY (per_entrega) REFERENCES usuarios(login)
);

-- Tabla: usuario (tabla separada, sistema alterno)
CREATE TABLE usuario (
    id             SERIAL PRIMARY KEY,
    username       VARCHAR(20) NOT NULL,
    password       VARCHAR(200) NOT NULL,
    nombre_completo VARCHAR(60) NOT NULL,
    rol            VARCHAR(20) NOT NULL,
    enabled        BOOLEAN NOT NULL DEFAULT TRUE
);
