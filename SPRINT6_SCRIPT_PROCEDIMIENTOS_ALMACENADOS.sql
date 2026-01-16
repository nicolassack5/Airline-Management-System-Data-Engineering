------------------------------------------------------------
-- INGENIERÍA DE DATOS 1
-- SEMANA 6: PROCEDIMIENTOS ALMACENADOS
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
-- ÍNDICE DE PROCEDIMIENTOS ALMACENADOS
------------------------------------------------------------
-- 1.  SP_RegistrarCliente - Registrar un nuevo cliente
-- 2.  SP_CrearReserva - Crear una nueva reserva de vuelo
-- 3.  SP_CancelarReserva - Cancelar una reserva existente
-- 4.  SP_RealizarCheckIn - Realizar el check-in de un pasajero
-- 5.  SP_RegistrarEquipaje - Registrar equipaje de un cliente
-- 6.  SP_CrearVuelo - Crear un nuevo vuelo
-- 7.  SP_AsignarTripulacion - Asignar tripulación a un vuelo
-- 8.  SP_ActualizarEstadoVuelo - Actualizar el estado de un vuelo
-- 9.  SP_ObtenerDisponibilidadVuelo - Consultar disponibilidad de asientos
-- 10. SP_ReporteOcupacionMensual - Generar reporte de ocupación mensual
-- 11. SP_ReporteIngresosPorRuta - Calcular ingresos por ruta
-- 12. SP_ClientesFrecuentes - Obtener clientes frecuentes
-- 13. SP_ActualizarMantenimientoAvion - Actualizar estado de mantenimiento
-- 14. SP_ReprogramarVuelo - Reprogramar un vuelo cancelado
-- 15. SP_ConsultarHistorialCliente - Obtener historial completo de un cliente
------------------------------------------------------------

PRINT '=== INICIANDO CREACION DE PROCEDIMIENTOS ALMACENADOS ===';
GO

------------------------------------------------------------
-- PROCEDIMIENTO 1: Registrar Cliente
------------------------------------------------------------
-- Propósito: Registrar un nuevo cliente en el sistema, creando
--            primero el registro de persona y luego el cliente.
-- Parámetros: Datos personales del cliente
-- Retorna: ID del cliente creado
------------------------------------------------------------
IF OBJECT_ID('dbo.SP_RegistrarCliente', 'P') IS NOT NULL
    DROP PROCEDURE dbo.SP_RegistrarCliente;
GO

CREATE PROCEDURE dbo.SP_RegistrarCliente
    @DNI VARCHAR(15),
    @Nombre VARCHAR(100),
    @Apellido VARCHAR(100),
    @FechaNacimiento DATE,
    @Email VARCHAR(255),
    @Telefono VARCHAR(20),
    @idClienteNuevo INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Verificar si el DNI ya existe
        IF EXISTS (SELECT 1 FROM Personas WHERE DNI = @DNI)
        BEGIN
            RAISERROR('El DNI ya está registrado en el sistema.', 16, 1);
            RETURN;
        END
        
        -- Verificar si el Email ya existe
        IF EXISTS (SELECT 1 FROM Personas WHERE Email = @Email)
        BEGIN
            RAISERROR('El Email ya está registrado en el sistema.', 16, 1);
            RETURN;
        END
        
        -- Insertar en tabla Personas
        DECLARE @idPersona INT;
        
        INSERT INTO Personas (DNI, Nombre, Apellido, FechaNacimiento, Email, Telefono)
        VALUES (@DNI, @Nombre, @Apellido, @FechaNacimiento, @Email, @Telefono);
        
        SET @idPersona = SCOPE_IDENTITY();
        
        -- Insertar en tabla Clientes
        INSERT INTO Clientes (idPersona)
        VALUES (@idPersona);
        
        SET @idClienteNuevo = SCOPE_IDENTITY();
        
        COMMIT TRANSACTION;
        
        PRINT 'Cliente registrado exitosamente. ID: ' + CAST(@idClienteNuevo AS VARCHAR(10));
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
            
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();
        
        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END;
GO

-- Ejemplo de uso:
-- DECLARE @nuevoCliente INT;
-- EXEC SP_RegistrarCliente '12345678', 'Juan', 'Pérez', '1990-05-15', 'juan.perez@email.com', '1134567890', @nuevoCliente OUTPUT;
-- SELECT @nuevoCliente AS ClienteID;

PRINT 'SP_RegistrarCliente creado exitosamente';
GO

------------------------------------------------------------
-- PROCEDIMIENTO 2: Crear Reserva
------------------------------------------------------------
-- Propósito: Crear una nueva reserva para un vuelo específico,
--            validando disponibilidad y datos del cliente.
-- Parámetros: ID del cliente, ID del vuelo, asiento, precio
-- Retorna: ID de la reserva creada
------------------------------------------------------------
IF OBJECT_ID('dbo.SP_CrearReserva', 'P') IS NOT NULL
    DROP PROCEDURE dbo.SP_CrearReserva;
GO

