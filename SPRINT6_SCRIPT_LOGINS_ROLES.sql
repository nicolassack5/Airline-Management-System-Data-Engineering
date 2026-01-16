------------------------------------------------------------
-- INGENIERÍA DE DATOS 1
-- SEMANA 6: LOGINS, USUARIOS Y ROLES
-- CUATRIMESTRE: 2do - AÑO: 2025
-- DOCENTES: Lic. Gustavo E. Escandell, Arenas Gustavo
-- TURNO: NOCHE
-- ESTUDIANTES: Lautaro Marotta (1207788), Tomas Ballester (1149790),
--              Lucca Di Lello, Joaquín Seita (1165187),
--              Gabriel Nicolás Sack (1154588)
------------------------------------------------------------

USE master;
GO

PRINT '=== INICIANDO CONFIGURACIÓN DE SEGURIDAD ===';
GO

------------------------------------------------------------
-- PARTE 1: ELIMINACIÓN DE LOGINS Y USUARIOS EXISTENTES
------------------------------------------------------------
-- Asegurarse de que no existan logins previos

USE EXA_1t_BDI_21;
GO

-- Eliminar usuarios de la base de datos si existen
IF DATABASE_PRINCIPAL_ID('Usuario_Administrador') IS NOT NULL
    DROP USER Usuario_Administrador;
IF DATABASE_PRINCIPAL_ID('Usuario_Gerente') IS NOT NULL
    DROP USER Usuario_Gerente;
IF DATABASE_PRINCIPAL_ID('Usuario_Empleado') IS NOT NULL
    DROP USER Usuario_Empleado;
IF DATABASE_PRINCIPAL_ID('Usuario_Cliente') IS NOT NULL
    DROP USER Usuario_Cliente;
GO

USE master;
GO

-- Eliminar logins del servidor si existen
IF EXISTS (SELECT * FROM sys.server_principals WHERE name = 'Login_Administrador')
    DROP LOGIN Login_Administrador;
IF EXISTS (SELECT * FROM sys.server_principals WHERE name = 'Login_Gerente')
    DROP LOGIN Login_Gerente;
IF EXISTS (SELECT * FROM sys.server_principals WHERE name = 'Login_Empleado')
    DROP LOGIN Login_Empleado;
IF EXISTS (SELECT * FROM sys.server_principals WHERE name = 'Login_Cliente')
    DROP LOGIN Login_Cliente;
GO

PRINT 'Logins y usuarios previos eliminados';
GO

------------------------------------------------------------
-- PARTE 2: CREACIÓN DE LOGINS EN EL SERVIDOR
------------------------------------------------------------
-- Los logins permiten la autenticación a nivel de servidor SQL Server

-- Login para Administradores del Sistema
CREATE LOGIN Login_Administrador
WITH PASSWORD = 'Admin2025!Secure',
     CHECK_POLICY = ON,
     CHECK_EXPIRATION = OFF;
GO

-- Login para Gerentes
CREATE LOGIN Login_Gerente
WITH PASSWORD = 'Gerente2025!Pass',
     CHECK_POLICY = ON,
     CHECK_EXPIRATION = OFF;
GO

-- Login para Empleados
CREATE LOGIN Login_Empleado
WITH PASSWORD = 'Empleado2025!Key',
     CHECK_POLICY = ON,
     CHECK_EXPIRATION = OFF;
GO

-- Login para Clientes (acceso limitado)
CREATE LOGIN Login_Cliente
WITH PASSWORD = 'Cliente2025!Access',
     CHECK_POLICY = ON,
     CHECK_EXPIRATION = OFF;
GO

PRINT '4 Logins creados en el servidor';
GO

------------------------------------------------------------
-- PARTE 3: CREACIÓN DE USUARIOS EN LA BASE DE DATOS
------------------------------------------------------------
USE EXA_1t_BDI_21;
GO

-- Usuario Administrador
CREATE USER Usuario_Administrador FOR LOGIN Login_Administrador;
GO

-- Usuario Gerente
CREATE USER Usuario_Gerente FOR LOGIN Login_Gerente;
GO

-- Usuario Empleado
CREATE USER Usuario_Empleado FOR LOGIN Login_Empleado;
GO

-- Usuario Cliente
CREATE USER Usuario_Cliente FOR LOGIN Login_Cliente;
GO

PRINT '4 Usuarios creados en la base de datos';
GO

------------------------------------------------------------
-- PARTE 4: CREACIÓN DE ROLES PERSONALIZADOS
------------------------------------------------------------
-- Los roles agrupan permisos específicos según el tipo de usuario

-- Rol para Administradores del Sistema
IF DATABASE_PRINCIPAL_ID('Rol_Administrador') IS NOT NULL
    DROP ROLE Rol_Administrador;
GO

CREATE ROLE Rol_Administrador;
GO

-- Rol para Gerencia (acceso a reportes y vistas)
IF DATABASE_PRINCIPAL_ID('Rol_Gerente') IS NOT NULL
    DROP ROLE Rol_Gerente;
GO

CREATE ROLE Rol_Gerente;
GO

