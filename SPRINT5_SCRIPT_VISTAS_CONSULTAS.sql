------------------------------------------------------------
-- INGENIERÍA DE DATOS 1
-- SEMANA 5: CONSULTAS Y VISTAS
-- CUATRIMESTRE: 2do - AÑO: 2025
-- DOCENTES: Lic. Gustavo E. Escandell, Arenas Gustavo
-- TURNO: NOCHE
-- ESTUDIANTES: Lautaro Marotta (1207788), Tomas Ballester (1149790),
--              Lucca Di Lello, Joaquín Seita (1165187),
--              Gabriel Nicolás Sack (1154588)
------------------------------------------------------------


USE EXA_1t_BDI_21;
GO


------------------------------------------------------------
-- PARTE 1: VISTAS (Mínimo 20)
------------------------------------------------------------
-- Las vistas simplifican la recuperación de datos y encapsulan
-- lógica de negocio compleja en objetos reutilizables.
------------------------------------------------------------


------------------------------------------------------------
-- VISTA 1: Información Completa de Clientes
------------------------------------------------------------
-- Propósito: Consolidar toda la información personal de los clientes
--            incluyendo sus datos de contacto.
-- Utilidad: Facilita consultas del área de atención al cliente y
--           permite acceso rápido a información del pasajero.
------------------------------------------------------------
IF OBJECT_ID('dbo.V_InfoCompletaClientes', 'V') IS NOT NULL
   DROP VIEW dbo.V_InfoCompletaClientes;
GO


CREATE VIEW dbo.V_InfoCompletaClientes AS
SELECT
   c.idCliente,
   p.idPersona,
   p.DNI,
   p.Nombre,
   p.Apellido,
   p.FechaNacimiento,
   DATEDIFF(YEAR, p.FechaNacimiento, GETDATE()) AS Edad,
   p.Email,
   p.Telefono
FROM Clientes c
JOIN Personas p ON c.idPersona = p.idPersona;
GO


-- Ejemplo de uso:
SELECT * FROM dbo.V_InfoCompletaClientes;
GO




------------------------------------------------------------
-- VISTA 2: Vuelos Programados con Detalles Completos
------------------------------------------------------------
-- Propósito: Mostrar todos los vuelos programados con información
--            completa de origen, destino y aeronave asignada.
-- Utilidad: Panel de control para operaciones y planificación de vuelos.
--           Permite ver rápidamente la agenda de vuelos próximos.
------------------------------------------------------------
IF OBJECT_ID('dbo.V_VuelosProgramados', 'V') IS NOT NULL
   DROP VIEW dbo.V_VuelosProgramados;
GO


CREATE VIEW dbo.V_VuelosProgramados AS
SELECT
   v.idVuelo,
   v.NumVuelo,
   v.Fecha,
   v.FechaHorarioInicio AS HoraSalida,
   v.FechaHorarioFin AS HoraLlegada,
   aorigen.idAeropuerto AS CodigoOrigen,
   aorigen.Nombre AS AeropuertoOrigen,
   aorigen.Ubicacion AS CiudadOrigen,
   adestino.idAeropuerto AS CodigoDestino,
   adestino.Nombre AS AeropuertoDestino,
   adestino.Ubicacion AS CiudadDestino,
   av.Nombre AS NombreAvion,
   av.Modelo AS ModeloAvion,
   av.Capacidad AS CapacidadAvion,
   av.EstadoMantenimiento
FROM Vuelos v
JOIN Aeropuertos aorigen ON v.idAeropuertoOrigen = aorigen.idAeropuerto
JOIN Aeropuertos adestino ON v.idAeropuertoDestino = adestino.idAeropuerto
JOIN Aviones av ON v.idAvion = av.idAvion
WHERE v.EstadoVuelo = 'programado';
GO


-- Ejemplo de uso:
SELECT * FROM dbo.V_VuelosProgramados ORDER BY Fecha, HoraSalida;
GO




------------------------------------------------------------
-- VISTA 3: Reservas Activas por Cliente
------------------------------------------------------------
-- Propósito: Mostrar todas las reservas activas con información del
--            vuelo y el cliente que realizó la reserva.
-- Utilidad: Permite al área de atención al cliente consultar rápidamente
--           las reservas vigentes y ayudar a los pasajeros.
------------------------------------------------------------
IF OBJECT_ID('dbo.V_ReservasActivas', 'V') IS NOT NULL
   DROP VIEW dbo.V_ReservasActivas;
GO


CREATE VIEW dbo.V_ReservasActivas AS
SELECT
   r.idReserva,
   r.FechaReserva,
   p.DNI AS DNICliente,
   p.Nombre + ' ' + p.Apellido AS NombreCompleto,
   p.Email,
   p.Telefono,
   v.NumVuelo,
   v.Fecha AS FechaVuelo,
   v.FechaHorarioInicio AS HoraSalida,
   aorigen.Nombre AS Origen,
   adestino.Nombre AS Destino,
   r.Asiento,
   r.Precio,
   r.EstadoReserva
FROM Reservas r
JOIN Clientes c ON r.idCliente = c.idCliente
JOIN Personas p ON c.idPersona = p.idPersona
JOIN Vuelos v ON r.idVuelo = v.idVuelo
JOIN Aeropuertos aorigen ON v.idAeropuertoOrigen = aorigen.idAeropuerto
JOIN Aeropuertos adestino ON v.idAeropuertoDestino = adestino.idAeropuerto
WHERE r.EstadoReserva = 'activa';
GO


-- Ejemplo de uso:
SELECT * FROM dbo.V_ReservasActivas ORDER BY FechaVuelo;
GO




------------------------------------------------------------
-- VISTA 4: Tripulación Completa por Vuelo
------------------------------------------------------------
-- Propósito: Mostrar toda la tripulación asignada a cada vuelo,
--            incluyendo pilotos, copilotos y auxiliares.
-- Utilidad: Control operativo para verificar que cada vuelo tenga
--           la tripulación completa asignada antes del despegue.
------------------------------------------------------------
IF OBJECT_ID('dbo.V_TripulacionPorVuelo', 'V') IS NOT NULL
   DROP VIEW dbo.V_TripulacionPorVuelo;
GO


