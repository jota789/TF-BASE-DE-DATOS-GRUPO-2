IF DB_ID(N'AgroScanTF') IS NULL
BEGIN
    CREATE DATABASE AgroScanTF;
END
GO

USE AgroScanTF;
GO

SET NOCOUNT ON;
GO

/* =========================================================
   1. CATALOGOS BASE Y AUDITORIA
   ========================================================= */
CREATE TABLE Departamento (
    DEP_Id INT IDENTITY(1,1) NOT NULL,
    DEP_Nombre VARCHAR(60) NOT NULL,
    CONSTRAINT PK_Departamento PRIMARY KEY (DEP_Id),
    CONSTRAINT UQ_Departamento_Nombre UNIQUE (DEP_Nombre)
);

CREATE TABLE Rol (
    ROL_Id INT IDENTITY(1,1) NOT NULL,
    ROL_Nombre VARCHAR(40) NOT NULL,
    ROL_Descripcion VARCHAR(200) NULL,
    CONSTRAINT PK_Rol PRIMARY KEY (ROL_Id),
    CONSTRAINT UQ_Rol_Nombre UNIQUE (ROL_Nombre)
);

CREATE TABLE TipoSuelo (
    TSU_Id INT IDENTITY(1,1) NOT NULL,
    TSU_Nombre VARCHAR(60) NOT NULL,
    TSU_PHPromedio DECIMAL(3,1) NULL,
    TSU_Descripcion VARCHAR(200) NULL,
    CONSTRAINT PK_TipoSuelo PRIMARY KEY (TSU_Id),
    CONSTRAINT UQ_TipoSuelo_Nombre UNIQUE (TSU_Nombre)
);

CREATE TABLE CategoriaCultivo (
    CAT_Id INT IDENTITY(1,1) NOT NULL,
    CAT_Nombre VARCHAR(60) NOT NULL,
    CAT_Descripcion VARCHAR(200) NULL,
    CONSTRAINT PK_CategoriaCultivo PRIMARY KEY (CAT_Id),
    CONSTRAINT UQ_CategoriaCultivo_Nombre UNIQUE (CAT_Nombre)
);

CREATE TABLE Plaga (
    PLA_Id INT IDENTITY(1,1) NOT NULL,
    PLA_NombreComun VARCHAR(100) NOT NULL,
    PLA_NombreCientifico VARCHAR(150) NULL,
    PLA_Descripcion VARCHAR(300) NULL,
    PLA_Sintomas VARCHAR(300) NULL,
    CONSTRAINT PK_Plaga PRIMARY KEY (PLA_Id),
    CONSTRAINT UQ_Plaga_NombreComun UNIQUE (PLA_NombreComun)
);

CREATE TABLE Tratamiento (
    TRA_Id INT IDENTITY(1,1) NOT NULL,
    TRA_Nombre VARCHAR(120) NOT NULL,
    TRA_Tipo VARCHAR(50) NOT NULL,
    TRA_Descripcion VARCHAR(300) NULL,
    TRA_Indicaciones VARCHAR(300) NULL,
    CONSTRAINT PK_Tratamiento PRIMARY KEY (TRA_Id),
    CONSTRAINT UQ_Tratamiento_Nombre UNIQUE (TRA_Nombre)
);

CREATE TABLE InsumoAgricola (
    INS_Id INT IDENTITY(1,1) NOT NULL,
    INS_NombreComercial VARCHAR(100) NOT NULL,
    INS_IngredienteActivo VARCHAR(100) NOT NULL,
    INS_UnidadMedida VARCHAR(30) NOT NULL,
    INS_PrecioReferencial DECIMAL(8,2) NULL,
    CONSTRAINT PK_InsumoAgricola PRIMARY KEY (INS_Id),
    CONSTRAINT UQ_InsumoAgricola UNIQUE (INS_NombreComercial, INS_UnidadMedida)
);

CREATE TABLE AuditoriaDeteccion (
    AUD_Id INT IDENTITY(1,1) NOT NULL,
    DET_Id INT NOT NULL,
    AUD_Accion VARCHAR(20) NOT NULL,
    AUD_SeveridadAnterior VARCHAR(20) NULL,
    AUD_SeveridadNueva VARCHAR(20) NULL,
    AUD_UsuarioSistema VARCHAR(80) NOT NULL,
    AUD_FechaCambio DATETIME2(0) NOT NULL CONSTRAINT DF_AuditoriaDeteccion_FechaCambio DEFAULT SYSDATETIME(),
    CONSTRAINT PK_AuditoriaDeteccion PRIMARY KEY (AUD_Id)
);

/* =========================================================
   2. GEOGRAFIA, USUARIOS Y CULTIVOS
   ========================================================= */
CREATE TABLE Provincia (
    PRO_Id INT IDENTITY(1,1) NOT NULL,
    DEP_Id INT NOT NULL,
    PRO_Nombre VARCHAR(80) NOT NULL,
    CONSTRAINT PK_Provincia PRIMARY KEY (PRO_Id),
    CONSTRAINT UQ_Provincia_Nombre UNIQUE (DEP_Id, PRO_Nombre),
    CONSTRAINT FK_Provincia_Departamento FOREIGN KEY (DEP_Id) REFERENCES Departamento(DEP_Id)
);

CREATE TABLE Distrito (
    DIS_Id INT IDENTITY(1,1) NOT NULL,
    PRO_Id INT NOT NULL,
    DIS_Nombre VARCHAR(80) NOT NULL,
    CONSTRAINT PK_Distrito PRIMARY KEY (DIS_Id),
    CONSTRAINT UQ_Distrito_Nombre UNIQUE (PRO_Id, DIS_Nombre),
    CONSTRAINT FK_Distrito_Provincia FOREIGN KEY (PRO_Id) REFERENCES Provincia(PRO_Id)
);

CREATE TABLE Usuario (
    USU_Id INT IDENTITY(1,1) NOT NULL,
    ROL_Id INT NOT NULL,
    USU_Nombres VARCHAR(80) NOT NULL,
    USU_Apellidos VARCHAR(80) NOT NULL,
    USU_Correo VARCHAR(120) NOT NULL,
    USU_ClaveHash VARCHAR(255) NOT NULL,
    USU_Telefono VARCHAR(20) NULL,
    USU_FechaRegistro DATE NOT NULL CONSTRAINT DF_Usuario_FechaRegistro DEFAULT CAST(GETDATE() AS DATE),
    CONSTRAINT PK_Usuario PRIMARY KEY (USU_Id),
    CONSTRAINT UQ_Usuario_Correo UNIQUE (USU_Correo),
    CONSTRAINT FK_Usuario_Rol FOREIGN KEY (ROL_Id) REFERENCES Rol(ROL_Id)
);

CREATE TABLE Cultivo (
    CUL_Id INT IDENTITY(1,1) NOT NULL,
    CAT_Id INT NOT NULL,
    CUL_NombreComun VARCHAR(80) NOT NULL,
    CUL_NombreCientifico VARCHAR(120) NULL,
    CUL_Descripcion VARCHAR(250) NULL,
    CONSTRAINT PK_Cultivo PRIMARY KEY (CUL_Id),
    CONSTRAINT UQ_Cultivo_NombreComun UNIQUE (CUL_NombreComun),
    CONSTRAINT FK_Cultivo_CategoriaCultivo FOREIGN KEY (CAT_Id) REFERENCES CategoriaCultivo(CAT_Id)
);

/* =========================================================
   3. RELACIONES N:M, COMERCIOS, PARCELAS Y CLIMA
   ========================================================= */