CREATE PROCEDURE dbo.SP_CrearReserva
    @idCliente INT,
    @idVuelo INT,
    @Asiento VARCHAR(5),
    @Precio DECIMAL(10,2),
    @idEmpleadoAdmin INT = NULL,
    @idReservaNueva INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Verificar que el cliente existe
        IF NOT EXISTS (SELECT 1 FROM Clientes WHERE idCliente = @idCliente)
        BEGIN
            RAISERROR('El cliente no existe.', 16, 1);
            RETURN;
        END
        
        -- Verificar que el vuelo existe y está programado
        IF NOT EXISTS (SELECT 1 FROM Vuelos WHERE idVuelo = @idVuelo AND EstadoVuelo = 'programado')
        BEGIN
            RAISERROR('El vuelo no existe o no está disponible para reservas.', 16, 1);
            RETURN;
        END
        
        -- Verificar disponibilidad de capacidad
        DECLARE @Capacidad INT, @ReservasActuales INT;
        
        SELECT @Capacidad = av.Capacidad
        FROM Vuelos v
        JOIN Aviones av ON v.idAvion = av.idAvion
        WHERE v.idVuelo = @idVuelo;
        
        SELECT @ReservasActuales = COUNT(*)
        FROM Reservas
        WHERE idVuelo = @idVuelo AND EstadoReserva = 'activa';
        
        IF @ReservasActuales >= @Capacidad
        BEGIN
            RAISERROR('El vuelo está completo.', 16, 1);
            RETURN;
        END
        
        -- Verificar que el asiento no esté ocupado
        IF EXISTS (
            SELECT 1 FROM Reservas 
            WHERE idVuelo = @idVuelo 
            AND Asiento = @Asiento 
            AND EstadoReserva = 'activa'
        )
        BEGIN
            RAISERROR('El asiento ya está reservado.', 16, 1);
            RETURN;
        END
        
        -- Crear la reserva
        INSERT INTO Reservas (FechaReserva, EstadoReserva, Asiento, Precio, idCliente, idVuelo, idEmpleadoAdmin)
        VALUES (GETDATE(), 'activa', @Asiento, @Precio, @idCliente, @idVuelo, @idEmpleadoAdmin);
        
        SET @idReservaNueva = SCOPE_IDENTITY();
        
        COMMIT TRANSACTION;
        
        PRINT 'Reserva creada exitosamente. ID: ' + CAST(@idReservaNueva AS VARCHAR(10));
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
            
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();
        
        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END;
GO

PRINT 'SP_CrearReserva creado exitosamente';
GO

------------------------------------------------------------
-- PROCEDIMIENTO 3: Cancelar Reserva
------------------------------------------------------------
-- Propósito: Cancelar una reserva existente, liberando el asiento
--            para otros pasajeros.
-- Parámetros: ID de la reserva, motivo de cancelación
------------------------------------------------------------
IF OBJECT_ID('dbo.SP_CancelarReserva', 'P') IS NOT NULL
    DROP PROCEDURE dbo.SP_CancelarReserva;
GO

CREATE PROCEDURE dbo.SP_CancelarReserva
    @idReserva INT,
    @Motivo VARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Verificar que la reserva existe y está activa
        IF NOT EXISTS (SELECT 1 FROM Reservas WHERE idReserva = @idReserva AND EstadoReserva = 'activa')
        BEGIN
            RAISERROR('La reserva no existe o ya fue cancelada.', 16, 1);
            RETURN;
        END
        
        -- Actualizar estado de la reserva
        UPDATE Reservas
        SET EstadoReserva = 'cancelada'
        WHERE idReserva = @idReserva;
        
        COMMIT TRANSACTION;
        
        PRINT 'Reserva cancelada exitosamente. ID: ' + CAST(@idReserva AS VARCHAR(10));
        IF @Motivo IS NOT NULL
            PRINT 'Motivo: ' + @Motivo;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
            
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();
        
        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END;
GO

PRINT 'SP_CancelarReserva creado exitosamente';
GO

------------------------------------------------------------
-- PROCEDIMIENTO 4: Realizar Check-In
------------------------------------------------------------
-- Propósito: Realizar el check-in de un pasajero con reserva activa,
--            validando que el vuelo esté disponible.
-- Parámetros: ID de la reserva, ID del empleado que realiza el check-in
------------------------------------------------------------
IF OBJECT_ID('dbo.SP_RealizarCheckIn', 'P') IS NOT NULL
    DROP PROCEDURE dbo.SP_RealizarCheckIn;
GO