CREATE VIEW dbo.V_TripulacionPorVuelo AS
SELECT
   v.idVuelo,
   v.NumVuelo,
   v.Fecha AS FechaVuelo,
   v.FechaHorarioInicio AS HoraSalida,
   aorigen.Nombre AS Origen,
   adestino.Nombre AS Destino,
   p.DNI,
   p.Nombre + ' ' + p.Apellido AS NombreCompleto,
   trv.RolEnVuelo,
   t.Rol AS RolBase,
   trv.FechaAsignacion,
   CASE
       WHEN t.Rol = 'piloto' THEN pi.Licencia
       WHEN t.Rol = 'copiloto' THEN co.Licencia
       ELSE 'N/A'
   END AS Licencia,
   CASE
       WHEN t.Rol = 'piloto' THEN pi.HorasVueloPiloto
       WHEN t.Rol = 'copiloto' THEN co.HorasVueloCopiloto
       ELSE NULL
   END AS HorasVuelo
FROM Vuelos v
JOIN Aeropuertos aorigen ON v.idAeropuertoOrigen = aorigen.idAeropuerto
JOIN Aeropuertos adestino ON v.idAeropuertoDestino = adestino.idAeropuerto
JOIN TripulacionRelVuelos trv ON v.idVuelo = trv.idVuelo
JOIN Tripulacion t ON trv.idTripulacion = t.idTripulante
JOIN Empleados e ON t.idEmpleado = e.idEmpleado
JOIN Personas p ON e.idPersona = p.idPersona
LEFT JOIN Pilotos pi ON t.idTripulante = pi.idTripulante
LEFT JOIN Copilotos co ON t.idTripulante = co.idTripulante;
GO


-- Ejemplo de uso:
SELECT * FROM dbo.V_TripulacionPorVuelo WHERE NumVuelo = 'AR101';
GO




------------------------------------------------------------
-- VISTA 5: Estadísticas de Ocupación y Facturación
------------------------------------------------------------
-- Propósito: Proporcionar métricas de negocio por vuelo incluyendo
--            ocupación, ingresos y disponibilidad de asientos.
-- Utilidad: Dashboard gerencial para análisis de rentabilidad y
--           toma de decisiones sobre precios y rutas.
------------------------------------------------------------
IF OBJECT_ID('dbo.V_EstadisticasVuelos', 'V') IS NOT NULL
   DROP VIEW dbo.V_EstadisticasVuelos;
GO


CREATE VIEW dbo.V_EstadisticasVuelos AS
SELECT
   v.idVuelo,
   v.NumVuelo,
   v.Fecha AS FechaVuelo,
   aorigen.Ubicacion AS CiudadOrigen,
   adestino.Ubicacion AS CiudadDestino,
   av.Capacidad AS CapacidadTotal,
   COUNT(r.idReserva) AS ReservasRealizadas,
   COUNT(CASE WHEN r.EstadoReserva = 'activa' THEN 1 END) AS ReservasActivas,
   COUNT(CASE WHEN r.EstadoReserva = 'cancelada' THEN 1 END) AS ReservasCanceladas,
   av.Capacidad - COUNT(CASE WHEN r.EstadoReserva = 'activa' THEN 1 END) AS AsientosDisponibles,
   CAST(ROUND(
       (COUNT(CASE WHEN r.EstadoReserva = 'activa' THEN 1 END) * 100.0) /
       NULLIF(av.Capacidad, 0), 2
   ) AS DECIMAL(5,2)) AS PorcentajeOcupacion,
   SUM(CASE WHEN r.EstadoReserva IN ('activa', 'finalizada') THEN r.Precio ELSE 0 END) AS IngresoTotal,
   AVG(CASE WHEN r.EstadoReserva IN ('activa', 'finalizada') THEN r.Precio END) AS PrecioPromedio,
   v.EstadoVuelo
FROM Vuelos v
JOIN Aeropuertos aorigen ON v.idAeropuertoOrigen = aorigen.idAeropuerto
JOIN Aeropuertos adestino ON v.idAeropuertoDestino = adestino.idAeropuerto
JOIN Aviones av ON v.idAvion = av.idAvion
LEFT JOIN Reservas r ON v.idVuelo = r.idVuelo
GROUP BY
   v.idVuelo, v.NumVuelo, v.Fecha, v.EstadoVuelo,
   aorigen.Ubicacion, adestino.Ubicacion,
   av.Capacidad;
GO


-- Ejemplo de uso:
SELECT * FROM dbo.V_EstadisticasVuelos
ORDER BY PorcentajeOcupacion DESC;
GO


------------------------------------------------------------
-- VISTA 6: Equipaje por Cliente y Vuelo
------------------------------------------------------------
-- Propósito: Mostrar el equipaje asociado a cada cliente con detalles
--            del vuelo correspondiente.
-- Utilidad: Control de equipaje en check-in y seguimiento de maletas
--           durante el proceso de embarque.
------------------------------------------------------------
IF OBJECT_ID('dbo.V_EquipajePorCliente', 'V') IS NOT NULL
   DROP VIEW dbo.V_EquipajePorCliente;
GO


CREATE VIEW dbo.V_EquipajePorCliente AS
SELECT
   eq.idEquipaje,
   p.DNI,
   p.Nombre + ' ' + p.Apellido AS NombreCliente,
   p.Telefono,
   eq.Tipo AS TipoEquipaje,
   eq.Peso,
   r.idReserva,
   v.NumVuelo,
   v.Fecha AS FechaVuelo,
   aorigen.Nombre AS Origen,
   adestino.Nombre AS Destino,
   r.EstadoReserva
FROM Equipaje eq
JOIN Clientes c ON eq.idCliente = c.idCliente
JOIN Personas p ON c.idPersona = p.idPersona
LEFT JOIN Reservas r ON c.idCliente = r.idCliente
LEFT JOIN Vuelos v ON r.idVuelo = v.idVuelo
LEFT JOIN Aeropuertos aorigen ON v.idAeropuertoOrigen = aorigen.idAeropuerto
LEFT JOIN Aeropuertos adestino ON v.idAeropuertoDestino = adestino.idAeropuerto;
GO


-- Ejemplo de uso:
SELECT * FROM dbo.V_EquipajePorCliente WHERE EstadoReserva = 'activa';
GO