CREATE TABLE CultivoPlaga (
    CUL_Id INT NOT NULL,
    PLA_Id INT NOT NULL,
    CPL_NivelRiesgo VARCHAR(20) NOT NULL,
    CONSTRAINT PK_CultivoPlaga PRIMARY KEY (CUL_Id, PLA_Id),
    CONSTRAINT FK_CultivoPlaga_Cultivo FOREIGN KEY (CUL_Id) REFERENCES Cultivo(CUL_Id),
    CONSTRAINT FK_CultivoPlaga_Plaga FOREIGN KEY (PLA_Id) REFERENCES Plaga(PLA_Id)
);

CREATE TABLE PlagaTratamiento (
    PLA_Id INT NOT NULL,
    TRA_Id INT NOT NULL,
    CONSTRAINT PK_PlagaTratamiento PRIMARY KEY (PLA_Id, TRA_Id),
    CONSTRAINT FK_PlagaTratamiento_Plaga FOREIGN KEY (PLA_Id) REFERENCES Plaga(PLA_Id),
    CONSTRAINT FK_PlagaTratamiento_Tratamiento FOREIGN KEY (TRA_Id) REFERENCES Tratamiento(TRA_Id)
);

CREATE TABLE TratamientoInsumo (
    TRA_Id INT NOT NULL,
    INS_Id INT NOT NULL,
    TRI_DosisPorHectarea VARCHAR(80) NOT NULL,
    CONSTRAINT PK_TratamientoInsumo PRIMARY KEY (TRA_Id, INS_Id),
    CONSTRAINT FK_TratamientoInsumo_Tratamiento FOREIGN KEY (TRA_Id) REFERENCES Tratamiento(TRA_Id),
    CONSTRAINT FK_TratamientoInsumo_InsumoAgricola FOREIGN KEY (INS_Id) REFERENCES InsumoAgricola(INS_Id)
);

CREATE TABLE ComercioAgricola (
    COM_Id INT IDENTITY(1,1) NOT NULL,
    DIS_Id INT NOT NULL,
    USU_Id INT NOT NULL,
    COM_RazonSocial VARCHAR(120) NOT NULL,
    COM_RUC VARCHAR(11) NOT NULL,
    COM_Direccion VARCHAR(150) NULL,
    CONSTRAINT PK_ComercioAgricola PRIMARY KEY (COM_Id),
    CONSTRAINT UQ_ComercioAgricola_RUC UNIQUE (COM_RUC),
    CONSTRAINT FK_ComercioAgricola_Distrito FOREIGN KEY (DIS_Id) REFERENCES Distrito(DIS_Id),
    CONSTRAINT FK_ComercioAgricola_Usuario FOREIGN KEY (USU_Id) REFERENCES Usuario(USU_Id)
);

CREATE TABLE StockComercio (
    COM_Id INT NOT NULL,
    INS_Id INT NOT NULL,
    STK_CantidadDisponible INT NOT NULL,
    STK_PrecioVenta DECIMAL(8,2) NOT NULL,
    CONSTRAINT PK_StockComercio PRIMARY KEY (COM_Id, INS_Id),
    CONSTRAINT FK_StockComercio_ComercioAgricola FOREIGN KEY (COM_Id) REFERENCES ComercioAgricola(COM_Id),
    CONSTRAINT FK_StockComercio_InsumoAgricola FOREIGN KEY (INS_Id) REFERENCES InsumoAgricola(INS_Id)
);

CREATE TABLE Parcela (
    PAR_Id INT IDENTITY(1,1) NOT NULL,
    USU_Id INT NOT NULL,
    DIS_Id INT NOT NULL,
    TSU_Id INT NOT NULL,
    PAR_Nombre VARCHAR(80) NOT NULL,
    PAR_Ubicacion VARCHAR(150) NULL,
    PAR_Area DECIMAL(10,2) NOT NULL,
    PAR_Latitud DECIMAL(9,6) NULL,
    PAR_Longitud DECIMAL(9,6) NULL,
    CONSTRAINT PK_Parcela PRIMARY KEY (PAR_Id),
    CONSTRAINT UQ_Parcela_Nombre UNIQUE (USU_Id, PAR_Nombre),
    CONSTRAINT FK_Parcela_Usuario FOREIGN KEY (USU_Id) REFERENCES Usuario(USU_Id),
    CONSTRAINT FK_Parcela_Distrito FOREIGN KEY (DIS_Id) REFERENCES Distrito(DIS_Id),
    CONSTRAINT FK_Parcela_TipoSuelo FOREIGN KEY (TSU_Id) REFERENCES TipoSuelo(TSU_Id)
);

CREATE TABLE RegistroClimatico (
    CLI_Id INT IDENTITY(1,1) NOT NULL,
    PAR_Id INT NOT NULL,
    CLI_FechaHora DATETIME2(0) NOT NULL,
    CLI_TemperaturaCelsius DECIMAL(4,1) NOT NULL,
    CLI_HumedadRelativa DECIMAL(5,2) NOT NULL,
    CONSTRAINT PK_RegistroClimatico PRIMARY KEY (CLI_Id),
    CONSTRAINT UQ_Clima_ParFecha UNIQUE (PAR_Id, CLI_FechaHora),
    CONSTRAINT FK_RegistroClimatico_Parcela FOREIGN KEY (PAR_Id) REFERENCES Parcela(PAR_Id)
);

CREATE TABLE VisitaTecnica (
    VIS_Id INT IDENTITY(1,1) NOT NULL,
    PAR_Id INT NOT NULL,
    USU_IdTecnico INT NOT NULL,
    VIS_Fecha DATE NOT NULL,
    VIS_DiagnosticoCampo VARCHAR(300) NULL,
    CONSTRAINT PK_VisitaTecnica PRIMARY KEY (VIS_Id),
    CONSTRAINT UQ_Visita UNIQUE (PAR_Id, USU_IdTecnico, VIS_Fecha),
    CONSTRAINT FK_VisitaTecnica_Parcela FOREIGN KEY (PAR_Id) REFERENCES Parcela(PAR_Id),
    CONSTRAINT FK_VisitaTecnica_Usuario FOREIGN KEY (USU_IdTecnico) REFERENCES Usuario(USU_Id)
);

/* =========================================================
   4. CAMPANAS, CAPTURAS, DETECCIONES, ALERTAS Y TRATAMIENTOS
   ========================================================= */
CREATE TABLE Campana (
    CAM_Id INT IDENTITY(1,1) NOT NULL,
    PAR_Id INT NOT NULL,
    CUL_Id INT NOT NULL,
    CAM_FechaInicio DATE NOT NULL,
    CAM_FechaFin DATE NULL,
    CAM_Estado VARCHAR(20) NOT NULL CONSTRAINT DF_Campana_Estado DEFAULT 'Activa',
    CONSTRAINT PK_Campana PRIMARY KEY (CAM_Id),
    CONSTRAINT UQ_Campana UNIQUE (PAR_Id, CUL_Id, CAM_FechaInicio),
    CONSTRAINT FK_Campana_Parcela FOREIGN KEY (PAR_Id) REFERENCES Parcela(PAR_Id),
    CONSTRAINT FK_Campana_Cultivo FOREIGN KEY (CUL_Id) REFERENCES Cultivo(CUL_Id)
);

