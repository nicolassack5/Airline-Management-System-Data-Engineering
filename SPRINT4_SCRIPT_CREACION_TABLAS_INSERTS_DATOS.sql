------------------------------------------------------------
-- SQL SERVER (SCRIPT .SQL ADJUNTO)
------------------------------------------------------------
-- SISTEMA DE GESTIÓN DE AEROLÍNEA
------------------------------------------------------------

------------------------------------------------------------
-- PASO 1: ELIMINACIÓN DE TABLAS EN ORDEN CORRECTO
------------------------------------------------------------

-- El orden es importante debido a las Foreign Keys

-- Tablas intermedias/relacionales primero
IF OBJECT_ID('dbo.AeropuertosRelReportes', 'U') IS NOT NULL DROP TABLE dbo.AeropuertosRelReportes;
IF OBJECT_ID('dbo.GestoresEquipajeRelEquipaje', 'U') IS NOT NULL DROP TABLE dbo.GestoresEquipajeRelEquipaje;
IF OBJECT_ID('dbo.TripulacionRelVuelos', 'U') IS NOT NULL DROP TABLE dbo.TripulacionRelVuelos;
IF OBJECT_ID('dbo.AdminVuelosRelVuelos', 'U') IS NOT NULL DROP TABLE dbo.AdminVuelosRelVuelos;

-- Tablas dependientes
IF OBJECT_ID('dbo.Reportes', 'U') IS NOT NULL DROP TABLE dbo.Reportes;
IF OBJECT_ID('dbo.CheckIn', 'U') IS NOT NULL DROP TABLE dbo.CheckIn;
IF OBJECT_ID('dbo.Equipaje', 'U') IS NOT NULL DROP TABLE dbo.Equipaje;
IF OBJECT_ID('dbo.Reservas', 'U') IS NOT NULL DROP TABLE dbo.Reservas;
IF OBJECT_ID('dbo.Asientos', 'U') IS NOT NULL DROP TABLE dbo.Asientos;
IF OBJECT_ID('dbo.Vuelos', 'U') IS NOT NULL DROP TABLE dbo.Vuelos;


-- Tablas de aeropuertos y aviones
IF OBJECT_ID('dbo.Aviones', 'U') IS NOT NULL DROP TABLE dbo.Aviones;
IF OBJECT_ID('dbo.Aeropuertos', 'U') IS NOT NULL DROP TABLE dbo.Aeropuertos;


-- Tablas de empleados especializados
IF OBJECT_ID('dbo.GestoresDeEquipaje', 'U') IS NOT NULL DROP TABLE dbo.GestoresDeEquipaje;
IF OBJECT_ID('dbo.AtencionAlCliente', 'U') IS NOT NULL DROP TABLE dbo.AtencionAlCliente;
IF OBJECT_ID('dbo.AdministradoresDeVuelo', 'U') IS NOT NULL DROP TABLE dbo.AdministradoresDeVuelo;
IF OBJECT_ID('dbo.AuxiliaresDeVuelos', 'U') IS NOT NULL DROP TABLE dbo.AuxiliaresDeVuelos;
IF OBJECT_ID('dbo.Copilotos', 'U') IS NOT NULL DROP TABLE dbo.Copilotos;
IF OBJECT_ID('dbo.Pilotos', 'U') IS NOT NULL DROP TABLE dbo.Pilotos;
IF OBJECT_ID('dbo.Tripulacion', 'U') IS NOT NULL DROP TABLE dbo.Tripulacion;
IF OBJECT_ID('dbo.Gerencia', 'U') IS NOT NULL DROP TABLE dbo.Gerencia;


-- Tablas de empleados y clientes
IF OBJECT_ID('dbo.Empleados', 'U') IS NOT NULL DROP TABLE dbo.Empleados;
IF OBJECT_ID('dbo.Puestos', 'U') IS NOT NULL DROP TABLE dbo.Puestos;
IF OBJECT_ID('dbo.Clientes', 'U') IS NOT NULL DROP TABLE dbo.Clientes;


-- Tabla base
IF OBJECT_ID('dbo.Personas', 'U') IS NOT NULL DROP TABLE dbo.Personas;