CREATE PROCEDURE dbo.SP_RealizarCheckIn
    @idReserva INT,
    @idEmpleadoAdmin INT,
    @idCheckInNuevo INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Verificar que la reserva existe y está activa
        IF NOT EXISTS (SELECT 1 FROM Reservas WHERE idReserva = @idReserva AND EstadoReserva = 'activa')
        BEGIN
            RAISERROR('La reserva no existe o no está activa.', 16, 1);
            RETURN;
        END
        
        -- Verificar que no se haya hecho check-in previamente
        IF EXISTS (SELECT 1 FROM CheckIn WHERE idReserva = @idReserva)
        BEGIN
            RAISERROR('Ya se realizó el check-in para esta reserva.', 16, 1);
            RETURN;
        END
        
        -- Verificar que el vuelo esté programado
        DECLARE @EstadoVuelo VARCHAR(20);
        SELECT @EstadoVuelo = v.EstadoVuelo
        FROM Reservas r
        JOIN Vuelos v ON r.idVuelo = v.idVuelo
        WHERE r.idReserva = @idReserva;
        
        IF @EstadoVuelo != 'programado'
        BEGIN
            RAISERROR('El vuelo no está disponible para check-in.', 16, 1);
            RETURN;
        END
        
        -- Realizar el check-in
        INSERT INTO CheckIn (FechaHora, idReserva, idEmpleadoAdmin)
        VALUES (GETDATE(), @idReserva, @idEmpleadoAdmin);
        
        SET @idCheckInNuevo = SCOPE_IDENTITY();
        
        COMMIT TRANSACTION;
        
        PRINT 'Check-in realizado exitosamente. ID: ' + CAST(@idCheckInNuevo AS VARCHAR(10));
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
            
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();
        
        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END;
GO

PRINT 'SP_RealizarCheckIn creado exitosamente';
GO

------------------------------------------------------------
-- PROCEDIMIENTO 5: Registrar Equipaje
------------------------------------------------------------
-- Propósito: Registrar el equipaje de un cliente para su vuelo,
--            validando peso y tipo de equipaje.
-- Parámetros: ID del cliente, peso, tipo de equipaje
------------------------------------------------------------
IF OBJECT_ID('dbo.SP_RegistrarEquipaje', 'P') IS NOT NULL
    DROP PROCEDURE dbo.SP_RegistrarEquipaje;
GO

CREATE PROCEDURE dbo.SP_RegistrarEquipaje
    @idCliente INT,
    @Peso DECIMAL(5,2),
    @Tipo VARCHAR(50),
    @idEquipajeNuevo INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Verificar que el cliente existe
        IF NOT EXISTS (SELECT 1 FROM Clientes WHERE idCliente = @idCliente)
        BEGIN
            RAISERROR('El cliente no existe.', 16, 1);
            RETURN;
        END
        
        -- Validar tipo de equipaje
        IF @Tipo NOT IN ('de mano', 'facturado')
        BEGIN
            RAISERROR('Tipo de equipaje no válido. Use "de mano" o "facturado".', 16, 1);
            RETURN;
        END
        
        -- Validar peso según tipo
        IF @Tipo = 'de mano' AND @Peso > 10
        BEGIN
            RAISERROR('El equipaje de mano no puede exceder 10 kg.', 16, 1);
            RETURN;
        END
        
        IF @Tipo = 'facturado' AND @Peso > 23
        BEGIN
            RAISERROR('El equipaje facturado estándar no puede exceder 23 kg.', 16, 1);
            RETURN;
        END
        
        -- Registrar equipaje
        INSERT INTO Equipaje (Peso, Tipo, idCliente)
        VALUES (@Peso, @Tipo, @idCliente);
        
        SET @idEquipajeNuevo = SCOPE_IDENTITY();
        
        COMMIT TRANSACTION;
        
        PRINT 'Equipaje registrado exitosamente. ID: ' + CAST(@idEquipajeNuevo AS VARCHAR(10));
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
            
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();
        
        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END;
GO

PRINT 'SP_RegistrarEquipaje creado exitosamente';
GO

------------------------------------------------------------
-- PROCEDIMIENTO 6: Crear Vuelo
------------------------------------------------------------
-- Propósito: Crear un nuevo vuelo en el sistema con todos los
--            datos necesarios para la operación.
-- Parámetros: Datos completos del vuelo
------------------------------------------------------------
IF OBJECT_ID('dbo.SP_CrearVuelo', 'P') IS NOT NULL
    DROP PROCEDURE dbo.SP_CrearVuelo;
GO