CREATE TABLE Captura (
    CAP_Id INT IDENTITY(1,1) NOT NULL,
    CAM_Id INT NOT NULL,
    CAP_FechaHora DATETIME2(0) NOT NULL CONSTRAINT DF_Captura_FechaHora DEFAULT SYSDATETIME(),
    CAP_ImagenRuta VARCHAR(255) NOT NULL,
    CAP_Observacion VARCHAR(250) NULL,
    CONSTRAINT PK_Captura PRIMARY KEY (CAP_Id),
    CONSTRAINT FK_Captura_Campana FOREIGN KEY (CAM_Id) REFERENCES Campana(CAM_Id)
);

CREATE TABLE Deteccion (
    DET_Id INT IDENTITY(1,1) NOT NULL,
    CAP_Id INT NOT NULL,
    PLA_Id INT NOT NULL,
    DET_Severidad VARCHAR(20) NOT NULL,
    DET_Confianza DECIMAL(5,2) NOT NULL,
    DET_Fecha DATETIME2(0) NOT NULL CONSTRAINT DF_Deteccion_Fecha DEFAULT SYSDATETIME(),
    CONSTRAINT PK_Deteccion PRIMARY KEY (DET_Id),
    CONSTRAINT UQ_Deteccion_CapPla UNIQUE (CAP_Id, PLA_Id),
    CONSTRAINT FK_Deteccion_Captura FOREIGN KEY (CAP_Id) REFERENCES Captura(CAP_Id),
    CONSTRAINT FK_Deteccion_Plaga FOREIGN KEY (PLA_Id) REFERENCES Plaga(PLA_Id)
);

CREATE TABLE Alerta (
    ALE_Id INT IDENTITY(1,1) NOT NULL,
    DET_Id INT NOT NULL,
    USU_Id INT NOT NULL,
    ALE_Mensaje VARCHAR(250) NOT NULL,
    ALE_FechaHora DATETIME2(0) NOT NULL CONSTRAINT DF_Alerta_FechaHora DEFAULT SYSDATETIME(),
    ALE_Estado VARCHAR(20) NOT NULL CONSTRAINT DF_Alerta_Estado DEFAULT 'Pendiente',
    CONSTRAINT PK_Alerta PRIMARY KEY (ALE_Id),
    CONSTRAINT UQ_Alerta_DetUsu UNIQUE (DET_Id, USU_Id),
    CONSTRAINT FK_Alerta_Deteccion FOREIGN KEY (DET_Id) REFERENCES Deteccion(DET_Id),
    CONSTRAINT FK_Alerta_Usuario FOREIGN KEY (USU_Id) REFERENCES Usuario(USU_Id)
);

CREATE TABLE NotificacionHistorial (
    NOT_Id INT IDENTITY(1,1) NOT NULL,
    ALE_Id INT NOT NULL,
    NOT_Canal VARCHAR(30) NOT NULL,
    NOT_FechaEnvio DATETIME2(0) NOT NULL CONSTRAINT DF_NotificacionHistorial_FechaEnvio DEFAULT SYSDATETIME(),
    NOT_Entregado BIT NOT NULL CONSTRAINT DF_NotificacionHistorial_Entregado DEFAULT 0,
    CONSTRAINT PK_NotificacionHistorial PRIMARY KEY (NOT_Id),
    CONSTRAINT FK_NotificacionHistorial_Alerta FOREIGN KEY (ALE_Id) REFERENCES Alerta(ALE_Id)
);

CREATE TABLE Recomendacion (
    REC_Id INT IDENTITY(1,1) NOT NULL,
    DET_Id INT NOT NULL,
    TRA_Id INT NOT NULL,
    REC_Descripcion VARCHAR(300) NULL,
    REC_Fecha DATETIME2(0) NOT NULL CONSTRAINT DF_Recomendacion_Fecha DEFAULT SYSDATETIME(),
    REC_Prioridad VARCHAR(20) NOT NULL,
    CONSTRAINT PK_Recomendacion PRIMARY KEY (REC_Id),
    CONSTRAINT UQ_Recomendacion_DetTra UNIQUE (DET_Id, TRA_Id),
    CONSTRAINT FK_Recomendacion_Deteccion FOREIGN KEY (DET_Id) REFERENCES Deteccion(DET_Id),
    CONSTRAINT FK_Recomendacion_Tratamiento FOREIGN KEY (TRA_Id) REFERENCES Tratamiento(TRA_Id)
);

CREATE TABLE AplicacionTratamiento (
    APL_Id INT IDENTITY(1,1) NOT NULL,
    REC_Id INT NOT NULL,
    APL_FechaAplicacion DATE NOT NULL,
    APL_CostoTotal DECIMAL(10,2) NULL,
    APL_EfectividadObservada VARCHAR(30) NOT NULL CONSTRAINT DF_AplicacionTratamiento_Efectividad DEFAULT 'En evaluacion',
    CONSTRAINT PK_AplicacionTratamiento PRIMARY KEY (APL_Id),
    CONSTRAINT FK_AplicacionTratamiento_Recomendacion FOREIGN KEY (REC_Id) REFERENCES Recomendacion(REC_Id)
);

/* =========================================================
   5. INDICES
   ========================================================= */
CREATE NONCLUSTERED INDEX IX_Comercio_Distrito ON ComercioAgricola (DIS_Id ASC);
CREATE NONCLUSTERED INDEX IX_Parcela_Usuario ON Parcela (USU_Id ASC);
CREATE NONCLUSTERED INDEX IX_Parcela_Distrito ON Parcela (DIS_Id ASC);
CREATE NONCLUSTERED INDEX IX_Clima_Parcela ON RegistroClimatico (PAR_Id ASC, CLI_FechaHora ASC);
CREATE NONCLUSTERED INDEX IX_Visita_Parcela ON VisitaTecnica (PAR_Id ASC, VIS_Fecha ASC);
CREATE NONCLUSTERED INDEX IX_Campana_Parcela ON Campana (PAR_Id ASC, CAM_Estado ASC);
CREATE NONCLUSTERED INDEX IX_Captura_Campana ON Captura (CAM_Id ASC, CAP_FechaHora ASC);
CREATE NONCLUSTERED INDEX IX_Deteccion_Plaga ON Deteccion (PLA_Id ASC);
CREATE NONCLUSTERED INDEX IX_Alerta_Usuario ON Alerta (USU_Id ASC, ALE_Estado ASC);
CREATE NONCLUSTERED INDEX IX_Notificacion_Ale ON NotificacionHistorial (ALE_Id ASC);
CREATE NONCLUSTERED INDEX IX_Recomendacion_Tra ON Recomendacion (TRA_Id ASC);
GO

/* =========================================================
   6. CARGA INICIAL DE DATOS
   ========================================================= */

/* 6.1 Catalogos base */
IF NOT EXISTS (SELECT 1 FROM Rol WHERE ROL_Nombre = 'Agricultor')
INSERT INTO Rol (ROL_Nombre, ROL_Descripcion) VALUES
 ('Agricultor',  'Registra parcelas, campanas y capturas; recibe alertas y recomendaciones'),
 ('Agronomo',    'Tecnico de campo que realiza visitas y valida diagnosticos'),
 ('Comerciante', 'Titular de comercio agricola que publica stock de insumos');

IF NOT EXISTS (SELECT 1 FROM TipoSuelo WHERE TSU_Nombre = 'Franco Arcilloso')
INSERT INTO TipoSuelo (TSU_Nombre, TSU_PHPromedio, TSU_Descripcion) VALUES
 ('Franco Arcilloso', 6.5, 'Buena retencion de agua, drenaje moderado'),
 ('Franco Arenoso',   6.0, 'Drenaje rapido, baja retencion de agua'),
 ('Limoso',           6.8, 'Alta fertilidad, riesgo de compactacion');