GO


------------------------------------------------------------
-- PASO 2: CREACIÓN DE TABLAS
------------------------------------------------------------
-- TABLAS PRINCIPALES
------------------------------------------------------------
CREATE TABLE Personas (
    idPersona INT IDENTITY(1,1) PRIMARY KEY,
    DNI VARCHAR(15) UNIQUE NOT NULL,
    Nombre VARCHAR(100) NOT NULL,
    Apellido VARCHAR(100) NOT NULL,
    FechaNacimiento DATE,
    Email VARCHAR(255) UNIQUE NOT NULL,
    Telefono VARCHAR(20)
);

CREATE TABLE Clientes (
    idCliente INT IDENTITY(1,1) PRIMARY KEY,
    idPersona INT NOT NULL,
    FOREIGN KEY (idPersona) REFERENCES Personas(idPersona)
);

CREATE TABLE Puestos(
    idPuesto INT PRIMARY KEY,
    nombrePuesto VARCHAR(40) NOT NULL
);

CREATE TABLE Empleados(
    idEmpleado INT IDENTITY(1,1) PRIMARY KEY,
    idPersona INT NOT NULL,
    idPuesto INT NOT NULL,
    Area VARCHAR(100),
    FOREIGN KEY (idPersona) REFERENCES Personas(idPersona),
    FOREIGN KEY (idPuesto) REFERENCES Puestos(idPuesto)
);

CREATE TABLE Gerencia (
    idGerente INT IDENTITY(1,1) PRIMARY KEY,
    idEmpleado INT NOT NULL,
    FOREIGN KEY (idEmpleado) REFERENCES Empleados(idEmpleado)
);

CREATE TABLE Tripulacion (
    idTripulante INT IDENTITY(1,1) PRIMARY KEY,
    idEmpleado INT NOT NULL,
    Rol VARCHAR(20) CHECK (Rol IN ('piloto','copiloto','auxiliar')),
    FOREIGN KEY (idEmpleado) REFERENCES Empleados(idEmpleado)
);

CREATE TABLE Pilotos (
    idPiloto INT IDENTITY(1,1) PRIMARY KEY,
    idTripulante INT NOT NULL,
    Licencia VARCHAR(100) NOT NULL,
    HorasVueloPiloto INT NOT NULL,
    FOREIGN KEY (idTripulante) REFERENCES Tripulacion(idTripulante)
);

CREATE TABLE Copilotos (
    idCopiloto INT IDENTITY(1,1) PRIMARY KEY,
    idTripulante INT NOT NULL,
    Licencia VARCHAR(100) NOT NULL,
    HorasVueloCopiloto INT NOT NULL,
    FOREIGN KEY (idTripulante) REFERENCES Tripulacion(idTripulante)
);

CREATE TABLE AuxiliaresDeVuelos (
    idAuxiliar INT IDENTITY(1,1) PRIMARY KEY,
    idTripulante INT NOT NULL,
    FOREIGN KEY (idTripulante) REFERENCES Tripulacion(idTripulante)
);

CREATE TABLE AdministradoresDeVuelo (
    idAdmin INT IDENTITY(1,1) PRIMARY KEY,
    idEmpleado INT NOT NULL,
    FOREIGN KEY (idEmpleado) REFERENCES Empleados(idEmpleado)
);

CREATE TABLE AtencionAlCliente (
    idAtencionCliente INT IDENTITY(1,1) PRIMARY KEY,
    idEmpleado INT NOT NULL,
    Rol VARCHAR(20) CHECK (Rol IN ('llamadas','mensajeria','emails')),
    FOREIGN KEY (idEmpleado) REFERENCES Empleados(idEmpleado)
);

CREATE TABLE GestoresDeEquipaje (
    idGestorEquipaje INT IDENTITY(1,1) PRIMARY KEY,
    idEmpleado INT NOT NULL,
    Turno VARCHAR(20),
    CertificacionSeguridad VARCHAR(40),
    FOREIGN KEY (idEmpleado) REFERENCES Empleados(idEmpleado)
);