------------------------------------------------------------
-- VISTA 7: Historial Completo de Reservas por Cliente
------------------------------------------------------------
-- Propósito: Mostrar el historial completo de reservas de cada cliente
--            incluyendo todas las reservas (activas, canceladas, finalizadas).
-- Utilidad: Análisis de clientes frecuentes y comportamiento de compra.
------------------------------------------------------------
IF OBJECT_ID('dbo.V_HistorialReservasCliente', 'V') IS NOT NULL
   DROP VIEW dbo.V_HistorialReservasCliente;
GO


CREATE VIEW dbo.V_HistorialReservasCliente AS
SELECT
   c.idCliente,
   p.DNI,
   p.Nombre + ' ' + p.Apellido AS NombreCliente,
   p.Email,
   r.idReserva,
   r.FechaReserva,
   v.NumVuelo,
   v.Fecha AS FechaVuelo,
   aorigen.Ubicacion AS Origen,
   adestino.Ubicacion AS Destino,
   r.Asiento,
   r.Precio,
   r.EstadoReserva,
   CASE
       WHEN ch.idCheckIn IS NOT NULL THEN 'Sí'
       ELSE 'No'
   END AS CheckInRealizado
FROM Clientes c
JOIN Personas p ON c.idPersona = p.idPersona
JOIN Reservas r ON c.idCliente = r.idCliente
JOIN Vuelos v ON r.idVuelo = v.idVuelo
JOIN Aeropuertos aorigen ON v.idAeropuertoOrigen = aorigen.idAeropuerto
JOIN Aeropuertos adestino ON v.idAeropuertoDestino = adestino.idAeropuerto
LEFT JOIN CheckIn ch ON r.idReserva = ch.idReserva;
GO


-- Ejemplo de uso:
SELECT * FROM dbo.V_HistorialReservasCliente ORDER BY FechaReserva DESC;
GO




------------------------------------------------------------
-- VISTA 8: Empleados con Información Completa
------------------------------------------------------------
-- Propósito: Consolidar información de todos los empleados con su
--            puesto, área y datos personales.
-- Utilidad: Gestión de recursos humanos y consultas administrativas.
------------------------------------------------------------
IF OBJECT_ID('dbo.V_InfoCompletaEmpleados', 'V') IS NOT NULL
   DROP VIEW dbo.V_InfoCompletaEmpleados;
GO


CREATE VIEW dbo.V_InfoCompletaEmpleados AS
SELECT
   e.idEmpleado,
   p.DNI,
   p.Nombre,
   p.Apellido,
   p.Nombre + ' ' + p.Apellido AS NombreCompleto,
   p.FechaNacimiento,
   DATEDIFF(YEAR, p.FechaNacimiento, GETDATE()) AS Edad,
   p.Email,
   p.Telefono,
   pu.nombrePuesto AS Puesto,
   e.Area,
   CASE
       WHEN g.idGerente IS NOT NULL THEN 'Gerente'
       WHEN t.idTripulante IS NOT NULL THEN 'Tripulación'
       WHEN adv.idAdmin IS NOT NULL THEN 'Administrador de Vuelo'
       WHEN ge.idGestorEquipaje IS NOT NULL THEN 'Gestor de Equipaje'
       WHEN ac.idAtencionCliente IS NOT NULL THEN 'Atención al Cliente'
       ELSE 'Otro'
   END AS TipoEmpleado
FROM Empleados e
JOIN Personas p ON e.idPersona = p.idPersona
JOIN Puestos pu ON e.idPuesto = pu.idPuesto
LEFT JOIN Gerencia g ON e.idEmpleado = g.idEmpleado
LEFT JOIN Tripulacion t ON e.idEmpleado = t.idEmpleado
LEFT JOIN AdministradoresDeVuelo adv ON e.idEmpleado = adv.idEmpleado
LEFT JOIN GestoresDeEquipaje ge ON e.idEmpleado = ge.idEmpleado
LEFT JOIN AtencionAlCliente ac ON e.idEmpleado = ac.idEmpleado;
GO


-- Ejemplo de uso:
SELECT * FROM dbo.V_InfoCompletaEmpleados ORDER BY Area, Puesto;
GO




------------------------------------------------------------
-- VISTA 9: Pilotos y Copilotos con Experiencia
------------------------------------------------------------
-- Propósito: Listar todos los pilotos y copilotos con sus credenciales
--            y horas de vuelo.
-- Utilidad: Asignación de tripulación según experiencia y requisitos
--           del vuelo.
------------------------------------------------------------
IF OBJECT_ID('dbo.V_PilotosYCopilotos', 'V') IS NOT NULL
   DROP VIEW dbo.V_PilotosYCopilotos;
GO


CREATE VIEW dbo.V_PilotosYCopilotos AS
SELECT
   e.idEmpleado,
   p.DNI,
   p.Nombre + ' ' + p.Apellido AS NombreCompleto,
   p.Email,
   p.Telefono,
   t.Rol,
   CASE
       WHEN pi.idPiloto IS NOT NULL THEN pi.Licencia
       WHEN co.idCopiloto IS NOT NULL THEN co.Licencia
   END AS Licencia,
   CASE
       WHEN pi.idPiloto IS NOT NULL THEN pi.HorasVueloPiloto
       WHEN co.idCopiloto IS NOT NULL THEN co.HorasVueloCopiloto
   END AS HorasVuelo,
   CASE
       WHEN pi.HorasVueloPiloto >= 5000 OR co.HorasVueloCopiloto >= 3000 THEN 'Senior'
       WHEN pi.HorasVueloPiloto >= 3000 OR co.HorasVueloCopiloto >= 2000 THEN 'Semi-Senior'
       ELSE 'Junior'
   END AS NivelExperiencia
FROM Empleados e
JOIN Personas p ON e.idPersona = p.idPersona
JOIN Tripulacion t ON e.idEmpleado = t.idEmpleado
LEFT JOIN Pilotos pi ON t.idTripulante = pi.idTripulante
LEFT JOIN Copilotos co ON t.idTripulante = co.idTripulante
WHERE t.Rol IN ('piloto', 'copiloto');
GO


-- Ejemplo de uso:
SELECT * FROM dbo.V_PilotosYCopilotos ORDER BY HorasVuelo DESC;
GO




------------------------------------------------------------
-- VISTA 10: Aviones y su Estado de Mantenimiento
------------------------------------------------------------
-- Propósito: Mostrar todos los aviones con su información técnica
--            y próximos vuelos programados.
-- Utilidad: Planificación de mantenimiento y gestión de flota.
------------------------------------------------------------
IF OBJECT_ID('dbo.V_EstadoFlotaAviones', 'V') IS NOT NULL
   DROP VIEW dbo.V_EstadoFlotaAviones;