-- Rol para Empleados (operaciones diarias)
IF DATABASE_PRINCIPAL_ID('Rol_Empleado') IS NOT NULL
    DROP ROLE Rol_Empleado;
GO

CREATE ROLE Rol_Empleado;
GO

-- Rol para Clientes (consultas limitadas)
IF DATABASE_PRINCIPAL_ID('Rol_Cliente') IS NOT NULL
    DROP ROLE Rol_Cliente;
GO

CREATE ROLE Rol_Cliente;
GO

PRINT '4 Roles personalizados creados';
GO

------------------------------------------------------------
-- PARTE 5: ASIGNACIÓN DE USUARIOS A ROLES
------------------------------------------------------------

-- Asignar Usuario_Administrador al Rol_Administrador
ALTER ROLE Rol_Administrador ADD MEMBER Usuario_Administrador;
GO

-- Asignar Usuario_Gerente al Rol_Gerente
ALTER ROLE Rol_Gerente ADD MEMBER Usuario_Gerente;
GO

-- Asignar Usuario_Empleado al Rol_Empleado
ALTER ROLE Rol_Empleado ADD MEMBER Usuario_Empleado;
GO

-- Asignar Usuario_Cliente al Rol_Cliente
ALTER ROLE Rol_Cliente ADD MEMBER Usuario_Cliente;
GO

PRINT 'Usuarios asignados a sus roles correspondientes';
GO

------------------------------------------------------------
-- PARTE 6: CONFIGURACIÓN DE PERMISOS - ROL ADMINISTRADOR
------------------------------------------------------------
-- El administrador tiene control total sobre la base de datos

-- Permisos completos sobre la base de datos
GRANT CONTROL ON DATABASE::EXA_1t_BDI_21 TO Rol_Administrador;

-- Permisos sobre todas las tablas
GRANT SELECT, INSERT, UPDATE, DELETE ON SCHEMA::dbo TO Rol_Administrador;

-- Permisos para crear objetos
GRANT CREATE TABLE TO Rol_Administrador;
GRANT CREATE VIEW TO Rol_Administrador;
GRANT CREATE PROCEDURE TO Rol_Administrador;

-- Permisos para ejecutar procedimientos
GRANT EXECUTE ON SCHEMA::dbo TO Rol_Administrador;

-- Permisos para alterar objetos
GRANT ALTER ANY SCHEMA TO Rol_Administrador;

PRINT 'Permisos de ADMINISTRADOR configurados (Control Total)';
GO

------------------------------------------------------------
-- PARTE 7: CONFIGURACIÓN DE PERMISOS - ROL GERENTE
------------------------------------------------------------
-- El gerente tiene acceso de lectura amplio y puede ejecutar reportes

-- Permisos de lectura en todas las tablas
GRANT SELECT ON SCHEMA::dbo TO Rol_Gerente;

-- Permisos específicos de lectura/escritura en tablas de reportes
GRANT SELECT, INSERT, UPDATE ON Reportes TO Rol_Gerente;
GRANT SELECT, INSERT, UPDATE ON AeropuertosRelReportes TO Rol_Gerente;

-- Acceso a todas las vistas
GRANT SELECT ON V_InfoCompletaClientes TO Rol_Gerente;
GRANT SELECT ON V_VuelosProgramados TO Rol_Gerente;
GRANT SELECT ON V_ReservasActivas TO Rol_Gerente;
GRANT SELECT ON V_TripulacionPorVuelo TO Rol_Gerente;
GRANT SELECT ON V_EstadisticasVuelos TO Rol_Gerente;
GRANT SELECT ON V_EquipajePorCliente TO Rol_Gerente;
GRANT SELECT ON V_HistorialReservasCliente TO Rol_Gerente;
GRANT SELECT ON V_InfoCompletaEmpleados TO Rol_Gerente;

-- Permisos para ejecutar procedimientos de reportes
GRANT EXECUTE ON SP_ReporteOcupacionMensual TO Rol_Gerente;
GRANT EXECUTE ON SP_ReporteIngresosPorRuta TO Rol_Gerente;
GRANT EXECUTE ON SP_ClientesFrecuentes TO Rol_Gerente;
GRANT EXECUTE ON SP_ObtenerDisponibilidadVuelo TO Rol_Gerente;
GRANT EXECUTE ON SP_ConsultarHistorialCliente TO Rol_Gerente;

-- Permiso de lectura en tablas específicas para análisis
GRANT SELECT ON Vuelos TO Rol_Gerente;
GRANT SELECT ON Reservas TO Rol_Gerente;
GRANT SELECT ON Clientes TO Rol_Gerente;
GRANT SELECT ON Personas TO Rol_Gerente;
GRANT SELECT ON Aviones TO Rol_Gerente;
GRANT SELECT ON Aeropuertos TO Rol_Gerente;

PRINT 'Permisos de GERENTE configurados (Lectura amplia + Reportes)';
GO

------------------------------------------------------------
-- PARTE 8: CONFIGURACIÓN DE PERMISOS - ROL EMPLEADO
------------------------------------------------------------
-- El empleado puede gestionar operaciones diarias: reservas, check-in, equipaje