------------------------------------------------------------
-- AEROPUERTOS Y AVIONES
------------------------------------------------------------
CREATE TABLE Aeropuertos (
    idAeropuerto CHAR(3) PRIMARY KEY,
    Nombre VARCHAR(255) NOT NULL,
    Ubicacion VARCHAR(100)
);

CREATE TABLE Aviones (
    idAvion INT IDENTITY(1,1) PRIMARY KEY,
    Nombre VARCHAR(100),
    Capacidad INT NOT NULL,
    Modelo VARCHAR(100),
    EstadoMantenimiento VARCHAR(20) CHECK (EstadoMantenimiento IN ('bueno','moderado','malo'))
);

------------------------------------------------------------
-- VUELOS
------------------------------------------------------------
CREATE TABLE Vuelos (
    idVuelo INT IDENTITY(1,1) PRIMARY KEY,
    NumVuelo VARCHAR(10) UNIQUE NOT NULL,
    Fecha DATE NOT NULL,
    FechaHorarioInicio TIME NOT NULL,
    FechaHorarioFin TIME NOT NULL,
    EstadoVuelo VARCHAR(20) CHECK (EstadoVuelo IN ('programado','en_vuelo','aterrizado','cancelado')),
    idAvion INT NOT NULL,
    idAeropuertoOrigen CHAR(3) NOT NULL,
    idAeropuertoDestino CHAR(3) NOT NULL,
    FOREIGN KEY (idAvion) REFERENCES Aviones(idAvion),
    FOREIGN KEY (idAeropuertoOrigen) REFERENCES Aeropuertos(idAeropuerto),
    FOREIGN KEY (idAeropuertoDestino) REFERENCES Aeropuertos(idAeropuerto)
);

------------------------------------------------------------
-- RESERVAS, EQUIPAJE, CHECK-IN, ASIENTOS
------------------------------------------------------------
CREATE TABLE Asientos (
    idAsiento INT IDENTITY(1,1) PRIMARY KEY,
    Clase VARCHAR(30) CHECK (Clase IN ('primera','economica','economica_premium','ejecutivo')),
    Fila INT NOT NULL,
    Columna INT NOT NULL,
    idAvion INT NOT NULL,
    FOREIGN KEY (idAvion) REFERENCES Aviones(idAvion)
);

CREATE TABLE Reservas (
    idReserva INT IDENTITY(1,1) PRIMARY KEY,
    FechaReserva DATETIME NOT NULL,
    EstadoReserva VARCHAR(20) CHECK (EstadoReserva IN ('activa','cancelada','reprogramada', 'finalizada')),
    Asiento VARCHAR(5),
    Precio DECIMAL(10,2),
    idCliente INT NOT NULL,
    idVuelo INT NOT NULL,
    idEmpleadoAdmin INT,
    FOREIGN KEY (idCliente) REFERENCES Clientes(idCliente),
    FOREIGN KEY (idVuelo) REFERENCES Vuelos(idVuelo),
    FOREIGN KEY (idEmpleadoAdmin) REFERENCES Empleados(idEmpleado)
);

CREATE TABLE Equipaje (
    idEquipaje INT IDENTITY(1,1) PRIMARY KEY,
    Peso DECIMAL(5,2),
    Tipo VARCHAR(50),
    idCliente INT NOT NULL,
    FOREIGN KEY (idCliente) REFERENCES Clientes(idCliente)
);

CREATE TABLE CheckIn (
    idCheckIn INT IDENTITY(1,1) PRIMARY KEY,
    FechaHora DATETIME NOT NULL,
    idReserva INT NOT NULL UNIQUE,
    idEmpleadoAdmin INT NOT NULL,
    FOREIGN KEY (idReserva) REFERENCES Reservas(idReserva),
    FOREIGN KEY (idEmpleadoAdmin) REFERENCES Empleados(idEmpleado)
);

------------------------------------------------------------
-- REPORTES
------------------------------------------------------------
CREATE TABLE Reportes (
    idReporte INT IDENTITY(1,1) PRIMARY KEY,
    MesAnio VARCHAR(50),
    Destinos VARCHAR(MAX),
    CantidadPasajeros INT,
    CantidadVuelos INT,
    idGerente INT,
    FOREIGN KEY (idGerente) REFERENCES Gerencia(idGerente)
);

