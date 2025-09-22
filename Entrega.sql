CREATE TABLE DIAGNOSTICO (
    cod_diagnostico NUMBER(3) PRIMARY KEY,
    nombre VARCHAR2(25) NOT NULL
);

CREATE TABLE METODO_PAGO (
    metodo_id NUMBER(4) PRIMARY KEY,
    nombre    VARCHAR2(25) NOT NULL,
    CONSTRAINT chk_metodo_pago_nombre
        CHECK (nombre IN ('EFECTIVO', 'TARJETA', 'TRANSFERENCIA'))
);

CREATE TABLE BANCO (
    cod_banco NUMBER(2) PRIMARY KEY,
    nombre    VARCHAR2(25) NOT NULL
);

CREATE TABLE REGION (
    region_id NUMBER(5) PRIMARY KEY,
    nombre    VARCHAR2(25) NOT NULL
);

CREATE TABLE CIUDAD (
    ciudad_id NUMBER(5) PRIMARY KEY,
    nombre    VARCHAR2(25),
    region_id NUMBER(5) NOT NULL,
    CONSTRAINT fk_ciudad_region
        FOREIGN KEY (region_id) REFERENCES REGION(region_id)
);

CREATE TABLE COMUNA (
    comuna_id NUMBER(5) GENERATED ALWAYS AS IDENTITY 
        (START WITH 1101 INCREMENT BY 1) PRIMARY KEY,
    nombre    VARCHAR2(25) NOT NULL,
    ciudad_id NUMBER(5) NOT NULL,
    region_id NUMBER(5) NOT NULL,
    CONSTRAINT fk_comuna_ciudad
        FOREIGN KEY (ciudad_id) REFERENCES CIUDAD(ciudad_id),
    CONSTRAINT fk_comuna_region
        FOREIGN KEY (region_id) REFERENCES REGION(region_id)
);

CREATE TABLE PACIENTE (
    rut_pac     VARCHAR2(25) PRIMARY KEY,
    dv_pac      CHAR(1) NOT NULL,
    pnombre     VARCHAR2(25) NOT NULL,
    snombre     VARCHAR2(25),
    papellido   VARCHAR2(25) NOT NULL,
    sapellido   VARCHAR2(25),
    edad        NUMBER,
    telefono    NUMBER(11) NOT NULL,
    calle       VARCHAR2(25) NOT NULL,
    numeracion  NUMBER(5) NOT NULL,
    comuna_id   NUMBER(5) NOT NULL,
    ciudad_id   NUMBER(5) NOT NULL,
    region_id   NUMBER(5) NOT NULL,
    CONSTRAINT fk_paciente_comuna
        FOREIGN KEY (comuna_id) REFERENCES COMUNA(comuna_id),
    CONSTRAINT fk_paciente_ciudad
        FOREIGN KEY (ciudad_id) REFERENCES CIUDAD(ciudad_id),
    CONSTRAINT fk_paciente_region
        FOREIGN KEY (region_id) REFERENCES REGION(region_id),
    CONSTRAINT chk_paciente_dv
        CHECK (REGEXP_LIKE(dv_pac, '^[0-9K]$'))
);

CREATE TABLE ESPECIALIDAD (
    esp_id NUMBER(5) GENERATED ALWAYS AS IDENTITY 
        (START WITH 1 INCREMENT BY 1) PRIMARY KEY,
    nombre VARCHAR2(25) NOT NULL
);

CREATE TABLE MEDICO (
    rut_med        NUMBER(8) PRIMARY KEY,
    dv_med         CHAR(1) NOT NULL,
    pnombre        VARCHAR2(25) NOT NULL,
    snombre        VARCHAR2(25),
    papellido      VARCHAR2(25) NOT NULL,
    sapellido      VARCHAR2(25),
    especialidad_id NUMBER(5) NOT NULL,
    CONSTRAINT fk_medico_especialidad
        FOREIGN KEY (especialidad_id) REFERENCES ESPECIALIDAD(esp_id),
    CONSTRAINT chk_medico_dv
        CHECK (REGEXP_LIKE(dv_med, '^[0-9K]$'))
);

CREATE TABLE DIGITADOR (
    id_digitador NUMBER(20) GENERATED ALWAYS AS IDENTITY
        (START WITH 1 INCREMENT BY 1) PRIMARY KEY,
    pnombre      VARCHAR2(25) NOT NULL,
    papellido    VARCHAR2(25) NOT NULL
);

CREATE TABLE TIPO_RECETA (
    id_tipo_receta NUMBER(3) GENERATED ALWAYS AS IDENTITY
        (START WITH 1 INCREMENT BY 1) PRIMARY KEY,
    nombre VARCHAR2(25) NOT NULL,
    CONSTRAINT chk_tipo_receta
        CHECK (nombre IN ('digital', 'magistral', 'retenida', 'general', 'veterinaria'))
);