GO


CREATE VIEW dbo.V_EstadoFlotaAviones AS
SELECT
   av.idAvion,
   av.Nombre AS NombreAvion,
   av.Modelo,
   av.Capacidad,
   av.EstadoMantenimiento,
   COUNT(v.idVuelo) AS VuelosProgramados,
   MIN(v.Fecha) AS ProximoVuelo,
   MAX(v.Fecha) AS UltimoVueloProgramado,
   CASE
       WHEN av.EstadoMantenimiento = 'malo' THEN 'URGENTE: Requiere mantenimiento'
       WHEN av.EstadoMantenimiento = 'moderado' THEN 'Programar mantenimiento pronto'
       ELSE 'Estado óptimo'
   END AS AccionRecomendada
FROM Aviones av
LEFT JOIN Vuelos v ON av.idAvion = v.idAvion AND v.EstadoVuelo = 'programado'
GROUP BY av.idAvion, av.Nombre, av.Modelo, av.Capacidad, av.EstadoMantenimiento;
GO


-- Ejemplo de uso:
SELECT * FROM dbo.V_EstadoFlotaAviones ORDER BY EstadoMantenimiento DESC;
GO




------------------------------------------------------------
-- VISTA 11: Check-Ins Realizados
------------------------------------------------------------
-- Propósito: Mostrar todos los check-ins completados con información
--            del pasajero y vuelo.
-- Utilidad: Control de embarque y seguimiento de pasajeros confirmados.
------------------------------------------------------------
IF OBJECT_ID('dbo.V_CheckInsRealizados', 'V') IS NOT NULL
   DROP VIEW dbo.V_CheckInsRealizados;
GO


CREATE VIEW dbo.V_CheckInsRealizados AS
SELECT
   ch.idCheckIn,
   ch.FechaHora AS FechaHoraCheckIn,
   p.DNI,
   p.Nombre + ' ' + p.Apellido AS NombrePasajero,
   p.Email,
   v.NumVuelo,
   v.Fecha AS FechaVuelo,
   v.FechaHorarioInicio AS HoraSalida,
   aorigen.Nombre AS Origen,
   adestino.Nombre AS Destino,
   r.Asiento,
   pempleado.Nombre + ' ' + pempleado.Apellido AS EmpleadoQueAtendio,
   DATEDIFF(HOUR, ch.FechaHora, CAST(v.Fecha AS DATETIME) + CAST(v.FechaHorarioInicio AS DATETIME)) AS HorasAntesDespegue
FROM CheckIn ch
JOIN Reservas r ON ch.idReserva = r.idReserva
JOIN Clientes c ON r.idCliente = c.idCliente
JOIN Personas p ON c.idPersona = p.idPersona
JOIN Vuelos v ON r.idVuelo = v.idVuelo
JOIN Aeropuertos aorigen ON v.idAeropuertoOrigen = aorigen.idAeropuerto
JOIN Aeropuertos adestino ON v.idAeropuertoDestino = adestino.idAeropuerto
JOIN Empleados e ON ch.idEmpleadoAdmin = e.idEmpleado
JOIN Personas pempleado ON e.idPersona = pempleado.idPersona;
GO


-- Ejemplo de uso:
SELECT * FROM dbo.V_CheckInsRealizados ORDER BY FechaHoraCheckIn DESC;
GO




------------------------------------------------------------
-- VISTA 12: Rutas Más Populares
------------------------------------------------------------
-- Propósito: Analizar las rutas más demandadas por cantidad de reservas
--            e ingresos generados.
-- Utilidad: Estrategia comercial y planificación de nuevas rutas.
------------------------------------------------------------
IF OBJECT_ID('dbo.V_RutasPopulares', 'V') IS NOT NULL
   DROP VIEW dbo.V_RutasPopulares;
GO


CREATE VIEW dbo.V_RutasPopulares AS
SELECT
   aorigen.Ubicacion AS CiudadOrigen,
   adestino.Ubicacion AS CiudadDestino,
   aorigen.idAeropuerto + ' → ' + adestino.idAeropuerto AS CodigoRuta,
   COUNT(DISTINCT v.idVuelo) AS CantidadVuelos,
   COUNT(r.idReserva) AS TotalReservas,
   COUNT(CASE WHEN r.EstadoReserva = 'activa' THEN 1 END) AS ReservasActivas,
   COUNT(CASE WHEN r.EstadoReserva = 'cancelada' THEN 1 END) AS ReservasCanceladas,
   SUM(CASE WHEN r.EstadoReserva IN ('activa', 'finalizada') THEN r.Precio ELSE 0 END) AS IngresoTotal,
   AVG(CASE WHEN r.EstadoReserva IN ('activa', 'finalizada') THEN r.Precio END) AS PrecioPromedio,
   CAST(ROUND(
       (COUNT(CASE WHEN r.EstadoReserva = 'cancelada' THEN 1 END) * 100.0) /
       NULLIF(COUNT(r.idReserva), 0), 2
   ) AS DECIMAL(5,2)) AS PorcentajeCancelacion
FROM Vuelos v
JOIN Aeropuertos aorigen ON v.idAeropuertoOrigen = aorigen.idAeropuerto
JOIN Aeropuertos adestino ON v.idAeropuertoDestino = adestino.idAeropuerto
LEFT JOIN Reservas r ON v.idVuelo = r.idVuelo
GROUP BY
   aorigen.Ubicacion,
   adestino.Ubicacion,
   aorigen.idAeropuerto,
   adestino.idAeropuerto;
GO


-- Ejemplo de uso:
SELECT * FROM dbo.V_RutasPopulares ORDER BY IngresoTotal DESC;
GO




------------------------------------------------------------
-- VISTA 13: Gestores de Equipaje y su Actividad
------------------------------------------------------------
-- Propósito: Mostrar la actividad de cada gestor de equipaje con
--            cantidad de equipajes manejados.
-- Utilidad: Evaluación de desempeño y distribución de carga laboral.
------------------------------------------------------------
IF OBJECT_ID('dbo.V_ActividadGestoresEquipaje', 'V') IS NOT NULL
   DROP VIEW dbo.V_ActividadGestoresEquipaje;
GO