IF NOT EXISTS (SELECT 1 FROM CategoriaCultivo WHERE CAT_Nombre = 'Tuberculos')
INSERT INTO CategoriaCultivo (CAT_Nombre, CAT_Descripcion) VALUES
 ('Tuberculos', 'Papa, camote, oca'),
 ('Cereales',   'Maiz, trigo, cebada'),
 ('Frutales',   'Palto, vid, mango'),
 ('Hortalizas', 'Tomate, cebolla, zanahoria');

/* 6.2 Geografia */
DECLARE @DepJunin INT, @DepLima INT, @DepCusco INT, @DepAyacucho INT;

SELECT @DepJunin = DEP_Id FROM Departamento WHERE DEP_Nombre = 'Junin';
IF @DepJunin IS NULL
BEGIN
    INSERT INTO Departamento (DEP_Nombre) VALUES ('Junin');
    SET @DepJunin = SCOPE_IDENTITY();
END

SELECT @DepLima = DEP_Id FROM Departamento WHERE DEP_Nombre = 'Lima';
IF @DepLima IS NULL
BEGIN
    INSERT INTO Departamento (DEP_Nombre) VALUES ('Lima');
    SET @DepLima = SCOPE_IDENTITY();
END

SELECT @DepCusco = DEP_Id FROM Departamento WHERE DEP_Nombre = 'Cusco';
IF @DepCusco IS NULL
BEGIN
    INSERT INTO Departamento (DEP_Nombre) VALUES ('Cusco');
    SET @DepCusco = SCOPE_IDENTITY();
END

SELECT @DepAyacucho = DEP_Id FROM Departamento WHERE DEP_Nombre = 'Ayacucho';
IF @DepAyacucho IS NULL
BEGIN
    INSERT INTO Departamento (DEP_Nombre) VALUES ('Ayacucho');
    SET @DepAyacucho = SCOPE_IDENTITY();
END

DECLARE @ProHuancayo INT, @ProLima INT, @ProCusco INT, @ProHuamanga INT;

SELECT @ProHuancayo = PRO_Id FROM Provincia WHERE PRO_Nombre = 'Huancayo' AND DEP_Id = @DepJunin;
IF @ProHuancayo IS NULL
BEGIN
    INSERT INTO Provincia (DEP_Id, PRO_Nombre) VALUES (@DepJunin, 'Huancayo');
    SET @ProHuancayo = SCOPE_IDENTITY();
END

SELECT @ProLima = PRO_Id FROM Provincia WHERE PRO_Nombre = 'Lima' AND DEP_Id = @DepLima;
IF @ProLima IS NULL
BEGIN
    INSERT INTO Provincia (DEP_Id, PRO_Nombre) VALUES (@DepLima, 'Lima');
    SET @ProLima = SCOPE_IDENTITY();
END

SELECT @ProCusco = PRO_Id FROM Provincia WHERE PRO_Nombre = 'Cusco' AND DEP_Id = @DepCusco;
IF @ProCusco IS NULL
BEGIN
    INSERT INTO Provincia (DEP_Id, PRO_Nombre) VALUES (@DepCusco, 'Cusco');
    SET @ProCusco = SCOPE_IDENTITY();
END

SELECT @ProHuamanga = PRO_Id FROM Provincia WHERE PRO_Nombre = 'Huamanga' AND DEP_Id = @DepAyacucho;
IF @ProHuamanga IS NULL
BEGIN
    INSERT INTO Provincia (DEP_Id, PRO_Nombre) VALUES (@DepAyacucho, 'Huamanga');
    SET @ProHuamanga = SCOPE_IDENTITY();
END

DECLARE @DisHuancayo INT, @DisElTambo INT, @DisLaMolina INT, @DisSMP INT, @DisWanchaq INT, @DisAyacucho INT;

SELECT @DisHuancayo = DIS_Id FROM Distrito WHERE DIS_Nombre = 'Huancayo' AND PRO_Id = @ProHuancayo;
IF @DisHuancayo IS NULL BEGIN INSERT INTO Distrito (PRO_Id, DIS_Nombre) VALUES (@ProHuancayo, 'Huancayo'); SET @DisHuancayo = SCOPE_IDENTITY(); END

SELECT @DisElTambo = DIS_Id FROM Distrito WHERE DIS_Nombre = 'El Tambo' AND PRO_Id = @ProHuancayo;
IF @DisElTambo IS NULL BEGIN INSERT INTO Distrito (PRO_Id, DIS_Nombre) VALUES (@ProHuancayo, 'El Tambo'); SET @DisElTambo = SCOPE_IDENTITY(); END

SELECT @DisLaMolina = DIS_Id FROM Distrito WHERE DIS_Nombre = 'La Molina' AND PRO_Id = @ProLima;
IF @DisLaMolina IS NULL BEGIN INSERT INTO Distrito (PRO_Id, DIS_Nombre) VALUES (@ProLima, 'La Molina'); SET @DisLaMolina = SCOPE_IDENTITY(); END

SELECT @DisSMP = DIS_Id FROM Distrito WHERE DIS_Nombre = 'San Martin de Porres' AND PRO_Id = @ProLima;
IF @DisSMP IS NULL BEGIN INSERT INTO Distrito (PRO_Id, DIS_Nombre) VALUES (@ProLima, 'San Martin de Porres'); SET @DisSMP = SCOPE_IDENTITY(); END

SELECT @DisWanchaq = DIS_Id FROM Distrito WHERE DIS_Nombre = 'Wanchaq' AND PRO_Id = @ProCusco;
IF @DisWanchaq IS NULL BEGIN INSERT INTO Distrito (PRO_Id, DIS_Nombre) VALUES (@ProCusco, 'Wanchaq'); SET @DisWanchaq = SCOPE_IDENTITY(); END

SELECT @DisAyacucho = DIS_Id FROM Distrito WHERE DIS_Nombre = 'Ayacucho' AND PRO_Id = @ProHuamanga;
IF @DisAyacucho IS NULL BEGIN INSERT INTO Distrito (PRO_Id, DIS_Nombre) VALUES (@ProHuamanga, 'Ayacucho'); SET @DisAyacucho = SCOPE_IDENTITY(); END

/* 6.3 Usuarios */
DECLARE @RolAgri INT = (SELECT ROL_Id FROM Rol WHERE ROL_Nombre = 'Agricultor');
DECLARE @RolAgro INT = (SELECT ROL_Id FROM Rol WHERE ROL_Nombre = 'Agronomo');
DECLARE @RolCome INT = (SELECT ROL_Id FROM Rol WHERE ROL_Nombre = 'Comerciante');

IF NOT EXISTS (SELECT 1 FROM Usuario WHERE USU_Correo = 'carlos.quispe@example.com')
INSERT INTO Usuario (ROL_Id, USU_Nombres, USU_Apellidos, USU_Correo, USU_ClaveHash, USU_Telefono) VALUES
 (@RolAgri, 'Carlos',  'Quispe Huaman',    'carlos.quispe@example.com',   'hash_demo_001', '987100001'),
 (@RolAgri, 'Rosa',    'Mamani Condori',   'rosa.mamani@example.com',     'hash_demo_002', '987100002'),
 (@RolAgri, 'Luis',    'Ccahuana Pariona', 'luis.ccahuana@example.com',   'hash_demo_003', '987100003'),
 (@RolAgro, 'Zoila',   'Paredes Rojas',    'zoila.paredes@example.com',   'hash_demo_004', '987100004'),
 (@RolAgro, 'Enrique', 'Salazar Meza',     'enrique.salazar@example.com', 'hash_demo_005', '987100005'),
 (@RolCome, 'Julia',   'Rivas Medina',     'julia.rivas@example.com',     'hash_demo_006', '987100006'),
 (@RolCome, 'Manuel',  'Yupanqui Ccori',   'manuel.yupanqui@example.com', 'hash_demo_007', '987100007');