------------------------------------------------------------
-- TABLAS INTERMEDIAS
------------------------------------------------------------
CREATE TABLE AdminVuelosRelVuelos (
    id INT IDENTITY(1,1) PRIMARY KEY,
    idAdminVuelo INT NOT NULL,
    idVuelo INT NOT NULL,
    FechaAsignacion DATETIME,
    FOREIGN KEY (idAdminVuelo) REFERENCES AdministradoresDeVuelo(idAdmin),
    FOREIGN KEY (idVuelo) REFERENCES Vuelos(idVuelo)
);

CREATE TABLE TripulacionRelVuelos (
    id INT IDENTITY(1,1) PRIMARY KEY,
    idTripulacion INT NOT NULL,
    idVuelo INT NOT NULL,
    RolEnVuelo VARCHAR(50),
    FechaAsignacion DATETIME,
    FOREIGN KEY (idTripulacion) REFERENCES Tripulacion(idTripulante),
    FOREIGN KEY (idVuelo) REFERENCES Vuelos(idVuelo)
);

CREATE TABLE GestoresEquipajeRelEquipaje (
    id INT IDENTITY(1,1) PRIMARY KEY,
    idGestorEquipaje INT NOT NULL,
    idEquipaje INT NOT NULL,
    Turno VARCHAR(30),
    Observaciones VARCHAR(80),
    FechaAsignacion DATETIME,
    FOREIGN KEY (idGestorEquipaje) REFERENCES GestoresDeEquipaje(idGestorEquipaje),
    FOREIGN KEY (idEquipaje) REFERENCES Equipaje(idEquipaje)
);

CREATE TABLE AeropuertosRelReportes (
    id INT IDENTITY(1,1) PRIMARY KEY,
    idAeropuerto CHAR(3) NOT NULL,
    idReporte INT NOT NULL,
    FOREIGN KEY (idAeropuerto) REFERENCES Aeropuertos(idAeropuerto),
    FOREIGN KEY (idReporte) REFERENCES Reportes(idReporte)
);
GO

------------------------------------------------------------
-- PASO 3: INSERTS DE DATOS
------------------------------------------------------------

-- PERSONAS
INSERT INTO Personas (DNI, Nombre, Apellido, FechaNacimiento, Email, Telefono) VALUES
('40891234', 'Santiago', 'Pérez', '1995-04-22', 'santiago.perez@gmail.com', '1123456789'),
('42156789', 'Lucía', 'Martínez', '1992-11-05', 'lucia.martinez@gmail.com', '1134567890'),
('43678123', 'Julián', 'Gómez', '1990-08-19', 'julian.gomez@gmail.com', '1145678901'),
('41234567', 'Camila', 'Torres', '1997-02-14', 'camila.torres@gmail.com', '1156789012'),
('42987654', 'Valentino', 'Rossi', '1988-12-30', 'valentino.rossi@gmail.com', '1167890123'),
('44771234', 'Marina', 'Acosta', '1994-06-25', 'marina.acosta@gmail.com', '1178901234'),
('45981234', 'Martín', 'Benítez', '1989-09-10', 'martin.benitez@gmail.com', '1189012345'),
('47234567', 'Emilia', 'Fernández', '1993-01-03', 'emilia.fernandez@gmail.com', '1190123456'),
('48234567', 'Franco', 'Domínguez', '1998-07-11', 'franco.dominguez@gmail.com', '1201234567'),
('49678123', 'Sofía', 'Ramírez', '2000-05-09', 'sofia.ramirez@gmail.com', '1212345678'),
('50781234', 'Nicolás', 'Sosa', '1987-03-22', 'nicolas.sosa@gmail.com', '1223456789'),
('51234567', 'Agustina', 'López', '1999-09-28', 'agustina.lopez@gmail.com', '1234567890'),
('52345678', 'Bruno', 'Castro', '1991-10-15', 'bruno.castro@gmail.com', '1245678901'),
('53456789', 'Rocío', 'Moreno', '1996-06-08', 'rocio.moreno@gmail.com', '1256789012'),
('54567890', 'Maria', 'Ballester', '2004-05-01', 'tomas.ballester@gmail.com', '1267890123'),
('55678901', 'Carolina', 'García', '1995-07-19', 'carolina.garcia@gmail.com', '1278901234'),
('56789012', 'Leandro', 'Vega', '1986-01-11', 'leandro.vega@gmail.com', '1289012345'),
('57890123', 'Julieta', 'Campos', '1998-04-02', 'julieta.campos@gmail.com', '1290123456'),
('58901234', 'Lucas', 'Arias', '1992-08-18', 'lucas.arias@gmail.com', '1301234567'),
('59012345', 'Micaela', 'Suárez', '1997-12-07', 'micaela.suarez@gmail.com', '1312345678');