CREATE VIEW dbo.V_ActividadGestoresEquipaje AS
SELECT
   ge.idGestorEquipaje,
   p.DNI,
   p.Nombre + ' ' + p.Apellido AS NombreGestor,
   ge.Turno,
   ge.CertificacionSeguridad,
   COUNT(gee.idEquipaje) AS EquipajesMaejados,
   SUM(eq.Peso) AS PesoTotalManejado,
   AVG(eq.Peso) AS PesoPromedio,
   COUNT(CASE WHEN gee.Observaciones LIKE '%frágil%' THEN 1 END) AS EquipajesFragiles,
   COUNT(CASE WHEN gee.Observaciones LIKE '%prioritario%' THEN 1 END) AS EquipajesPrioritarios
FROM GestoresDeEquipaje ge
JOIN Empleados e ON ge.idEmpleado = e.idEmpleado
JOIN Personas p ON e.idPersona = p.idPersona
LEFT JOIN GestoresEquipajeRelEquipaje gee ON ge.idGestorEquipaje = gee.idGestorEquipaje
LEFT JOIN Equipaje eq ON gee.idEquipaje = eq.idEquipaje
GROUP BY
   ge.idGestorEquipaje,
   p.DNI,
   p.Nombre,
   p.Apellido,
   ge.Turno,
   ge.CertificacionSeguridad;
GO


-- Ejemplo de uso:
SELECT * FROM dbo.V_ActividadGestoresEquipaje ORDER BY EquipajesMaejados DESC;
GO




------------------------------------------------------------
-- VISTA 14: Administradores de Vuelo y su Carga de Trabajo
------------------------------------------------------------
-- Propósito: Analizar la distribución de vuelos entre administradores
--            y su carga de trabajo.
-- Utilidad: Balanceo de carga y asignación eficiente de recursos.
------------------------------------------------------------
IF OBJECT_ID('dbo.V_CargaTrabajoAdministradores', 'V') IS NOT NULL
   DROP VIEW dbo.V_CargaTrabajoAdministradores;
GO


CREATE VIEW dbo.V_CargaTrabajoAdministradores AS
SELECT
   adv.idAdmin,
   p.DNI,
   p.Nombre + ' ' + p.Apellido AS NombreAdministrador,
   p.Email,
   COUNT(DISTINCT avr.idVuelo) AS VuelosAsignados,
   COUNT(DISTINCT r.idReserva) AS ReservasGestionadas,
   COUNT(DISTINCT ch.idCheckIn) AS CheckInsRealizados,
   MIN(avr.FechaAsignacion) AS PrimeraAsignacion,
   MAX(avr.FechaAsignacion) AS UltimaAsignacion
FROM AdministradoresDeVuelo adv
JOIN Empleados e ON adv.idEmpleado = e.idEmpleado
JOIN Personas p ON e.idPersona = p.idPersona
LEFT JOIN AdminVuelosRelVuelos avr ON adv.idAdmin = avr.idAdminVuelo
LEFT JOIN Reservas r ON e.idEmpleado = r.idEmpleadoAdmin
LEFT JOIN CheckIn ch ON e.idEmpleado = ch.idEmpleadoAdmin
GROUP BY
   adv.idAdmin,
   p.DNI,
   p.Nombre,
   p.Apellido,
   p.Email;
GO


-- Ejemplo de uso:
SELECT * FROM dbo.V_CargaTrabajoAdministradores ORDER BY VuelosAsignados DESC;
GO




------------------------------------------------------------
-- VISTA 15: Pasajeros Frecuentes
------------------------------------------------------------
-- Propósito: Identificar clientes frecuentes basándose en cantidad
--            de vuelos y gasto total.
-- Utilidad: Programas de fidelización y marketing dirigido.
------------------------------------------------------------
IF OBJECT_ID('dbo.V_PasajerosFrecuentes', 'V') IS NOT NULL
   DROP VIEW dbo.V_PasajerosFrecuentes;
GO


CREATE VIEW dbo.V_PasajerosFrecuentes AS
SELECT
   c.idCliente,
   p.DNI,
   p.Nombre + ' ' + p.Apellido AS NombreCliente,
   p.Email,
   p.Telefono,
   COUNT(r.idReserva) AS TotalReservas,
   COUNT(CASE WHEN r.EstadoReserva = 'finalizada' THEN 1 END) AS VuelosCompletados,
   COUNT(CASE WHEN r.EstadoReserva = 'activa' THEN 1 END) AS VuelosPendientes,
   COUNT(CASE WHEN r.EstadoReserva = 'cancelada' THEN 1 END) AS VuelosCancelados,
   SUM(CASE WHEN r.EstadoReserva IN ('activa', 'finalizada') THEN r.Precio ELSE 0 END) AS GastoTotal,
   AVG(CASE WHEN r.EstadoReserva IN ('activa', 'finalizada') THEN r.Precio END) AS GastoPromedio,
   MIN(r.FechaReserva) AS PrimeraReserva,
   MAX(r.FechaReserva) AS UltimaReserva,
   CASE
       WHEN COUNT(CASE WHEN r.EstadoReserva = 'finalizada' THEN 1 END) >= 10 THEN 'VIP'
       WHEN COUNT(CASE WHEN r.EstadoReserva = 'finalizada' THEN 1 END) >= 5 THEN 'Gold'
       WHEN COUNT(CASE WHEN r.EstadoReserva = 'finalizada' THEN 1 END) >= 2 THEN 'Silver'
       ELSE 'Standard'
   END AS CategoriaFidelidad
FROM Clientes c
JOIN Personas p ON c.idPersona = p.idPersona
LEFT JOIN Reservas r ON c.idCliente = r.idCliente
GROUP BY
   c.idCliente,
   p.DNI,
   p.Nombre,
   p.Apellido,
   p.Email,
   p.Telefono;
GO


-- Ejemplo de uso:
SELECT * FROM dbo.V_PasajerosFrecuentes
WHERE VuelosCompletados > 0
ORDER BY GastoTotal DESC;
GO




------------------------------------------------------------
-- VISTA 16: Vuelos Cancelados con Motivos
------------------------------------------------------------
-- Propósito: Registrar todos los vuelos cancelados para análisis
--            de causas y mejora operativa.
-- Utilidad: Análisis de calidad de servicio y prevención de cancelaciones.
------------------------------------------------------------
IF OBJECT_ID('dbo.V_VuelosCancelados', 'V') IS NOT NULL
   DROP VIEW dbo.V_VuelosCancelados;