DECLARE @UsuCarlos INT = (SELECT USU_Id FROM Usuario WHERE USU_Correo = 'carlos.quispe@example.com');
DECLARE @UsuRosa   INT = (SELECT USU_Id FROM Usuario WHERE USU_Correo = 'rosa.mamani@example.com');
DECLARE @UsuLuis   INT = (SELECT USU_Id FROM Usuario WHERE USU_Correo = 'luis.ccahuana@example.com');
DECLARE @UsuZoila  INT = (SELECT USU_Id FROM Usuario WHERE USU_Correo = 'zoila.paredes@example.com');
DECLARE @UsuEnri   INT = (SELECT USU_Id FROM Usuario WHERE USU_Correo = 'enrique.salazar@example.com');
DECLARE @UsuJulia  INT = (SELECT USU_Id FROM Usuario WHERE USU_Correo = 'julia.rivas@example.com');
DECLARE @UsuManuel INT = (SELECT USU_Id FROM Usuario WHERE USU_Correo = 'manuel.yupanqui@example.com');

/* 6.4 Cultivos, plagas y susceptibilidad */
DECLARE @CatTub INT = (SELECT CAT_Id FROM CategoriaCultivo WHERE CAT_Nombre = 'Tuberculos');
DECLARE @CatCer INT = (SELECT CAT_Id FROM CategoriaCultivo WHERE CAT_Nombre = 'Cereales');
DECLARE @CatFru INT = (SELECT CAT_Id FROM CategoriaCultivo WHERE CAT_Nombre = 'Frutales');
DECLARE @CatHor INT = (SELECT CAT_Id FROM CategoriaCultivo WHERE CAT_Nombre = 'Hortalizas');

IF NOT EXISTS (SELECT 1 FROM Cultivo WHERE CUL_NombreComun = 'Papa')
INSERT INTO Cultivo (CAT_Id, CUL_NombreComun, CUL_NombreCientifico, CUL_Descripcion) VALUES
 (@CatTub, 'Papa',          'Solanum tuberosum',   'Tuberculo andino de alta importancia alimentaria'),
 (@CatCer, 'Maiz amilaceo', 'Zea mays',            'Cereal de grano blando cultivado en la sierra'),
 (@CatFru, 'Palto',         'Persea americana',    'Frutal de exportacion'),
 (@CatHor, 'Tomate',        'Solanum lycopersicum','Hortaliza de fruto'),
 (@CatHor, 'Cebolla',       'Allium cepa',         'Hortaliza de bulbo');

IF NOT EXISTS (SELECT 1 FROM Plaga WHERE PLA_NombreComun = 'Rancha de la papa')
INSERT INTO Plaga (PLA_NombreComun, PLA_NombreCientifico, PLA_Descripcion, PLA_Sintomas) VALUES
 ('Rancha de la papa',   'Phytophthora infestans', 'Enfermedad fungica de rapida propagacion con clima humedo', 'Manchas oscuras acuosas en hojas y pudricion de tuberculos'),
 ('Gorgojo de los Andes','Premnotrypes spp.',      'Insecto que causa dano a tuberculos en campo y almacen',            'Perforaciones y galerias en tuberculos'),
 ('Gusano cogollero',    'Spodoptera frugiperda',  'Larva que se alimenta del cogollo',                         'Raspaduras y perforaciones en hojas jovenes'),
 ('Pulgon',              'Aphididae',              'Insecto chupador que debilita la planta',                   'Hojas enrolladas y melaza pegajosa'),
 ('Mosca blanca',        'Bemisia tabaci',         'Insecto vector de virus',                                   'Insectos blancos en el enves y amarillamiento'),
 ('Trips',               'Thrips tabaci',          'Insecto raspador de tejido foliar',                         'Manchas plateadas y deformacion de hojas'),
 ('Gusano de tierra',    'Agrotis ipsilon',        'Larva que corta plantulas al ras del suelo',                'Plantulas cortadas en la base');

DECLARE @CulPapa INT = (SELECT CUL_Id FROM Cultivo WHERE CUL_NombreComun = 'Papa');
DECLARE @CulMaiz INT = (SELECT CUL_Id FROM Cultivo WHERE CUL_NombreComun = 'Maiz amilaceo');
DECLARE @CulPalt INT = (SELECT CUL_Id FROM Cultivo WHERE CUL_NombreComun = 'Palto');
DECLARE @CulToma INT = (SELECT CUL_Id FROM Cultivo WHERE CUL_NombreComun = 'Tomate');
DECLARE @CulCebo INT = (SELECT CUL_Id FROM Cultivo WHERE CUL_NombreComun = 'Cebolla');

DECLARE @PlaRanc INT = (SELECT PLA_Id FROM Plaga WHERE PLA_NombreComun = 'Rancha de la papa');
DECLARE @PlaGorg INT = (SELECT PLA_Id FROM Plaga WHERE PLA_NombreComun = 'Gorgojo de los Andes');
DECLARE @PlaCogo INT = (SELECT PLA_Id FROM Plaga WHERE PLA_NombreComun = 'Gusano cogollero');
DECLARE @PlaPulg INT = (SELECT PLA_Id FROM Plaga WHERE PLA_NombreComun = 'Pulgon');
DECLARE @PlaMosc INT = (SELECT PLA_Id FROM Plaga WHERE PLA_NombreComun = 'Mosca blanca');
DECLARE @PlaTrip INT = (SELECT PLA_Id FROM Plaga WHERE PLA_NombreComun = 'Trips');
DECLARE @PlaTier INT = (SELECT PLA_Id FROM Plaga WHERE PLA_NombreComun = 'Gusano de tierra');

INSERT INTO CultivoPlaga (CUL_Id, PLA_Id, CPL_NivelRiesgo)
SELECT v.c, v.p, v.r
FROM (VALUES
 (@CulPapa,@PlaRanc,'Alto'), (@CulPapa,@PlaGorg,'Alto'), (@CulPapa,@PlaTier,'Medio'),
 (@CulMaiz,@PlaCogo,'Alto'), (@CulMaiz,@PlaPulg,'Medio'), (@CulMaiz,@PlaTier,'Medio'),
 (@CulPalt,@PlaTrip,'Medio'), (@CulToma,@PlaMosc,'Alto'), (@CulToma,@PlaPulg,'Medio'),
 (@CulCebo,@PlaTrip,'Alto'), (@CulCebo,@PlaTier,'Bajo')
) v(c,p,r)
WHERE NOT EXISTS (SELECT 1 FROM CultivoPlaga cp WHERE cp.CUL_Id = v.c AND cp.PLA_Id = v.p);