-- CLIENTES
INSERT INTO Clientes (idPersona)
SELECT idPersona FROM Personas WHERE idPersona BETWEEN 1 AND 10;

-- PUESTOS
INSERT INTO Puestos (idPuesto, nombrePuesto) VALUES
(1, 'gerente_general'),
(2, 'piloto'),
(3, 'copiloto'),
(4, 'auxiliar_de_vuelo'),
(5, 'administrador_de_vuelo'),
(6, 'gestor_de_equipaje'),
(7, 'atencion_al_cliente');

-- EMPLEADOS
INSERT INTO Empleados (idPersona, idPuesto, Area) VALUES
(11, 1, 'Dirección General'),
(12, 2, 'Operaciones Aéreas'),
(13, 3, 'Operaciones Aéreas'),
(14, 4, 'Cabina - Pasajeros'),
(15, 4, 'Cabina - Pasajeros'),
(16, 2, 'Operaciones Aéreas'),
(17, 3, 'Operaciones Aéreas'),
(18, 5, 'Planificación de Vuelos'),
(19, 6, 'Logística - Equipaje'),
(20, 7, 'Atención al Cliente');

-- GERENCIA
INSERT INTO Gerencia (idEmpleado)
SELECT idEmpleado FROM Empleados WHERE idPuesto = 1;

-- TRIPULACION
INSERT INTO Tripulacion (idEmpleado, Rol)
SELECT idEmpleado, 'piloto' FROM Empleados WHERE idPuesto = 2
UNION ALL
SELECT idEmpleado, 'copiloto' FROM Empleados WHERE idPuesto = 3
UNION ALL
SELECT idEmpleado, 'auxiliar' FROM Empleados WHERE idPuesto = 4;

-- PILOTOS
INSERT INTO Pilotos (idTripulante, Licencia, HorasVueloPiloto)
SELECT t.idTripulante, 
       CASE WHEN e.idEmpleado = 2 THEN 'LIC-ARG-5487' ELSE 'LIC-ARG-6278' END,
       CASE WHEN e.idEmpleado = 2 THEN 4500 ELSE 5200 END
FROM Tripulacion t
JOIN Empleados e ON t.idEmpleado = e.idEmpleado
WHERE e.idPuesto = 2;

-- COPILOTOS
INSERT INTO Copilotos (idTripulante, Licencia, HorasVueloCopiloto)
SELECT t.idTripulante,
       CASE WHEN e.idEmpleado = 3 THEN 'LIC-ARG-8721' ELSE 'LIC-ARG-9023' END,
       CASE WHEN e.idEmpleado = 3 THEN 2200 ELSE 2600 END
FROM Tripulacion t
JOIN Empleados e ON t.idEmpleado = e.idEmpleado
WHERE e.idPuesto = 3;

-- AUXILIARES
INSERT INTO AuxiliaresDeVuelos (idTripulante)
SELECT idTripulante FROM Tripulacion WHERE Rol = 'auxiliar';

-- ADMINISTRADORES DE VUELO
INSERT INTO AdministradoresDeVuelo (idEmpleado)
SELECT idEmpleado FROM Empleados WHERE idPuesto = 5;