CREATE PROCEDURE dbo.SP_CrearVuelo
    @NumVuelo VARCHAR(10),
    @Fecha DATE,
    @FechaHoraInicio DATETIME,
    @FechaHoraFin DATETIME,
    @idAvion INT,
    @idAeropuertoOrigen CHAR(3),
    @idAeropuertoDestino CHAR(3),
    @idVueloNuevo INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Verificar que el avión existe
        IF NOT EXISTS (SELECT 1 FROM Aviones WHERE idAvion = @idAvion)
        BEGIN
            RAISERROR('El avión no existe.', 16, 1);
            RETURN;
        END
        
        -- Verificar que los aeropuertos existen
        IF NOT EXISTS (SELECT 1 FROM Aeropuertos WHERE idAeropuerto = @idAeropuertoOrigen)
        BEGIN
            RAISERROR('El aeropuerto de origen no existe.', 16, 1);
            RETURN;
        END
        
        IF NOT EXISTS (SELECT 1 FROM Aeropuertos WHERE idAeropuerto = @idAeropuertoDestino)
        BEGIN
            RAISERROR('El aeropuerto de destino no existe.', 16, 1);
            RETURN;
        END
        
        -- Validar que origen y destino sean diferentes
        IF @idAeropuertoOrigen = @idAeropuertoDestino
        BEGIN
            RAISERROR('El aeropuerto de origen y destino deben ser diferentes.', 16, 1);
            RETURN;
        END
        
        -- Verificar que el número de vuelo no esté duplicado para la misma fecha
        IF EXISTS (
            SELECT 1 FROM Vuelos 
            WHERE NumVuelo = @NumVuelo 
            AND Fecha = @Fecha
        )
        BEGIN
            RAISERROR('Ya existe un vuelo con ese número para la fecha especificada.', 16, 1);
            RETURN;
        END
        
        -- Crear el vuelo
        INSERT INTO Vuelos (
            NumVuelo, Fecha, FechaHorarioInicio, FechaHorarioFin, EstadoVuelo,
            idAvion, idAeropuertoOrigen, idAeropuertoDestino
        )
        VALUES (
            @NumVuelo, @Fecha, @FechaHoraInicio, @FechaHoraFin, 'programado',
            @idAvion, @idAeropuertoOrigen, @idAeropuertoDestino
        );
        
        SET @idVueloNuevo = SCOPE_IDENTITY();
        
        COMMIT TRANSACTION;
        
        PRINT 'Vuelo creado exitosamente. ID: ' + CAST(@idVueloNuevo AS VARCHAR(10));
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
            
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();
        
        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END;
GO

PRINT 'SP_CrearVuelo creado exitosamente';
GO

------------------------------------------------------------
-- PROCEDIMIENTO 7: Asignar Tripulación
------------------------------------------------------------
-- Propósito: Asignar miembros de la tripulación a un vuelo específico,
--            validando roles y disponibilidad.
-- Parámetros: ID del vuelo, ID del tripulante, rol en el vuelo
------------------------------------------------------------
IF OBJECT_ID('dbo.SP_AsignarTripulacion', 'P') IS NOT NULL
    DROP PROCEDURE dbo.SP_AsignarTripulacion;
GO

CREATE PROCEDURE dbo.SP_AsignarTripulacion
    @idVuelo INT,
    @idTripulante INT,
    @RolEnVuelo VARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Verificar que el vuelo existe
        IF NOT EXISTS (SELECT 1 FROM Vuelos WHERE idVuelo = @idVuelo)
        BEGIN
            RAISERROR('El vuelo no existe.', 16, 1);
            RETURN;
        END
        
        -- Verificar que el tripulante existe
        IF NOT EXISTS (SELECT 1 FROM Tripulacion WHERE idTripulante = @idTripulante)
        BEGIN
            RAISERROR('El tripulante no existe.', 16, 1);
            RETURN;
        END
        
        -- Verificar que no esté ya asignado a este vuelo
        IF EXISTS (
            SELECT 1 FROM TripulacionRelVuelos 
            WHERE idVuelo = @idVuelo 
            AND idTripulacion = @idTripulante
        )
        BEGIN
            RAISERROR('El tripulante ya está asignado a este vuelo.', 16, 1);
            RETURN;
        END
        
        -- Asignar tripulación
        INSERT INTO TripulacionRelVuelos (idTripulacion, idVuelo, RolEnVuelo, FechaAsignacion)
        VALUES (@idTripulante, @idVuelo, @RolEnVuelo, GETDATE());
        
        COMMIT TRANSACTION;
        
        PRINT 'Tripulante asignado exitosamente al vuelo.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
            
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();
        
        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END;
GO

PRINT 'SP_AsignarTripulacion creado exitosamente';
GO

------------------------------------------------------------
-- PROCEDIMIENTO 8: Actualizar Estado de Vuelo
------------------------------------------------------------
-- Propósito: Cambiar el estado de un vuelo (programado, en vuelo,
--            aterrizado, cancelado).
-- Parámetros: ID del vuelo, nuevo estado
------------------------------------------------------------
IF OBJECT_ID('dbo.SP_ActualizarEstadoVuelo', 'P') IS NOT NULL
    DROP PROCEDURE dbo.SP_ActualizarEstadoVuelo;
GO