GO


CREATE VIEW dbo.V_VuelosCancelados AS
SELECT
   v.idVuelo,
   v.NumVuelo,
   v.Fecha AS FechaVuelo,
   v.FechaHorarioInicio AS HoraSalida,
   aorigen.Nombre AS Origen,
   aorigen.Ubicacion AS CiudadOrigen,
   adestino.Nombre AS Destino,
   adestino.Ubicacion AS CiudadDestino,
   av.Nombre AS Avion,
   av.Modelo,
   av.EstadoMantenimiento,
   COUNT(r.idReserva) AS ReservasAfectadas,
   SUM(CASE WHEN r.EstadoReserva = 'cancelada' THEN r.Precio ELSE 0 END) AS MontoAfectado
FROM Vuelos v
JOIN Aeropuertos aorigen ON v.idAeropuertoOrigen = aorigen.idAeropuerto
JOIN Aeropuertos adestino ON v.idAeropuertoDestino = adestino.idAeropuerto
JOIN Aviones av ON v.idAvion = av.idAvion
LEFT JOIN Reservas r ON v.idVuelo = r.idVuelo
WHERE v.EstadoVuelo = 'cancelado'
GROUP BY
   v.idVuelo, v.NumVuelo, v.Fecha, v.FechaHorarioInicio,
   aorigen.Nombre, aorigen.Ubicacion,
   adestino.Nombre, adestino.Ubicacion,
   av.Nombre, av.Modelo, av.EstadoMantenimiento;
GO


-- Ejemplo de uso:
SELECT * FROM dbo.V_VuelosCancelados ORDER BY ReservasAfectadas DESC;
GO




------------------------------------------------------------
-- VISTA 17: Resumen por Aeropuerto
------------------------------------------------------------
-- Propósito: Estadísticas de operación por cada aeropuerto incluyendo
--            vuelos de salida, llegada y movimiento de pasajeros.
-- Utilidad: Planificación de recursos aeroportuarios y análisis de hubs.
------------------------------------------------------------
IF OBJECT_ID('dbo.V_ResumenPorAeropuerto', 'V') IS NOT NULL
   DROP VIEW dbo.V_ResumenPorAeropuerto;
GO


CREATE VIEW dbo.V_ResumenPorAeropuerto AS
SELECT
   a.idAeropuerto,
   a.Nombre AS NombreAeropuerto,
   a.Ubicacion AS Ciudad,
   COUNT(DISTINCT vo.idVuelo) AS VuelosSalida,
   COUNT(DISTINCT vd.idVuelo) AS VuelosLlegada,
   COUNT(DISTINCT vo.idVuelo) + COUNT(DISTINCT vd.idVuelo) AS TotalMovimientos,
   (SELECT COUNT(r.idReserva)
    FROM Reservas r
    JOIN Vuelos v ON r.idVuelo = v.idVuelo
    WHERE v.idAeropuertoOrigen = a.idAeropuerto
      AND r.EstadoReserva IN ('activa', 'finalizada')) AS PasajerosSalida,
   (SELECT COUNT(r.idReserva)
    FROM Reservas r
    JOIN Vuelos v ON r.idVuelo = v.idVuelo
    WHERE v.idAeropuertoDestino = a.idAeropuerto
      AND r.EstadoReserva IN ('activa', 'finalizada')) AS PasajerosLlegada
FROM Aeropuertos a
LEFT JOIN Vuelos vo ON a.idAeropuerto = vo.idAeropuertoOrigen
LEFT JOIN Vuelos vd ON a.idAeropuerto = vd.idAeropuertoDestino
GROUP BY
   a.idAeropuerto,
   a.Nombre,
   a.Ubicacion;
GO


-- Ejemplo de uso:
SELECT * FROM dbo.V_ResumenPorAeropuerto ORDER BY TotalMovimientos DESC;
GO




------------------------------------------------------------
-- VISTA 18: Reportes Gerenciales Consolidados
------------------------------------------------------------
-- Propósito: Vista consolidada de reportes para gerencia con métricas
--            clave del negocio.
-- Utilidad: Dashboard ejecutivo y toma de decisiones estratégicas.
------------------------------------------------------------
IF OBJECT_ID('dbo.V_ReportesGerenciales', 'V') IS NOT NULL
   DROP VIEW dbo.V_ReportesGerenciales;
GO


CREATE VIEW dbo.V_ReportesGerenciales AS
SELECT
   rep.idReporte,
   rep.MesAnio,
   rep.Destinos,
   rep.CantidadPasajeros,
   rep.CantidadVuelos,
   p.Nombre + ' ' + p.Apellido AS GerenteResponsable,
   p.Email AS EmailGerente,
   STRING_AGG(aer.Nombre, ', ') AS AeropuertosInvolucrados
FROM Reportes rep
JOIN Gerencia g ON rep.idGerente = g.idGerente
JOIN Empleados e ON g.idEmpleado = e.idEmpleado
JOIN Personas p ON e.idPersona = p.idPersona
LEFT JOIN AeropuertosRelReportes arr ON rep.idReporte = arr.idReporte
LEFT JOIN Aeropuertos aer ON arr.idAeropuerto = aer.idAeropuerto
GROUP BY
   rep.idReporte,
   rep.MesAnio,
   rep.Destinos,
   rep.CantidadPasajeros,
   rep.CantidadVuelos,
   p.Nombre,
   p.Apellido,
   p.Email;
GO


-- Ejemplo de uso:
SELECT * FROM dbo.V_ReportesGerenciales ORDER BY MesAnio DESC;
GO


------------------------------------------------------------
-- VISTA 19: Asientos Disponibles por Vuelo
------------------------------------------------------------
-- Propósito: Mostrar disponibilidad de asientos en tiempo real para
--            cada vuelo programado.
-- Utilidad: Venta de pasajes y asignación de asientos.
------------------------------------------------------------
IF OBJECT_ID('dbo.V_DisponibilidadAsientos', 'V') IS NOT NULL
   DROP VIEW dbo.V_DisponibilidadAsientos;
GO