-- GESTORES DE EQUIPAJE
INSERT INTO GestoresDeEquipaje (idEmpleado, Turno, CertificacionSeguridad)
SELECT idEmpleado, 'Mañana', 'Certificación TSA Nivel 1'
FROM Empleados WHERE idPuesto = 6;

------------------------------------------------------------
-- AEROPUERTOS Y AVIONES
------------------------------------------------------------
INSERT INTO Aeropuertos (idAeropuerto, Nombre, Ubicacion) VALUES
('EZE', 'Aeropuerto Internacional Ezeiza', 'Buenos Aires'),
('AEP', 'Aeroparque Jorge Newbery', 'Buenos Aires'),
('COR', 'Aeropuerto Pajas Blancas', 'Córdoba'),
('MDZ', 'Aeropuerto El Plumerillo', 'Mendoza'),
('BRC', 'Aeropuerto Teniente Candelaria', 'Bariloche');

INSERT INTO Aviones (Nombre, Capacidad, Modelo, EstadoMantenimiento) VALUES
('Boeing 737', 180, '737-800', 'bueno'),
('Airbus A320', 160, 'A320neo', 'bueno'),
('Embraer E190', 100, 'E190', 'moderado'),
('Boeing 787', 250, '787 Dreamliner', 'bueno'),
('ATR 72', 70, 'ATR 72-600', 'malo');

------------------------------------------------------------
-- VUELOS
------------------------------------------------------------
INSERT INTO Vuelos (NumVuelo, Fecha, FechaHorarioInicio, FechaHorarioFin, EstadoVuelo, idAvion, idAeropuertoOrigen, idAeropuertoDestino) VALUES
('AR101', '2025-11-15', '08:00', '10:00', 'programado', 1, 'EZE', 'COR'),
('AR102', '2025-11-16', '09:30', '11:45', 'programado', 2, 'COR', 'EZE'),
('AR103', '2025-11-20', '14:00', '16:15', 'programado',   3, 'EZE', 'MDZ'),
('AR104', '2025-11-4', '07:00', '09:00', 'aterrizado', 4, 'AEP', 'BRC'),
('AR105', '2025-11-25', '10:30', '12:45', 'programado', 5, 'EZE', 'COR'),
('AR106', '2025-12-01', '15:00', '17:10', 'programado',   1, 'COR', 'AEP'),
('AR107', '2025-12-05', '06:30', '09:15', 'programado', 2, 'AEP', 'EZE'),
('AR108', '2025-12-10', '12:00', '14:00', 'programado', 3, 'EZE', 'BRC'),
('AR109', '2025-12-15', '13:30', '15:45', 'programado', 4, 'BRC', 'COR'),
('AR110', '2026-01-05', '09:45', '12:00', 'programado', 5, 'COR', 'EZE');
------------------------------------------------------------
-- ASIENTOS (muestra)
------------------------------------------------------------
INSERT INTO Asientos (Clase, Fila, Columna, idAvion) VALUES
('economica', 1, 1, 1), ('economica', 1, 2, 1), ('economica', 2, 1, 1),
('ejecutivo', 1, 1, 2), ('ejecutivo', 1, 2, 2),
('economica_premium', 3, 1, 3), ('economica', 3, 2, 3),
('primera', 1, 1, 4), ('primera', 1, 2, 4), ('primera', 2, 1, 4),
('economica', 1, 1, 5), ('economica', 1, 2, 5), ('economica', 2, 1, 5),
('economica', 2, 2, 1), ('economica', 3, 1, 2), ('economica', 3, 2, 3),
('economica', 4, 1, 4), ('economica', 4, 2, 5), ('economica', 5, 1, 5), ('economica', 5, 2, 5),('economica',2,1,1),
('economica',2,1,2),
('economica',4,1,2);