/* 6.5 Tratamientos, insumos y relaciones */
IF NOT EXISTS (SELECT 1 FROM Tratamiento WHERE TRA_Nombre = 'Fungicida sistemico anti-rancha')
INSERT INTO Tratamiento (TRA_Nombre, TRA_Tipo, TRA_Descripcion, TRA_Indicaciones) VALUES
 ('Fungicida sistemico anti-rancha',          'Quimico',   'Control quimico preventivo y curativo de la rancha',  'Aplicar al follaje y repetir segun humedad del ambiente'),
 ('Control biologico con Beauveria bassiana', 'Biologico', 'Hongo entomopatogeno para controlar gorgojos',        'Aplicar al suelo en horas de baja radiacion solar'),
 ('Trampas cromaticas amarillas',             'Cultural',  'Captura de insectos voladores',                       'Instalar a la altura del cultivo y revisar semanalmente'),
 ('Insecticida con imidacloprid',             'Quimico',   'Control quimico de insectos chupadores',              'Usar en rotacion para evitar resistencia'),
 ('Bacillus thuringiensis',                   'Biologico', 'Bioinsecticida contra larvas de lepidopteros',        'Aplicar al cogollo en estadios larvales tempranos'),
 ('Extracto de ajo y aji',                    'Organico',  'Repelente de bajo costo para insectos blandos',       'Aplicar en las tardes y repetir cada 7 dias'),
 ('Rotacion de cultivos y aporque',           'Cultural',  'Practica de manejo que reduce la presion de plagas',  'Planificar la rotacion antes de la siguiente campana');

DECLARE @TraFung INT = (SELECT TRA_Id FROM Tratamiento WHERE TRA_Nombre = 'Fungicida sistemico anti-rancha');
DECLARE @TraBeau INT = (SELECT TRA_Id FROM Tratamiento WHERE TRA_Nombre = 'Control biologico con Beauveria bassiana');
DECLARE @TraTram INT = (SELECT TRA_Id FROM Tratamiento WHERE TRA_Nombre = 'Trampas cromaticas amarillas');
DECLARE @TraImid INT = (SELECT TRA_Id FROM Tratamiento WHERE TRA_Nombre = 'Insecticida con imidacloprid');
DECLARE @TraBt   INT = (SELECT TRA_Id FROM Tratamiento WHERE TRA_Nombre = 'Bacillus thuringiensis');
DECLARE @TraAjo  INT = (SELECT TRA_Id FROM Tratamiento WHERE TRA_Nombre = 'Extracto de ajo y aji');
DECLARE @TraRota INT = (SELECT TRA_Id FROM Tratamiento WHERE TRA_Nombre = 'Rotacion de cultivos y aporque');

INSERT INTO PlagaTratamiento (PLA_Id, TRA_Id)
SELECT v.p, v.t
FROM (VALUES
 (@PlaRanc,@TraFung),(@PlaRanc,@TraRota),(@PlaGorg,@TraBeau),(@PlaGorg,@TraRota),
 (@PlaCogo,@TraBt),(@PlaCogo,@TraImid),(@PlaPulg,@TraImid),(@PlaPulg,@TraAjo),
 (@PlaMosc,@TraTram),(@PlaMosc,@TraImid),(@PlaMosc,@TraAjo),(@PlaTrip,@TraTram),
 (@PlaTrip,@TraImid),(@PlaTier,@TraRota),(@PlaTier,@TraBeau)
) v(p,t)
WHERE NOT EXISTS (SELECT 1 FROM PlagaTratamiento pt WHERE pt.PLA_Id = v.p AND pt.TRA_Id = v.t);

IF NOT EXISTS (SELECT 1 FROM InsumoAgricola WHERE INS_NombreComercial = 'Confidor 350 SC')
INSERT INTO InsumoAgricola (INS_NombreComercial, INS_IngredienteActivo, INS_UnidadMedida, INS_PrecioReferencial) VALUES
 ('Confidor 350 SC',          'Imidacloprid',            'Litro',        185.00),
 ('Ridomil Gold MZ 68 WP',    'Metalaxil-M + Mancozeb',  'Bolsa 1 Kg',    92.00),
 ('Biobeauveria',             'Beauveria bassiana',      'Litro',         70.00),
 ('Dipel DF',                 'Bacillus thuringiensis',  'Bolsa 500 g',   68.00),
 ('Trampa adhesiva amarilla',  'Pegamento entomologico', 'Paquete x 10',  25.00),
 ('Extracto ajo-aji',         'Capsaicina y alicina',    'Litro',         30.00);

DECLARE @InsConf INT = (SELECT INS_Id FROM InsumoAgricola WHERE INS_NombreComercial = 'Confidor 350 SC');
DECLARE @InsRido INT = (SELECT INS_Id FROM InsumoAgricola WHERE INS_NombreComercial = 'Ridomil Gold MZ 68 WP');
DECLARE @InsBeau INT = (SELECT INS_Id FROM InsumoAgricola WHERE INS_NombreComercial = 'Biobeauveria');
DECLARE @InsDipe INT = (SELECT INS_Id FROM InsumoAgricola WHERE INS_NombreComercial = 'Dipel DF');
DECLARE @InsTram INT = (SELECT INS_Id FROM InsumoAgricola WHERE INS_NombreComercial = 'Trampa adhesiva amarilla');
DECLARE @InsAjo  INT = (SELECT INS_Id FROM InsumoAgricola WHERE INS_NombreComercial = 'Extracto ajo-aji');

INSERT INTO TratamientoInsumo (TRA_Id, INS_Id, TRI_DosisPorHectarea)
SELECT v.t, v.i, v.d
FROM (VALUES
 (@TraFung,@InsRido,'2.5 kg/ha'), (@TraBeau,@InsBeau,'2 L/ha'), (@TraTram,@InsTram,'40 trampas/ha'),
 (@TraImid,@InsConf,'0.3 L/ha'),  (@TraBt,@InsDipe,'0.5 kg/ha'), (@TraAjo,@InsAjo,'5 L/ha')
) v(t,i,d)
WHERE NOT EXISTS (SELECT 1 FROM TratamientoInsumo ti WHERE ti.TRA_Id = v.t AND ti.INS_Id = v.i);

/* 6.6 Comercios y stock */
IF NOT EXISTS (SELECT 1 FROM ComercioAgricola WHERE COM_RUC = '20601234567')
INSERT INTO ComercioAgricola (DIS_Id, USU_Id, COM_RazonSocial, COM_RUC, COM_Direccion) VALUES
 (@DisHuancayo, @UsuJulia,  'Agroservicios Rivas S.A.C.',    '20601234567', 'Jr. Real 345, Huancayo'),
 (@DisWanchaq,  @UsuManuel, 'Agroinsumos Yupanqui E.I.R.L.', '20607654321', 'Av. de la Cultura 1020, Wanchaq'),
 (@DisElTambo,  @UsuJulia,  'Distribuidora Mantaro Agro',    '20609988771', 'Av. Huancavelica 810, El Tambo');

DECLARE @ComRivas  INT = (SELECT COM_Id FROM ComercioAgricola WHERE COM_RUC = '20601234567');
DECLARE @ComYupan  INT = (SELECT COM_Id FROM ComercioAgricola WHERE COM_RUC = '20607654321');
DECLARE @ComMantar INT = (SELECT COM_Id FROM ComercioAgricola WHERE COM_RUC = '20609988771');

INSERT INTO StockComercio (COM_Id, INS_Id, STK_CantidadDisponible, STK_PrecioVenta)
SELECT v.c, v.i, v.cant, v.precio
FROM (VALUES
 (@ComRivas,@InsConf,25,190.00), (@ComRivas,@InsRido,40,95.00), (@ComRivas,@InsBeau,15,72.00), (@ComRivas,@InsDipe,30,70.00),
 (@ComYupan,@InsConf,10,188.00), (@ComYupan,@InsDipe,12,71.00), (@ComYupan,@InsTram,100,26.50), (@ComYupan,@InsAjo,20,32.00),
 (@ComMantar,@InsRido,18,93.50), (@ComMantar,@InsBeau,22,69.00)
) v(c,i,cant,precio)
WHERE NOT EXISTS (SELECT 1 FROM StockComercio sc WHERE sc.COM_Id = v.c AND sc.INS_Id = v.i);