CREATE PROCEDURE dbo.SP_ActualizarEstadoVuelo
    @idVuelo INT,
    @NuevoEstado VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Verificar que el vuelo existe
        IF NOT EXISTS (SELECT 1 FROM Vuelos WHERE idVuelo = @idVuelo)
        BEGIN
            RAISERROR('El vuelo no existe.', 16, 1);
            RETURN;
        END
        
        -- Validar el nuevo estado
        IF @NuevoEstado NOT IN ('programado', 'en_vuelo', 'aterrizado', 'cancelado')
        BEGIN
            RAISERROR('Estado de vuelo no válido.', 16, 1);
            RETURN;
        END
        
        -- Obtener estado actual
        DECLARE @EstadoActual VARCHAR(20);
        SELECT @EstadoActual = EstadoVuelo FROM Vuelos WHERE idVuelo = @idVuelo;
        
        -- Validar transiciones de estado lógicas
        IF @EstadoActual = 'aterrizado'
        BEGIN
            RAISERROR('No se puede cambiar el estado de un vuelo ya aterrizado.', 16, 1);
            RETURN;
        END
        
        IF @EstadoActual = 'cancelado' AND @NuevoEstado != 'programado'
        BEGIN
            RAISERROR('Un vuelo cancelado solo puede ser reprogramado.', 16, 1);
            RETURN;
        END
        
        -- Actualizar estado
        UPDATE Vuelos
        SET EstadoVuelo = @NuevoEstado
        WHERE idVuelo = @idVuelo;
        
        -- Si el vuelo se cancela, cancelar todas las reservas activas
        IF @NuevoEstado = 'cancelado'
        BEGIN
            UPDATE Reservas
            SET EstadoReserva = 'cancelada'
            WHERE idVuelo = @idVuelo AND EstadoReserva = 'activa';
            
            PRINT 'Reservas del vuelo canceladas automáticamente.';
        END
        
        COMMIT TRANSACTION;
        
        PRINT 'Estado del vuelo actualizado de "' + @EstadoActual + '" a "' + @NuevoEstado + '"';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
            
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();
        
        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END;
GO

PRINT 'SP_ActualizarEstadoVuelo creado exitosamente';
GO

------------------------------------------------------------
-- PROCEDIMIENTO 9: Obtener Disponibilidad de Vuelo
------------------------------------------------------------
-- Propósito: Consultar la disponibilidad de asientos en un vuelo
--            mostrando capacidad total, reservados y disponibles.
-- Parámetros: ID del vuelo
------------------------------------------------------------
IF OBJECT_ID('dbo.SP_ObtenerDisponibilidadVuelo', 'P') IS NOT NULL
    DROP PROCEDURE dbo.SP_ObtenerDisponibilidadVuelo;
GO

CREATE PROCEDURE dbo.SP_ObtenerDisponibilidadVuelo
    @idVuelo INT
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        -- Verificar que el vuelo existe
        IF NOT EXISTS (SELECT 1 FROM Vuelos WHERE idVuelo = @idVuelo)
        BEGIN
            RAISERROR('El vuelo no existe.', 16, 1);
            RETURN;
        END
        
        -- Obtener información de disponibilidad
        SELECT 
            v.idVuelo,
            v.NumVuelo,
            v.Fecha,
            v.FechaHorarioInicio,
            aorigen.Nombre AS Origen,
            adestino.Nombre AS Destino,
            av.Capacidad AS CapacidadTotal,
            COUNT(r.idReserva) AS AsientosReservados,
            av.Capacidad - COUNT(r.idReserva) AS AsientosDisponibles,
            CAST(ROUND((COUNT(r.idReserva) * 100.0 / av.Capacidad), 2) AS DECIMAL(5,2)) AS PorcentajeOcupacion,
            v.EstadoVuelo
        FROM Vuelos v
        JOIN Aviones av ON v.idAvion = av.idAvion
        JOIN Aeropuertos aorigen ON v.idAeropuertoOrigen = aorigen.idAeropuerto
        JOIN Aeropuertos adestino ON v.idAeropuertoDestino = adestino.idAeropuerto
        LEFT JOIN Reservas r ON v.idVuelo = r.idVuelo AND r.EstadoReserva = 'activa'
        WHERE v.idVuelo = @idVuelo
        GROUP BY 
            v.idVuelo, v.NumVuelo, v.Fecha, v.FechaHorarioInicio, v.EstadoVuelo,
            aorigen.Nombre, adestino.Nombre, av.Capacidad;
            
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();
        
        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END;
GO

PRINT 'SP_ObtenerDisponibilidadVuelo creado exitosamente';
GO

------------------------------------------------------------
-- PROCEDIMIENTO 10: Reporte de Ocupación Mensual
------------------------------------------------------------
-- Propósito: Generar un reporte de ocupación promedio por mes,
--            útil para análisis gerencial y planificación.
-- Parámetros: Año, Mes
------------------------------------------------------------
IF OBJECT_ID('dbo.SP_ReporteOcupacionMensual', 'P') IS NOT NULL
    DROP PROCEDURE dbo.SP_ReporteOcupacionMensual;
GO