CREATE VIEW dbo.V_DisponibilidadAsientos AS
SELECT
   v.idVuelo,
   v.NumVuelo,
   v.Fecha AS FechaVuelo,
   v.FechaHorarioInicio AS HoraSalida,
   aorigen.Ubicacion AS Origen,
   adestino.Ubicacion AS Destino,
   av.Capacidad AS CapacidadTotal,
   COUNT(CASE WHEN a.Clase = 'primera' THEN 1 END) AS AsientosPrimera,
   COUNT(CASE WHEN a.Clase = 'ejecutivo' THEN 1 END) AS AsientosEjecutivo,
   COUNT(CASE WHEN a.Clase = 'economica_premium' THEN 1 END) AS AsientosEconomicaPremium,
   COUNT(CASE WHEN a.Clase = 'economica' THEN 1 END) AS AsientosEconomica,
   COUNT(CASE WHEN r.EstadoReserva = 'activa' THEN 1 END) AS AsientosOcupados,
   av.Capacidad - COUNT(CASE WHEN r.EstadoReserva = 'activa' THEN 1 END) AS AsientosDisponibles,
   v.EstadoVuelo
FROM Vuelos v
JOIN Aeropuertos aorigen ON v.idAeropuertoOrigen = aorigen.idAeropuerto
JOIN Aeropuertos adestino ON v.idAeropuertoDestino = adestino.idAeropuerto
JOIN Aviones av ON v.idAvion = av.idAvion
LEFT JOIN Asientos a ON av.idAvion = a.idAvion
LEFT JOIN Reservas r ON v.idVuelo = r.idVuelo AND a.idAsiento = r.Asiento
WHERE v.EstadoVuelo = 'programado'
GROUP BY
   v.idVuelo, v.NumVuelo, v.Fecha, v.FechaHorarioInicio, v.EstadoVuelo,
   aorigen.Ubicacion, adestino.Ubicacion,
   av.Capacidad;
GO


-- Ejemplo de uso:
SELECT * FROM dbo.V_DisponibilidadAsientos
WHERE AsientosDisponibles > 0
ORDER BY FechaVuelo, HoraSalida;
GO



------------------------------------------------------------
-- VISTA 20: Tipo de equipaje por cliente
------------------------------------------------------------
-- Propósito: Mostrar tipos de equipaje que tiene cada cliente
------------------------------------------------------------

IF OBJECT_ID('dbo.Eq_Cliente','V') IS NOT NULL 
    DROP VIEW dbo.Eq_Cliente;
GO
 
CREATE VIEW dbo.Eq_Cliente AS
SELECT p.nombre, p.apellido, e.tipo as Tipo_equipaje
from Personas p
JOIN Clientes c on c.idPersona = p.idPersona
JOIN Equipaje e on e.idCliente = c.idCliente
GO
-- Ejemplo de uso:
SELECT * FROM dbo.Eq_Cliente;





------------------------------------------------------------
-- EJEMPLOS DE CONSULTAS UTILIZANDO LAS VISTAS
------------------------------------------------------------


-- Consulta 1: Ver clientes mayores de 30 años
SELECT *
FROM dbo.V_InfoCompletaClientes
WHERE Edad > 30
ORDER BY Apellido, Nombre;
GO


-- Consulta 2: Vuelos programados para el próximo mes
SELECT *
FROM dbo.V_VuelosProgramados
WHERE Fecha >= GETDATE()
 AND Fecha < DATEADD(MONTH, 1, GETDATE())
ORDER BY Fecha, HoraSalida;
GO


-- Consulta 3: Reservas activas por cliente específico
SELECT *
FROM dbo.V_ReservasActivas
WHERE DNICliente = '40891234';
GO


-- Consulta 4: Verificar tripulación completa de vuelos programados
SELECT
   NumVuelo,
   FechaVuelo,
   COUNT(*) AS TotalTripulantes,
   SUM(CASE WHEN RolEnVuelo = 'Piloto' THEN 1 ELSE 0 END) AS Pilotos,
   SUM(CASE WHEN RolEnVuelo = 'Copiloto' THEN 1 ELSE 0 END) AS Copilotos,
   SUM(CASE WHEN RolEnVuelo = 'Azafata' THEN 1 ELSE 0 END) AS Auxiliares
FROM dbo.V_TripulacionPorVuelo
GROUP BY NumVuelo, FechaVuelo
ORDER BY FechaVuelo;
GO


-- Consulta 5: Vuelos con baja ocupación (menos del 50%)
SELECT
   NumVuelo,
   FechaVuelo,
   CiudadOrigen,
   CiudadDestino,
   PorcentajeOcupacion,
   AsientosDisponibles,
   IngresoTotal
FROM dbo.V_EstadisticasVuelos
WHERE PorcentajeOcupacion < 50
 AND EstadoVuelo = 'programado'
ORDER BY PorcentajeOcupacion ASC;
GO


-- Consulta 6: Top 5 clientes por gasto total
SELECT TOP 5
   NombreCliente,
   Email,
   VuelosCompletados,
   GastoTotal,
   CategoriaFidelidad
FROM dbo.V_PasajerosFrecuentes
ORDER BY GastoTotal DESC;
GO


-- Consulta 7: Pilotos con más experiencia disponibles
SELECT TOP 3
   NombreCompleto,
   Rol,
   HorasVuelo,
   NivelExperiencia,
   Licencia
FROM dbo.V_PilotosYCopilotos
WHERE Rol = 'piloto'
ORDER BY HorasVuelo DESC;
GO


-- Consulta 8: Rutas con mayor tasa de cancelación
SELECT
   CiudadOrigen,
   CiudadDestino,
   TotalReservas,
   ReservasCanceladas,
   PorcentajeCancelacion,
   IngresoTotal
FROM dbo.V_RutasPopulares
WHERE TotalReservas > 0
ORDER BY PorcentajeCancelacion DESC;
GO


-- Consulta 9: Aviones que requieren mantenimiento urgente
SELECT
   NombreAvion,
   Modelo,
   EstadoMantenimiento,
   VuelosProgramados,
   ProximoVuelo,
   AccionRecomendada
FROM dbo.V_EstadoFlotaAviones
WHERE EstadoMantenimiento IN ('malo', 'moderado')
ORDER BY
   CASE EstadoMantenimiento
       WHEN 'malo' THEN 1
       WHEN 'moderado' THEN 2
   END;
GO