-- Permisos de lectura en tablas principales
GRANT SELECT ON Clientes TO Rol_Empleado;
GRANT SELECT ON Personas TO Rol_Empleado;
GRANT SELECT ON Vuelos TO Rol_Empleado;
GRANT SELECT ON Aeropuertos TO Rol_Empleado;
GRANT SELECT ON Aviones TO Rol_Empleado;
GRANT SELECT ON Reservas TO Rol_Empleado;
GRANT SELECT ON Equipaje TO Rol_Empleado;
GRANT SELECT ON CheckIn TO Rol_Empleado;
GRANT SELECT ON Empleados TO Rol_Empleado;
GRANT SELECT ON Tripulacion TO Rol_Empleado;
GRANT SELECT ON Asientos TO Rol_Empleado;

-- Permisos de escritura en operaciones específicas
GRANT INSERT, UPDATE ON Reservas TO Rol_Empleado;
GRANT INSERT, UPDATE ON Equipaje TO Rol_Empleado;
GRANT INSERT ON CheckIn TO Rol_Empleado;
GRANT UPDATE ON Vuelos TO Rol_Empleado; -- Solo actualizar estado

-- Acceso a vistas operativas
GRANT SELECT ON V_InfoCompletaClientes TO Rol_Empleado;
GRANT SELECT ON V_VuelosProgramados TO Rol_Empleado;
GRANT SELECT ON V_ReservasActivas TO Rol_Empleado;
GRANT SELECT ON V_EquipajePorCliente TO Rol_Empleado;
GRANT SELECT ON V_TripulacionPorVuelo TO Rol_Empleado;

-- Permisos para ejecutar procedimientos operativos
GRANT EXECUTE ON SP_RegistrarCliente TO Rol_Empleado;
GRANT EXECUTE ON SP_CrearReserva TO Rol_Empleado;
GRANT EXECUTE ON SP_CancelarReserva TO Rol_Empleado;
GRANT EXECUTE ON SP_RealizarCheckIn TO Rol_Empleado;
GRANT EXECUTE ON SP_RegistrarEquipaje TO Rol_Empleado;
GRANT EXECUTE ON SP_ActualizarEstadoVuelo TO Rol_Empleado;
GRANT EXECUTE ON SP_ObtenerDisponibilidadVuelo TO Rol_Empleado;
GRANT EXECUTE ON SP_ConsultarHistorialCliente TO Rol_Empleado;

-- Permiso para reprogramar vuelos
GRANT EXECUTE ON SP_ReprogramarVuelo TO Rol_Empleado;

PRINT 'Permisos de EMPLEADO configurados (Operaciones diarias)';
GO

------------------------------------------------------------
-- PARTE 9: CONFIGURACIÓN DE PERMISOS - ROL CLIENTE
------------------------------------------------------------
-- El cliente tiene acceso muy limitado, solo a su propia información

-- Permisos mínimos de lectura
GRANT SELECT ON V_VuelosProgramados TO Rol_Cliente;

-- Los clientes NO pueden ver todas las reservas, solo las propias
-- (esto requeriría filtros adicionales o vistas personalizadas 
--- por cliente, no sabemos bien como hacerlo)

-- Permisos limitados de lectura en tablas públicas
GRANT SELECT ON Aeropuertos TO Rol_Cliente;

-- Denegar acceso a tablas sensibles
DENY SELECT ON Empleados TO Rol_Cliente;
DENY SELECT ON Gerencia TO Rol_Cliente;
DENY SELECT ON Tripulacion TO Rol_Cliente;
DENY SELECT ON Reportes TO Rol_Cliente;

-- Denegar ejecución de procedimientos administrativos
DENY EXECUTE ON SP_CrearVuelo TO Rol_Cliente;
DENY EXECUTE ON SP_AsignarTripulacion TO Rol_Cliente;
DENY EXECUTE ON SP_ActualizarMantenimientoAvion TO Rol_Cliente;
DENY EXECUTE ON SP_ActualizarEstadoVuelo TO Rol_Cliente;

PRINT 'Permisos de CLIENTE configurados';
GO

------------------------------------------------------------
-- PARTE 10: PERMISOS ADICIONALES Y SEGURIDAD
------------------------------------------------------------

-- Denegar permisos peligrosos a roles no administrativos
DENY CREATE TABLE TO Rol_Gerente;
DENY CREATE TABLE TO Rol_Empleado;
DENY CREATE TABLE TO Rol_Cliente;

DENY ALTER ANY SCHEMA TO Rol_Gerente;
DENY ALTER ANY SCHEMA TO Rol_Empleado;
DENY ALTER ANY SCHEMA TO Rol_Cliente;

DENY DROP ON SCHEMA::dbo TO Rol_Gerente;
DENY DROP ON SCHEMA::dbo TO Rol_Empleado;
DENY DROP ON SCHEMA::dbo TO Rol_Cliente;

-- Proteger procedimientos críticos
DENY EXECUTE ON SP_ActualizarMantenimientoAvion TO Rol_Cliente;
DENY EXECUTE ON SP_ActualizarMantenimientoAvion TO Rol_Empleado;

PRINT 'Restricciones de seguridad aplicadas';
GO