CREATE PROCEDURE dbo.SP_ReporteOcupacionMensual
    @Anio INT,
    @Mes INT
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        -- Validar mes
        IF @Mes < 1 OR @Mes > 12
        BEGIN
            RAISERROR('El mes debe estar entre 1 y 12.', 16, 1);
            RETURN;
        END
        
        -- Generar reporte simplificado
        SELECT 
            @Anio AS Anio,
            @Mes AS Mes,
            COUNT(DISTINCT v.idVuelo) AS TotalVuelos,
            SUM(av.Capacidad) AS CapacidadTotal,
            COUNT(r.idReserva) AS TotalReservas,
            ISNULL(SUM(r.Precio), 0) AS IngresoTotal,
            CASE 
                WHEN SUM(av.Capacidad) > 0 
                THEN CAST((COUNT(r.idReserva) * 100.0 / SUM(av.Capacidad)) AS DECIMAL(5,2))
                ELSE 0 
            END AS PorcentajeOcupacionTotal
        FROM Vuelos v
        JOIN Aviones av ON v.idAvion = av.idAvion
        LEFT JOIN Reservas r ON v.idVuelo = r.idVuelo AND r.EstadoReserva = 'activa'
        WHERE YEAR(v.Fecha) = @Anio
        AND MONTH(v.Fecha) = @Mes;
        
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();
        
        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END;
GO

PRINT 'SP_ReporteOcupacionMensual creado exitosamente';
GO

------------------------------------------------------------
-- PROCEDIMIENTO 11: Reporte de Ingresos por Ruta
------------------------------------------------------------
-- Propósito: Calcular los ingresos generados por cada ruta
--            (combinación origen-destino) en un período.
-- Parámetros: Fecha inicio, Fecha fin
------------------------------------------------------------
IF OBJECT_ID('dbo.SP_ReporteIngresosPorRuta', 'P') IS NOT NULL
    DROP PROCEDURE dbo.SP_ReporteIngresosPorRuta;
GO

CREATE PROCEDURE dbo.SP_ReporteIngresosPorRuta
    @FechaInicio DATE,
    @FechaFin DATE
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        -- Validar fechas
        IF @FechaInicio > @FechaFin
        BEGIN
            RAISERROR('La fecha de inicio no puede ser mayor que la fecha de fin.', 16, 1);
            RETURN;
        END
        
        -- Generar reporte simplificado
        SELECT 
            aorigen.Nombre AS Origen,
            adestino.Nombre AS Destino,
            COUNT(DISTINCT v.idVuelo) AS CantidadVuelos,
            COUNT(r.idReserva) AS TotalPasajeros,
            ISNULL(SUM(r.Precio), 0) AS IngresoTotal,
            ISNULL(AVG(r.Precio), 0) AS PrecioPromedio,
            AVG(av.Capacidad) AS CapacidadPromedio
        FROM Vuelos v
        JOIN Aeropuertos aorigen ON v.idAeropuertoOrigen = aorigen.idAeropuerto
        JOIN Aeropuertos adestino ON v.idAeropuertoDestino = adestino.idAeropuerto
        JOIN Aviones av ON v.idAvion = av.idAvion
        LEFT JOIN Reservas r ON v.idVuelo = r.idVuelo AND r.EstadoReserva = 'activa'
        WHERE v.Fecha BETWEEN @FechaInicio AND @FechaFin
        GROUP BY aorigen.Nombre, adestino.Nombre
        ORDER BY IngresoTotal DESC;
        
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();
        
        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END;
GO

PRINT 'SP_ReporteIngresosPorRuta creado exitosamente';
GO

------------------------------------------------------------
-- PROCEDIMIENTO 12: Clientes Frecuentes
------------------------------------------------------------
-- Propósito: Obtener listado de clientes frecuentes ordenados por
--            cantidad de vuelos realizados, útil para programas
--            de fidelización.
-- Parámetros: Cantidad mínima de vuelos para considerarse frecuente
------------------------------------------------------------
IF OBJECT_ID('dbo.SP_ClientesFrecuentes', 'P') IS NOT NULL
    DROP PROCEDURE dbo.SP_ClientesFrecuentes;
GO

CREATE PROCEDURE dbo.SP_ClientesFrecuentes
    @VuelosMinimos INT = 3
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        SELECT 
            c.idCliente,
            p.Nombre + ' ' + p.Apellido AS NombreCompleto,
            p.Email,
            p.Telefono,
            COUNT(r.idReserva) AS TotalVuelos,
            SUM(r.Precio) AS GastoTotal,
            AVG(r.Precio) AS GastoPromedio,
            MIN(r.FechaReserva) AS PrimeraReserva,
            MAX(r.FechaReserva) AS UltimaReserva,
            CASE 
                WHEN COUNT(r.idReserva) >= 10 THEN 'Platinum'
                WHEN COUNT(r.idReserva) >= 7 THEN 'Gold'
                WHEN COUNT(r.idReserva) >= 4 THEN 'Silver'
                ELSE 'Bronze'
            END AS CategoriaFidelidad
        FROM Clientes c
        JOIN Personas p ON c.idPersona = p.idPersona
        JOIN Reservas r ON c.idCliente = r.idCliente
        WHERE r.EstadoReserva IN ('activa', 'reprogramada')
        GROUP BY c.idCliente, p.Nombre, p.Apellido, p.Email, p.Telefono
        HAVING COUNT(r.idReserva) >= @VuelosMinimos
        ORDER BY TotalVuelos DESC, GastoTotal DESC;
        
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();
        
        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END;