------------------------------------------------------------
-- EQUIPAJE
------------------------------------------------------------
INSERT INTO Equipaje (Peso, Tipo, idCliente) VALUES
(23.5, 'valija', 1),(18.2, 'mochila', 2),(25.0, 'valija', 3),
(20.5, 'valija', 4),(17.0, 'bolso',   5),(30.0, 'valija', 6),
(21.3, 'valija', 7),(19.4, 'mochila', 8),(16.2, 'bolso',  9),
(24.8, 'valija',10);
------------------------------------------------------------
-- REPORTES
------------------------------------------------------------
INSERT INTO Reportes (MesAnio, Destinos, CantidadPasajeros, CantidadVuelos, idGerente)
VALUES
('Noviembre 2025', 'Buenos Aires - Córdoba', 1800, 45, (SELECT TOP 1 idGerente FROM Gerencia ORDER BY idGerente)),
('Diciembre 2025', 'Buenos Aires - Mendoza', 2200, 52, (SELECT TOP 1 idGerente FROM Gerencia ORDER BY idGerente)),
('Enero 2026',     'Buenos Aires - Bariloche', 2600, 58, (SELECT TOP 1 idGerente FROM Gerencia ORDER BY idGerente));





-----------------------------------------------------------
-- Cargas de Relación Faltantes
-----------------------------------------------------------
-- Asignación de admistradores a vuelos
INSERT INTO AdminVuelosRelVuelos (idAdminVuelo, idVuelo, FechaAsignacion)
VALUES 
(1, 1, '2025-11-14'),  -- Admin 1 asignado al vuelo 1
(1, 2, '2025-11-14');  -- Admin 2 asignado al vuelo 2

-- Asignación de tripulación a vuelos con su rol
INSERT INTO TripulacionRelVuelos (idTripulacion, idVuelo, RolEnVuelo, FechaAsignacion)
VALUES 
(1, 1, 'Piloto', '2025-11-14'),
(3, 1, 'Copiloto', '2025-11-14'),
(5, 1, 'Azafata', '2025-11-14'),
(2, 2, 'Piloto', '2025-11-15'),
(4, 2, 'Copiloto', '2025-11-15'),
(6, 2, 'Azafata', '2025-11-15');

-- Asignación de gestores a equipajes
INSERT INTO GestoresEquipajeRelEquipaje (idGestorEquipaje, idEquipaje, Turno, Observaciones, FechaAsignacion)
VALUES 
(1, 1, 'Mañana', 'Equipaje sin incidencias', '2025-11-15'),
(1, 2, 'Tarde', 'Equipaje pesado', '2025-11-15'),
(1, 3, 'Noche', 'Equipaje frágil', '2025-11-16'),
(1, 4, 'Mañana', 'Equipaje prioritario', '2025-11-16');

-- Relación entre aeropuertos y reportes
INSERT INTO AeropuertosRelReportes (idAeropuerto, idReporte)
VALUES 
('BRC', 3),  -- Bariloche
('COR', 1),  -- Córdoba
('MDZ', 2);  -- Mendoza

-- Equipajes
INSERT INTO Equipaje (Peso, Tipo, idCliente) VALUES
(20,'Valija',1),
(22,'Valija',2),
(25,'Valija',3),
(15,'Valija',4);

INSERT INTO Reservas (FechaReserva, EstadoReserva, Asiento, Precio, idCliente, idVuelo, idEmpleadoAdmin) VALUES
('2025-11-05', 'activa', 1, 200000, 1, 1, 10 ),
('2025-11-04', 'activa', 2, 200000, 2, 1, 10 ),
('2025-11-03', 'activa', 3, 200000, 3, 1, 10 ),
('2025-11-05', 'finalizada', 4, 500000, 4, 2, 10 ),
('2025-11-05', 'activa', 5, 500000, 5, 2, 10 ),
('2025-11-06', 'activa', 15, 200000, 6, 2, 10 ),
('2025-10-27', 'finalizada', 15, 200000, 7, 4, 10 ),
('2025-10-27', 'finalizada', 22, 200000, 8, 4, 10 ),
('2025-10-28', 'finalizada', 23, 200000, 9, 4, 10 );

INSERT INTO CheckIn (FechaHora, idReserva, idEmpleadoAdmin) VALUES
('2025-11-05', 4, 10),
('2025-11-05', 7, 10),
('2025-11-05', 8, 10),
('2025-11-05', 9, 10);



GO
