CREATE TABLE PAGO (
    cod_boleta     NUMBER(6) PRIMARY KEY,
    id_receta      NUMBER(7) NOT NULL,
    fecha_pago     DATE NOT NULL,
    monto_total    NUMBER(10,2) NOT NULL,
    id_metodo_pago NUMBER(4) NOT NULL,
    id_banco       NUMBER(2) NOT NULL,
    CONSTRAINT fk_pago_metodo
        FOREIGN KEY (id_metodo_pago) REFERENCES METODO_PAGO(metodo_id),
    CONSTRAINT fk_pago_banco
        FOREIGN KEY (id_banco) REFERENCES BANCO(cod_banco),
    CONSTRAINT chk_pago_monto_total
        CHECK (monto_total >= 0)
);

CREATE TABLE TIPO_MEDICAMENTO (
    id_tipo_medicamento NUMBER(10) GENERATED ALWAYS AS IDENTITY 
        (START WITH 1 INCREMENT BY 1) PRIMARY KEY,
    tipo VARCHAR2(25) NOT NULL,
    CONSTRAINT chk_tipo_medicamento
        CHECK (tipo IN ('generico', 'marca'))
);

CREATE TABLE VIA_ADMINISTRA (
    via_administra_id NUMBER(5) GENERATED ALWAYS AS IDENTITY 
    (START WITH 1 INCREMENT BY 1) PRIMARY KEY,
    nombre    VARCHAR2(25) NOT NULL
);

CREATE TABLE MEDICAMENTO (
    cod_medicamento     NUMBER(7) PRIMARY KEY,
    nombre              VARCHAR2(25),
    id_tipo_medicamento NUMBER(10) NOT NULL,
    via_administra_id   NUMBER(5) NOT NULL,
    CONSTRAINT fk_medicamento_tipo
        FOREIGN KEY (id_tipo_medicamento) REFERENCES TIPO_MEDICAMENTO(id_tipo_medicamento),
    CONSTRAINT fk_medicamento_via
        FOREIGN KEY (via_administra_id) REFERENCES VIA_ADMINISTRA(via_administra_id)
);

CREATE TABLE DOSIS (
    id_medicamento NUMBER(7) NOT NULL,
    id_receta      NUMBER(7) NOT NULL,
    CONSTRAINT pk_dosis PRIMARY KEY (id_medicamento, id_receta),
    CONSTRAINT fk_dosis_medicamento
        FOREIGN KEY (id_medicamento) REFERENCES MEDICAMENTO(cod_medicamento),
    CONSTRAINT fk_dosis_receta
        FOREIGN KEY (id_receta) REFERENCES RECETA(cod_receta)
);

CREATE TABLE RECETA (
    cod_receta       NUMBER(7) PRIMARY KEY,
    observaciones    VARCHAR2(500),
    fecha_emision    DATE NOT NULL,
    fecha_vencimiento DATE NOT NULL,
    id_digitador     NUMBER       NOT NULL,
    pac_rut          VARCHAR2(25) NOT NULL,
    id_diagnostico   NUMBER(3)    NOT NULL,
    med_rut          NUMBER(8)    NOT NULL,
    id_tipo_receta   NUMBER(3)    NOT NULL,
    cod_boleta       NUMBER(6)    NOT NULL,
    CONSTRAINT fk_receta_digitador 
        FOREIGN KEY (id_digitador) REFERENCES DIGITADOR(id_digitador),
    CONSTRAINT fk_receta_paciente  
        FOREIGN KEY (pac_rut) REFERENCES PACIENTE(rut_pac),
    CONSTRAINT fk_receta_diagnostico 
        FOREIGN KEY (id_diagnostico) REFERENCES DIAGNOSTICO(cod_diagnostico),
    CONSTRAINT fk_receta_medico    
        FOREIGN KEY (med_rut) REFERENCES MEDICO(rut_med),
    CONSTRAINT fk_receta_tipo      
        FOREIGN KEY (id_tipo_receta) REFERENCES TIPO_RECETA(id_tipo_receta),
    CONSTRAINT fk_receta_pago      
        FOREIGN KEY (cod_boleta) REFERENCES PAGO(cod_boleta)
);

ALTER TABLE MEDICAMENTO
ADD precio_unitario NUMBER(10,2) NOT NULL;

ALTER TABLE MEDICAMENTO
ADD CONSTRAINT chk_precio_unitario
    CHECK (precio_unitario BETWEEN 1000 AND 2000000);

ALTER TABLE PACIENTE
DROP COLUMN edad;

ALTER TABLE PACIENTE
ADD fecha_nacimiento DATE NOT NULL;