GO

PRINT 'SP_ClientesFrecuentes creado exitosamente';
GO

------------------------------------------------------------
-- PROCEDIMIENTO 13: Actualizar Mantenimiento de Avión
------------------------------------------------------------
-- Propósito: Actualizar el estado de mantenimiento de un avión y
--            opcionalmente cancelar vuelos futuros si el estado
--            es crítico.
-- Parámetros: ID del avión, nuevo estado de mantenimiento
------------------------------------------------------------
IF OBJECT_ID('dbo.SP_ActualizarMantenimientoAvion', 'P') IS NOT NULL
    DROP PROCEDURE dbo.SP_ActualizarMantenimientoAvion;
GO

CREATE PROCEDURE dbo.SP_ActualizarMantenimientoAvion
    @idAvion INT,
    @NuevoEstado VARCHAR(20),
    @CancelarVuelosFuturos BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Verificar que el avión existe
        IF NOT EXISTS (SELECT 1 FROM Aviones WHERE idAvion = @idAvion)
        BEGIN
            RAISERROR('El avión no existe.', 16, 1);
            RETURN;
        END
        
        -- Validar estado de mantenimiento
        IF @NuevoEstado NOT IN ('bueno', 'moderado', 'malo')
        BEGIN
            RAISERROR('Estado de mantenimiento no válido. Use: bueno, moderado, malo.', 16, 1);
            RETURN;
        END
        
        -- Actualizar estado de mantenimiento
        UPDATE Aviones
        SET EstadoMantenimiento = @NuevoEstado
        WHERE idAvion = @idAvion;
        
        PRINT 'Estado de mantenimiento actualizado a: ' + @NuevoEstado;
        
        -- Si el estado es malo y se solicita, cancelar vuelos futuros
        IF @NuevoEstado = 'malo' AND @CancelarVuelosFuturos = 1
        BEGIN
            DECLARE @VuelosCancelados INT;
            
            UPDATE Vuelos
            SET EstadoVuelo = 'cancelado'
            WHERE idAvion = @idAvion 
            AND Fecha >= CAST(GETDATE() AS DATE)
            AND EstadoVuelo = 'programado';
            
            SET @VuelosCancelados = @@ROWCOUNT;
            
            -- Cancelar reservas de esos vuelos
            UPDATE r
            SET r.EstadoReserva = 'cancelada'
            FROM Reservas r
            JOIN Vuelos v ON r.idVuelo = v.idVuelo
            WHERE v.idAvion = @idAvion
            AND v.Fecha >= CAST(GETDATE() AS DATE)
            AND r.EstadoReserva = 'activa';
            
            PRINT CAST(@VuelosCancelados AS VARCHAR(10)) + ' vuelos futuros cancelados por mantenimiento.';
        END
        
        COMMIT TRANSACTION;
        
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
            
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();
        
        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END;
GO

PRINT 'SP_ActualizarMantenimientoAvion creado exitosamente';
GO

------------------------------------------------------------
-- PROCEDIMIENTO 14: Reprogramar Vuelo
------------------------------------------------------------
-- Propósito: Reprogramar un vuelo cancelado a una nueva fecha,
--            manteniendo las reservas existentes.
-- Parámetros: ID del vuelo, nueva fecha, nueva hora salida,
--             nueva hora llegada
------------------------------------------------------------
IF OBJECT_ID('dbo.SP_ReprogramarVuelo', 'P') IS NOT NULL
    DROP PROCEDURE dbo.SP_ReprogramarVuelo;
GO

CREATE PROCEDURE dbo.SP_ReprogramarVuelo
    @idVuelo INT,
    @NuevaFecha DATE,
    @NuevaFechaHoraInicio DATETIME,
    @NuevaFechaHoraFin DATETIME
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Verificar que el vuelo existe
        IF NOT EXISTS (SELECT 1 FROM Vuelos WHERE idVuelo = @idVuelo)
        BEGIN
            RAISERROR('El vuelo no existe.', 16, 1);
            RETURN;
        END
        
        -- Verificar que el vuelo esté cancelado
        DECLARE @EstadoActual VARCHAR(20);
        SELECT @EstadoActual = EstadoVuelo FROM Vuelos WHERE idVuelo = @idVuelo;
        
        IF @EstadoActual != 'cancelado'
        BEGIN
            RAISERROR('Solo se pueden reprogramar vuelos cancelados.', 16, 1);
            RETURN;
        END
        
        -- Validar que la nueva fecha sea futura
        IF @NuevaFecha < CAST(GETDATE() AS DATE)
        BEGIN
            RAISERROR('La nueva fecha debe ser futura.', 16, 1);
            RETURN;
        END
        
        -- Actualizar el vuelo
        UPDATE Vuelos
        SET Fecha = @NuevaFecha,
            FechaHorarioInicio = @NuevaFechaHoraInicio,
            FechaHorarioFin = @NuevaFechaHoraFin,
            EstadoVuelo = 'programado'
        WHERE idVuelo = @idVuelo;
        
        -- Actualizar reservas canceladas a reprogramadas
        UPDATE Reservas
        SET EstadoReserva = 'reprogramada'
        WHERE idVuelo = @idVuelo 
        AND EstadoReserva = 'cancelada';
        
        COMMIT TRANSACTION;
        
        PRINT 'Vuelo reprogramado exitosamente para ' + CAST(@NuevaFecha AS VARCHAR(20));
        
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
            
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();
        
        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END;