/* 6.7 Parcelas, campanas, clima y visitas */
DECLARE @SueloFrancoArc INT = (SELECT TSU_Id FROM TipoSuelo WHERE TSU_Nombre = 'Franco Arcilloso');
DECLARE @SueloFrancoAre INT = (SELECT TSU_Id FROM TipoSuelo WHERE TSU_Nombre = 'Franco Arenoso');
DECLARE @SueloLimoso    INT = (SELECT TSU_Id FROM TipoSuelo WHERE TSU_Nombre = 'Limoso');

IF NOT EXISTS (SELECT 1 FROM Parcela WHERE PAR_Nombre = 'Parcela Santa Rosa')
INSERT INTO Parcela (USU_Id, DIS_Id, TSU_Id, PAR_Nombre, PAR_Ubicacion, PAR_Area, PAR_Latitud, PAR_Longitud) VALUES
 (@UsuCarlos, @DisHuancayo, @SueloFrancoArc, 'Parcela Santa Rosa', 'Sector Chongos Alto',   2.50, -12.065100, -75.204900),
 (@UsuCarlos, @DisElTambo,  @SueloFrancoAre, 'Parcela El Mirador', 'Anexo Ahuac',           1.20, -12.050000, -75.230000),
 (@UsuRosa,   @DisWanchaq,  @SueloLimoso,    'Chacra Qosqo',       'Sector Larapa',         0.80, -13.531900, -71.967500),
 (@UsuLuis,   @DisLaMolina, @SueloFrancoAre, 'Fundo Los Olivos',   'Zona agricola Camacho', 3.80, -12.085000, -76.940000);

DECLARE @ParRosa INT = (SELECT PAR_Id FROM Parcela WHERE PAR_Nombre = 'Parcela Santa Rosa');
DECLARE @ParMira INT = (SELECT PAR_Id FROM Parcela WHERE PAR_Nombre = 'Parcela El Mirador');
DECLARE @ParQosq INT = (SELECT PAR_Id FROM Parcela WHERE PAR_Nombre = 'Chacra Qosqo');
DECLARE @ParOliv INT = (SELECT PAR_Id FROM Parcela WHERE PAR_Nombre = 'Fundo Los Olivos');

IF NOT EXISTS (SELECT 1 FROM Campana WHERE PAR_Id = @ParRosa AND CAM_FechaInicio = '2026-08-15')
INSERT INTO Campana (PAR_Id, CUL_Id, CAM_FechaInicio, CAM_FechaFin, CAM_Estado) VALUES
 (@ParRosa, @CulPapa, '2026-08-15', NULL,         'Activa'),
 (@ParMira, @CulMaiz, '2026-07-10', NULL,         'Activa'),
 (@ParQosq, @CulToma, '2026-09-20', NULL,         'Activa'),
 (@ParOliv, @CulCebo, '2026-06-01', '2026-10-30', 'Finalizada'),
 (@ParRosa, @CulPapa, '2025-08-20', '2026-01-30', 'Finalizada');

DECLARE @CamRosaAct INT = (SELECT CAM_Id FROM Campana WHERE PAR_Id = @ParRosa AND CAM_FechaInicio = '2026-08-15');
DECLARE @CamMiraAct INT = (SELECT CAM_Id FROM Campana WHERE PAR_Id = @ParMira AND CAM_FechaInicio = '2026-07-10');
DECLARE @CamQosqAct INT = (SELECT CAM_Id FROM Campana WHERE PAR_Id = @ParQosq AND CAM_FechaInicio = '2026-09-20');
DECLARE @CamOlivFin INT = (SELECT CAM_Id FROM Campana WHERE PAR_Id = @ParOliv AND CAM_FechaInicio = '2026-06-01');

IF NOT EXISTS (SELECT 1 FROM RegistroClimatico WHERE PAR_Id = @ParRosa AND CLI_FechaHora = '2026-10-05 06:00:00')
INSERT INTO RegistroClimatico (PAR_Id, CLI_FechaHora, CLI_TemperaturaCelsius, CLI_HumedadRelativa) VALUES
 (@ParRosa, '2026-10-05 06:00:00',  9.5, 88.00),
 (@ParRosa, '2026-10-05 14:00:00', 17.0, 62.00),
 (@ParRosa, '2026-10-06 06:00:00', 10.2, 91.00),
 (@ParMira, '2026-10-08 12:00:00', 19.5, 55.00),
 (@ParQosq, '2026-10-15 08:00:00', 14.8, 70.00),
 (@ParOliv, '2026-10-01 12:00:00', 22.1, 78.00);

IF NOT EXISTS (SELECT 1 FROM VisitaTecnica WHERE PAR_Id = @ParRosa AND VIS_Fecha = '2026-10-07')
INSERT INTO VisitaTecnica (PAR_Id, USU_IdTecnico, VIS_Fecha, VIS_DiagnosticoCampo) VALUES
 (@ParRosa, @UsuZoila, '2026-10-07', 'Se confirma rancha en floracion; se recomienda control sistemico inmediato'),
 (@ParMira, @UsuEnri,  '2026-10-10', 'Gusano cogollero en estado larval temprano; aplicar bioinsecticida'),
 (@ParRosa, @UsuZoila, '2026-10-20', 'Seguimiento: control parcial de rancha, mantener monitoreo');

/* 6.8 Capturas y detecciones */
IF NOT EXISTS (SELECT 1 FROM Captura WHERE CAP_ImagenRuta = '/media/capturas/c001.jpg')
INSERT INTO Captura (CAM_Id, CAP_FechaHora, CAP_ImagenRuta, CAP_Observacion) VALUES
 (@CamRosaAct, '2026-10-05 08:30:00', '/media/capturas/c001.jpg', 'Hojas con manchas oscuras y bordes acuosos'),
 (@CamRosaAct, '2026-10-12 09:10:00', '/media/capturas/c002.jpg', 'Perforaciones en tuberculos y follaje'),
 (@CamMiraAct, '2026-10-08 10:00:00', '/media/capturas/c003.jpg', 'Hojas del cogollo con raspaduras'),
 (@CamQosqAct, '2026-10-15 07:45:00', '/media/capturas/c004.jpg', 'Insectos pequenos blancos en el enves'),
 (@CamOlivFin, '2026-09-10 16:20:00', '/media/capturas/c005.jpg', 'Manchas plateadas en hojas de cebolla');

DECLARE @Cap1 INT = (SELECT CAP_Id FROM Captura WHERE CAP_ImagenRuta = '/media/capturas/c001.jpg');
DECLARE @Cap2 INT = (SELECT CAP_Id FROM Captura WHERE CAP_ImagenRuta = '/media/capturas/c002.jpg');
DECLARE @Cap3 INT = (SELECT CAP_Id FROM Captura WHERE CAP_ImagenRuta = '/media/capturas/c003.jpg');
DECLARE @Cap4 INT = (SELECT CAP_Id FROM Captura WHERE CAP_ImagenRuta = '/media/capturas/c004.jpg');
DECLARE @Cap5 INT = (SELECT CAP_Id FROM Captura WHERE CAP_ImagenRuta = '/media/capturas/c005.jpg');