-- Consulta 10: Aeropuertos con mayor movimiento
SELECT
   NombreAeropuerto,
   Ciudad,
   TotalMovimientos,
   VuelosSalida,
   VuelosLlegada,
   PasajerosSalida,
   PasajerosLlegada,
   (PasajerosSalida + PasajerosLlegada) AS TotalPasajeros
FROM dbo.V_ResumenPorAeropuerto
ORDER BY TotalMovimientos DESC;
GO


-- Consulta 11: Empleados administrativos con mayor carga de trabajo
SELECT
   NombreAdministrador,
   Email,
   VuelosAsignados,
   ReservasGestionadas,
   CheckInsRealizados,
   (VuelosAsignados + ReservasGestionadas + CheckInsRealizados) AS CargaTotalTrabajo
FROM dbo.V_CargaTrabajoAdministradores
ORDER BY CargaTotalTrabajo DESC;
GO


-- Consulta 12: Equipajes pendientes de asignación a gestor
SELECT
   e.idEquipaje,
   e.Tipo,
   e.Peso,
   p.Nombre + ' ' + p.Apellido AS Cliente,
   p.Telefono
FROM Equipaje e
JOIN Clientes c ON e.idCliente = c.idCliente
JOIN Personas p ON c.idPersona = p.idPersona
WHERE NOT EXISTS (
   SELECT 1
   FROM GestoresEquipajeRelEquipaje gee
   WHERE gee.idEquipaje = e.idEquipaje
);
GO


-- Consulta 13: Resumen de check-ins del día actual
SELECT
   COUNT(*) AS CheckInsHoy,
   COUNT(DISTINCT NumVuelo) AS VuelosConCheckIn,
   MIN(FechaHoraCheckIn) AS PrimerCheckIn,
   MAX(FechaHoraCheckIn) AS UltimoCheckIn
FROM dbo.V_CheckInsRealizados
WHERE CAST(FechaHoraCheckIn AS DATE) = CAST(GETDATE() AS DATE);
GO


-- Consulta 14: Clientes sin reservas activas (oportunidad de marketing)
SELECT
   c.idCliente,
   p.DNI,
   p.Nombre + ' ' + p.Apellido AS NombreCliente,
   p.Email,
   p.Telefono,
   MAX(r.FechaReserva) AS UltimaReserva,
   DATEDIFF(DAY, MAX(r.FechaReserva), GETDATE()) AS DiasDesdeUltimaReserva
FROM Clientes c
JOIN Personas p ON c.idPersona = p.idPersona
LEFT JOIN Reservas r ON c.idCliente = r.idCliente
GROUP BY c.idCliente, p.DNI, p.Nombre, p.Apellido, p.Email, p.Telefono
HAVING NOT EXISTS (
   SELECT 1
   FROM Reservas r2
   WHERE r2.idCliente = c.idCliente
     AND r2.EstadoReserva = 'activa'
);
GO


-- Consulta 15: Tripulación sin asignación de vuelo próximo
SELECT
   e.idEmpleado,
   p.DNI,
   p.Nombre + ' ' + p.Apellido AS NombreTripulante,
   p.Email,
   t.Rol
FROM Tripulacion t
JOIN Empleados e ON t.idEmpleado = e.idEmpleado
JOIN Personas p ON e.idPersona = p.idPersona
WHERE NOT EXISTS (
   SELECT 1
   FROM TripulacionRelVuelos trv
   JOIN Vuelos v ON trv.idVuelo = v.idVuelo
   WHERE trv.idTripulacion = t.idTripulante
     AND v.Fecha >= CAST(GETDATE() AS DATE)
     AND v.EstadoVuelo = 'programado'
);
GO

-- Consulta 16: Vuelos próximos sin tripulación completa
SELECT
   v.NumVuelo,
   v.Fecha,
   aorigen.Nombre AS Origen,
   adestino.Nombre AS Destino,
   COUNT(trv.idTripulacion) AS TripulantesAsignados,
   SUM(CASE WHEN t.Rol = 'piloto' THEN 1 ELSE 0 END) AS Pilotos,
   SUM(CASE WHEN t.Rol = 'copiloto' THEN 1 ELSE 0 END) AS Copilotos,
   SUM(CASE WHEN t.Rol = 'auxiliar' THEN 1 ELSE 0 END) AS Auxiliares
FROM Vuelos v
JOIN Aeropuertos aorigen ON v.idAeropuertoOrigen = aorigen.idAeropuerto
JOIN Aeropuertos adestino ON v.idAeropuertoDestino = adestino.idAeropuerto
LEFT JOIN TripulacionRelVuelos trv ON v.idVuelo = trv.idVuelo
LEFT JOIN Tripulacion t ON trv.idTripulacion = t.idTripulante
WHERE v.EstadoVuelo = 'programado'
 AND v.Fecha >= CAST(GETDATE() AS DATE)
GROUP BY v.idVuelo, v.NumVuelo, v.Fecha, aorigen.Nombre, adestino.Nombre
HAVING COUNT(trv.idTripulacion) < 3
ORDER BY v.Fecha;
GO


-- Consulta 17: Ingresos por ruta y período
SELECT
   CiudadOrigen,
   CiudadDestino,
   IngresoTotal,
   TotalReservas,
   PrecioPromedio,
   ReservasActivas,
   PorcentajeCancelacion
FROM dbo.V_RutasPopulares
WHERE IngresoTotal > 0
ORDER BY IngresoTotal DESC;
GO


-- Consulta 18: Dashboard ejecutivo - Métricas generales
SELECT
   (SELECT COUNT(*) FROM Clientes) AS TotalClientes,
   (SELECT COUNT(*) FROM Empleados) AS TotalEmpleados,
   (SELECT COUNT(*) FROM Vuelos WHERE EstadoVuelo = 'programado') AS VuelosProgramados,
   (SELECT COUNT(*) FROM Reservas WHERE EstadoReserva = 'activa') AS ReservasActivas,
   (SELECT SUM(Precio) FROM Reservas WHERE EstadoReserva IN ('activa', 'finalizada')) AS IngresosTotales,
   (SELECT COUNT(*) FROM Aviones WHERE EstadoMantenimiento = 'bueno') AS AvionesOperativos,
   (SELECT AVG(PorcentajeOcupacion) FROM dbo.V_EstadisticasVuelos WHERE EstadoVuelo = 'programado') AS OcupacionPromedio;
GO


------------------------------------------------------------
-- FIN DEL SCRIPT
------------------------------------------------------------