GO

PRINT 'SP_ReprogramarVuelo creado exitosamente';
GO

------------------------------------------------------------
-- PROCEDIMIENTO 15: Consultar Historial de Cliente
------------------------------------------------------------
-- Propósito: Obtener el historial completo de un cliente incluyendo
--            reservas, check-ins, equipaje y estadísticas.
-- Parámetros: ID del cliente
------------------------------------------------------------
IF OBJECT_ID('dbo.SP_ConsultarHistorialCliente', 'P') IS NOT NULL
    DROP PROCEDURE dbo.SP_ConsultarHistorialCliente;
GO

CREATE PROCEDURE dbo.SP_ConsultarHistorialCliente
    @idCliente INT
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        -- Verificar que el cliente existe
        IF NOT EXISTS (SELECT 1 FROM Clientes WHERE idCliente = @idCliente)
        BEGIN
            RAISERROR('El cliente no existe.', 16, 1);
            RETURN;
        END
        
        -- Información personal
        PRINT '=== INFORMACIÓN DEL CLIENTE ===';
        SELECT 
            c.idCliente,
            p.DNI,
            p.Nombre + ' ' + p.Apellido AS NombreCompleto,
            p.Email,
            p.Telefono,
            p.FechaNacimiento,
            DATEDIFF(YEAR, p.FechaNacimiento, GETDATE()) AS Edad
        FROM Clientes c
        JOIN Personas p ON c.idPersona = p.idPersona
        WHERE c.idCliente = @idCliente;
        
        -- Estadísticas generales
        PRINT '=== ESTADÍSTICAS ===';
        SELECT 
            COUNT(r.idReserva) AS TotalReservas,
            SUM(CASE WHEN r.EstadoReserva = 'activa' THEN 1 ELSE 0 END) AS ReservasActivas,
            SUM(CASE WHEN r.EstadoReserva = 'cancelada' THEN 1 ELSE 0 END) AS ReservasCanceladas,
            SUM(CASE WHEN r.EstadoReserva = 'reprogramada' THEN 1 ELSE 0 END) AS ReservasReprogramadas,
            COUNT(ch.idCheckIn) AS CheckInsRealizados,
            COUNT(eq.idEquipaje) AS TotalEquipajes,
            SUM(r.Precio) AS GastoTotal,
            AVG(r.Precio) AS GastoPromedio
        FROM Clientes c
        LEFT JOIN Reservas r ON c.idCliente = r.idCliente
        LEFT JOIN CheckIn ch ON r.idReserva = ch.idReserva
        LEFT JOIN Equipaje eq ON c.idCliente = eq.idCliente
        WHERE c.idCliente = @idCliente
        GROUP BY c.idCliente;
        
        -- Historial de reservas
        PRINT '=== HISTORIAL DE RESERVAS ===';
        SELECT 
            r.idReserva,
            r.FechaReserva,
            v.NumVuelo,
            v.Fecha AS FechaVuelo,
            v.FechaHorarioInicio,
            aorigen.Nombre AS Origen,
            adestino.Nombre AS Destino,
            r.Asiento,
            r.Precio,
            r.EstadoReserva,
            CASE WHEN ch.idCheckIn IS NOT NULL THEN 'Sí' ELSE 'No' END AS CheckInRealizado
        FROM Reservas r
        JOIN Vuelos v ON r.idVuelo = v.idVuelo
        JOIN Aeropuertos aorigen ON v.idAeropuertoOrigen = aorigen.idAeropuerto
        JOIN Aeropuertos adestino ON v.idAeropuertoDestino = adestino.idAeropuerto
        LEFT JOIN CheckIn ch ON r.idReserva = ch.idReserva
        WHERE r.idCliente = @idCliente
        ORDER BY r.FechaReserva DESC;
        
        -- Equipaje registrado
        PRINT '=== EQUIPAJE REGISTRADO ===';
        SELECT 
            eq.idEquipaje,
            eq.Tipo,
            eq.Peso,
            v.NumVuelo,
            v.Fecha AS FechaVuelo
        FROM Equipaje eq
        LEFT JOIN Reservas r ON eq.idCliente = r.idCliente
        LEFT JOIN Vuelos v ON r.idVuelo = v.idVuelo
        WHERE eq.idCliente = @idCliente
        ORDER BY v.Fecha DESC;
        
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();
        
        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END;
GO

PRINT 'SP_ConsultarHistorialCliente creado exitosamente';
GO
------------------------------------------------------------
-- FIN DE PROCEDIMIENTOS ALMACENADOS
------------------------------------------------------------