IF NOT EXISTS (SELECT 1 FROM Deteccion WHERE CAP_Id = @Cap1 AND PLA_Id = @PlaRanc)
INSERT INTO Deteccion (CAP_Id, PLA_Id, DET_Severidad, DET_Confianza, DET_Fecha) VALUES
 (@Cap1, @PlaRanc, 'Alta',     92.40, '2026-10-05 08:31:00'),
 (@Cap2, @PlaGorg, 'Moderada', 85.10, '2026-10-12 09:11:00'),
 (@Cap3, @PlaCogo, 'Alta',     88.75, '2026-10-08 10:01:00'),
 (@Cap4, @PlaMosc, 'Moderada', 90.20, '2026-10-15 07:46:00'),
 (@Cap5, @PlaTrip, 'Baja',     78.60, '2026-09-10 16:21:00'),
 (@Cap4, @PlaPulg, 'Baja',     70.30, '2026-10-15 07:46:00');

DECLARE @Det1 INT = (SELECT DET_Id FROM Deteccion WHERE CAP_Id = @Cap1 AND PLA_Id = @PlaRanc);
DECLARE @Det2 INT = (SELECT DET_Id FROM Deteccion WHERE CAP_Id = @Cap2 AND PLA_Id = @PlaGorg);
DECLARE @Det3 INT = (SELECT DET_Id FROM Deteccion WHERE CAP_Id = @Cap3 AND PLA_Id = @PlaCogo);
DECLARE @Det4 INT = (SELECT DET_Id FROM Deteccion WHERE CAP_Id = @Cap4 AND PLA_Id = @PlaMosc);
DECLARE @Det5 INT = (SELECT DET_Id FROM Deteccion WHERE CAP_Id = @Cap5 AND PLA_Id = @PlaTrip);
DECLARE @Det6 INT = (SELECT DET_Id FROM Deteccion WHERE CAP_Id = @Cap4 AND PLA_Id = @PlaPulg);

/* 6.9 Recomendaciones, aplicaciones, alertas y notificaciones */
IF NOT EXISTS (SELECT 1 FROM Recomendacion WHERE DET_Id = @Det1 AND TRA_Id = @TraFung)
INSERT INTO Recomendacion (DET_Id, TRA_Id, REC_Descripcion, REC_Fecha, REC_Prioridad) VALUES
 (@Det1, @TraFung, 'Aplicar fungicida sistemico y proteger el follaje',  '2026-10-05 08:35:00', 'Urgente'),
 (@Det2, @TraBeau, 'Aplicar Beauveria al suelo y realizar aporque',     '2026-10-12 09:15:00', 'Alta'),
 (@Det3, @TraBt,   'Aplicar B. thuringiensis al cogollo temprano',      '2026-10-08 10:05:00', 'Alta'),
 (@Det4, @TraTram, 'Instalar trampas amarillas y monitorear',           '2026-10-15 07:50:00', 'Media'),
 (@Det4, @TraImid, 'Alternar con imidacloprid si la poblacion aumenta', '2026-10-15 07:50:00', 'Media'),
 (@Det5, @TraTram, 'Colocar trampas cromaticas en bordes del lote',     '2026-09-10 16:25:00', 'Baja'),
 (@Det6, @TraAjo,  'Aplicar extracto de ajo y aji',                     '2026-10-15 07:52:00', 'Baja');

DECLARE @Rec1 INT = (SELECT REC_Id FROM Recomendacion WHERE DET_Id = @Det1 AND TRA_Id = @TraFung);
DECLARE @Rec2 INT = (SELECT REC_Id FROM Recomendacion WHERE DET_Id = @Det2 AND TRA_Id = @TraBeau);
DECLARE @Rec3 INT = (SELECT REC_Id FROM Recomendacion WHERE DET_Id = @Det3 AND TRA_Id = @TraBt);
DECLARE @Rec4 INT = (SELECT REC_Id FROM Recomendacion WHERE DET_Id = @Det4 AND TRA_Id = @TraTram);

IF NOT EXISTS (SELECT 1 FROM AplicacionTratamiento WHERE REC_Id = @Rec1 AND APL_FechaAplicacion = '2026-10-06')
INSERT INTO AplicacionTratamiento (REC_Id, APL_FechaAplicacion, APL_CostoTotal, APL_EfectividadObservada) VALUES
 (@Rec1, '2026-10-06', 180.00, 'Alta'),
 (@Rec2, '2026-10-13',  95.50, 'En evaluacion'),
 (@Rec3, '2026-10-09',  60.00, 'Media'),
 (@Rec4, '2026-10-16',  35.00, 'Alta');

IF NOT EXISTS (SELECT 1 FROM Alerta WHERE DET_Id = @Det1 AND USU_Id = @UsuCarlos)
INSERT INTO Alerta (DET_Id, USU_Id, ALE_Mensaje, ALE_FechaHora, ALE_Estado) VALUES
 (@Det1, @UsuCarlos, 'Deteccion CRITICA de rancha en Parcela Santa Rosa. Aplicar tratamiento urgente.', '2026-10-05 08:36:00', 'Atendida'),
 (@Det1, @UsuZoila,  'Revision tecnica recomendada: rancha en Parcela Santa Rosa.',                '2026-10-05 08:36:00', 'Leida'),
 (@Det2, @UsuCarlos, 'Deteccion moderada de gorgojo en Parcela Santa Rosa.',                       '2026-10-12 09:16:00', 'Pendiente'),
 (@Det3, @UsuCarlos, 'Deteccion ALTA de gusano cogollero en Parcela El Mirador.',                  '2026-10-08 10:06:00', 'Pendiente'),
 (@Det4, @UsuRosa,   'Deteccion moderada de mosca blanca en Chacra Qosqo.',                        '2026-10-15 07:51:00', 'Leida');

DECLARE @Ale1 INT = (SELECT ALE_Id FROM Alerta WHERE DET_Id = @Det1 AND USU_Id = @UsuCarlos);
DECLARE @Ale2 INT = (SELECT ALE_Id FROM Alerta WHERE DET_Id = @Det1 AND USU_Id = @UsuZoila);
DECLARE @Ale3 INT = (SELECT ALE_Id FROM Alerta WHERE DET_Id = @Det2 AND USU_Id = @UsuCarlos);
DECLARE @Ale4 INT = (SELECT ALE_Id FROM Alerta WHERE DET_Id = @Det3 AND USU_Id = @UsuCarlos);
DECLARE @Ale5 INT = (SELECT ALE_Id FROM Alerta WHERE DET_Id = @Det4 AND USU_Id = @UsuRosa);

IF NOT EXISTS (SELECT 1 FROM NotificacionHistorial WHERE ALE_Id = @Ale1 AND NOT_Canal = 'Push')
INSERT INTO NotificacionHistorial (ALE_Id, NOT_Canal, NOT_FechaEnvio, NOT_Entregado) VALUES
 (@Ale1, 'Push',     '2026-10-05 08:36:10', 1),
 (@Ale1, 'SMS',      '2026-10-05 08:36:20', 1),
 (@Ale2, 'Correo',   '2026-10-05 08:37:00', 1),
 (@Ale3, 'WhatsApp', '2026-10-12 09:16:10', 0),
 (@Ale3, 'Push',     '2026-10-12 09:16:30', 1),
 (@Ale4, 'Push',     '2026-10-08 10:06:10', 1),
 (@Ale5, 'WhatsApp', '2026-10-15 07:51:10', 1);

/* 6.10 Prueba de actualizacion en Deteccion */
UPDATE Deteccion SET DET_Severidad = 'Critica' WHERE DET_Id = @Det1;
GO
