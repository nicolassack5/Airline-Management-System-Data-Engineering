------------------------------------------------------------
-- SCRIPT DE PRUEBAS - PROCEDIMIENTOS ALMACENADOS
-- Sistema de Gestión de Aerolínea
-- Ejecutar de a pruebas individuales, o ejecutar todo completo pero 
-- cambiar los valores ya que una vez ejecutado la proxima ejecucion va a fallar
------------------------------------------------------------

USE EXA_1t_BDI_21;
GO

PRINT '============================================================';
PRINT '=== PRUEBAS DE PROCEDIMIENTOS ALMACENADOS ===';
PRINT '============================================================';
PRINT '';

------------------------------------------------------------
-- FLUJO 1: GESTION DE CLIENTE Y RESERVA
------------------------------------------------------------
PRINT '--- FLUJO 1: GESTIÓN COMPLETA DE CLIENTE Y RESERVA ---';
PRINT '';

-- 1.1. Registrar nuevo cliente
PRINT '1.1. Registrando nuevo cliente...';
DECLARE @idCliente1 INT;
EXEC SP_RegistrarCliente 
    '21222333', 
    'Almacenado', 
    'Procedimiento2', 
    '1995-08-20', 
    'prueba.almacenado.2@email.com', 
    '1155487855', 
    @idCliente1 OUTPUT;
PRINT 'Cliente registrado con ID: ' + CAST(@idCliente1 AS VARCHAR);
PRINT '';

-- 1.2. Consultar disponibilidad de vuelo
PRINT '1.2. Consultando disponibilidad del vuelo 1...';
EXEC SP_ObtenerDisponibilidadVuelo @idVuelo = 1;
PRINT '';

-- 1.3. Crear reserva
PRINT '1.3. Creando reserva para el cliente...';
DECLARE @idReserva1 INT;
EXEC SP_CrearReserva 
    @idCliente1, 1, '10B', 25000.00, 1, 
    @idReserva1 OUTPUT;
PRINT 'Reserva creada con ID: ' + CAST(@idReserva1 AS VARCHAR);
PRINT '';

-- 1.4. Registrar equipaje
PRINT '1.4. Registrando equipaje facturado...';
DECLARE @idEquipaje1 INT;
EXEC SP_RegistrarEquipaje @idCliente1, 20.5, 'facturado', @idEquipaje1 OUTPUT;
PRINT 'Equipaje registrado con ID: ' + CAST(@idEquipaje1 AS VARCHAR);
PRINT '';

-- 1.5. Registrar equipaje de mano
PRINT '1.5. Registrando equipaje de mano...';
DECLARE @idEquipaje2 INT;
EXEC SP_RegistrarEquipaje @idCliente1, 8.0, 'de mano', @idEquipaje2 OUTPUT;
PRINT 'Equipaje de mano registrado con ID: ' + CAST(@idEquipaje2 AS VARCHAR);
PRINT '';

-- 1.6. Realizar check-in
PRINT '1.6. Realizando check-in...';
DECLARE @idCheckIn1 INT;
EXEC SP_RealizarCheckIn @idReserva1, 1, @idCheckIn1 OUTPUT;
PRINT 'Check-in realizado con ID: ' + CAST(@idCheckIn1 AS VARCHAR);
PRINT '';

-- 1.7. Consultar historial completo del cliente
PRINT '1.7. Consultando historial completo del cliente...';
EXEC SP_ConsultarHistorialCliente @idCliente1;
PRINT '';

PRINT 'FLUJO 1 COMPLETADO';
PRINT '';
PRINT '============================================================';
PRINT '';

------------------------------------------------------------
-- FLUJO 2: CANCELACIÓN DE RESERVA
------------------------------------------------------------
PRINT '--- FLUJO 2: CANCELACIÓN DE RESERVA ---';
PRINT '';

-- 2.1. Registrar otro cliente
PRINT '2.1. Registrando segundo cliente...';
DECLARE @idCliente2 INT;
EXEC SP_RegistrarCliente 
    '35678901', 
    'Juan', 
    'Martínez', 
    '1988-03-15', 
    'juan.martinez@email.com', 
    '1156789012', 
    @idCliente2 OUTPUT;
PRINT 'Cliente registrado con ID: ' + CAST(@idCliente2 AS VARCHAR);
PRINT '';

-- 2.2. Crear reserva
PRINT '2.2. Creando reserva...';
DECLARE @idReserva2 INT;
EXEC SP_CrearReserva 
    @idCliente2, 1, '20A', 25000.00, 1, 
    @idReserva2 OUTPUT;
PRINT 'Reserva creada con ID: ' + CAST(@idReserva2 AS VARCHAR);
PRINT '';

-- 2.3. Cancelar la reserva
PRINT '2.3. Cancelando reserva por solicitud del cliente...';
EXEC SP_CancelarReserva @idReserva2, 'Cliente cancela por cambio de planes';
PRINT '';

PRINT 'FLUJO 2 COMPLETADO';
PRINT '';
PRINT '============================================================';
PRINT '';

------------------------------------------------------------
-- FLUJO 3: GESTIÓN DE VUELOS
------------------------------------------------------------
PRINT '--- FLUJO 3: GESTIÓN DE VUELOS ---';
PRINT '';

-- 3.1. Crear nuevo vuelo
PRINT '3.1. Creando nuevo vuelo...';
DECLARE @idVuelo1 INT;
EXEC SP_CrearVuelo 
    'AR690', 
    '2025-12-24', 
    '2025-12-24 14:00:00', 
    '2025-12-24 18:30:00', 
    1, 
    'COR', 
    'EZE', 
    @idVuelo1 OUTPUT;
PRINT 'Vuelo creado con ID: ' + CAST(@idVuelo1 AS VARCHAR);
PRINT '';

-- 3.2. Asignar tripulación al vuelo
PRINT '3.2. Asignando piloto al vuelo...';
EXEC SP_AsignarTripulacion @idVuelo1, 1, 'Capitán';
PRINT '';

PRINT '3.3. Asignando copiloto al vuelo...';
EXEC SP_AsignarTripulacion @idVuelo1, 2, 'Primer Oficial';
PRINT '';

PRINT '3.4. Asignando auxiliares al vuelo...';
EXEC SP_AsignarTripulacion @idVuelo1, 3, 'Jefe de Cabina';
EXEC SP_AsignarTripulacion @idVuelo1, 4, 'Auxiliar de Vuelo';
PRINT '';

-- 3.3. Consultar disponibilidad del nuevo vuelo
PRINT '3.5. Consultando disponibilidad del nuevo vuelo...';
EXEC SP_ObtenerDisponibilidadVuelo @idVuelo1;
PRINT '';

-- 3.4. Actualizar estado del vuelo
PRINT '3.6. Actualizando estado del vuelo a "en vuelo"...';
EXEC SP_ActualizarEstadoVuelo @idVuelo1, 'en_vuelo';
PRINT '';

PRINT '3.7. Actualizando estado del vuelo a "aterrizado"...';
EXEC SP_ActualizarEstadoVuelo @idVuelo1, 'aterrizado';
PRINT '';

PRINT 'FLUJO 3 COMPLETADO';
PRINT '';
PRINT '============================================================';
PRINT '';

------------------------------------------------------------
-- FLUJO 4: CANCELACIÓN Y REPROGRAMACIÓN DE VUELO
------------------------------------------------------------
PRINT '--- FLUJO 4: CANCELACIÓN Y REPROGRAMACIÓN DE VUELO ---';
PRINT '';

-- 4.1. Crear vuelo que será cancelado
PRINT '4.1. Creando vuelo que será cancelado...';
DECLARE @idVuelo2 INT;
EXEC SP_CrearVuelo 
    'AR858', 
    '2025-12-28', 
    '2025-12-28 08:00:00', 
    '2025-12-28 12:00:00', 
    2, 
    'AEP', 
    'COR', 
    @idVuelo2 OUTPUT;
PRINT 'Vuelo creado con ID: ' + CAST(@idVuelo2 AS VARCHAR);
PRINT '';

-- 4.2. Crear reserva en ese vuelo
PRINT '4.2. Creando reserva en el vuelo...';
DECLARE @idReserva3 INT;
EXEC SP_CrearReserva 
    5, @idVuelo2, '10C', 18000.00, 1, 
    @idReserva3 OUTPUT;
PRINT 'Reserva creada con ID: ' + CAST(@idReserva3 AS VARCHAR);
PRINT '';

-- 4.3. Cancelar el vuelo (esto cancela automáticamente las reservas)
PRINT '4.3. Cancelando vuelo por problemas técnicos...';
EXEC SP_ActualizarEstadoVuelo @idVuelo2, 'cancelado';
PRINT '';

-- 4.4. Reprogramar el vuelo
PRINT '4.4. Reprogramando el vuelo cancelado...';
EXEC SP_ReprogramarVuelo 
    @idVuelo2, 
    '2025-12-23', 
    '2025-12-23 10:00:00', 
    '2025-12-23 14:00:00';
PRINT '';

-- 4.5. Verificar disponibilidad del vuelo reprogramado
PRINT '4.5. Verificando disponibilidad del vuelo reprogramado...';
EXEC SP_ObtenerDisponibilidadVuelo @idVuelo2;
PRINT '';

PRINT 'FLUJO 4 COMPLETADO';
PRINT '';
PRINT '============================================================';
PRINT '';

------------------------------------------------------------
-- FLUJO 5: MANTENIMIENTO DE AVIÓN
------------------------------------------------------------
PRINT '--- FLUJO 5: MANTENIMIENTO DE AVIÓN ---';
PRINT '';

-- 5.1. Crear vuelo futuro
PRINT '5.1. Creando vuelo futuro para prueba de mantenimiento...';
DECLARE @idVuelo3 INT;
EXEC SP_CrearVuelo 
    'AR777', 
    '2025-12-25', 
    '2025-12-25 15:00:00', 
    '2025-12-25 18:00:00', 
    1, 
    'EZE', 
    'MDZ', 
    @idVuelo3 OUTPUT;
PRINT 'Vuelo creado con ID: ' + CAST(@idVuelo3 AS VARCHAR);
PRINT '';

-- 5.2. Actualizar estado de mantenimiento a "moderado"
PRINT '5.2. Actualizando mantenimiento del avión 1 a "moderado"...';
EXEC SP_ActualizarMantenimientoAvion 1, 'moderado', 0;
PRINT '';

-- 5.3. Actualizar estado de mantenimiento a "malo" y cancelar vuelos
PRINT '5.3. Actualizando mantenimiento del avión 1 a "malo" y cancelando vuelos...';
EXEC SP_ActualizarMantenimientoAvion 1, 'malo', 1;
PRINT '';

-- 5.4. Restaurar mantenimiento a "bueno"
PRINT '5.4. Restaurando mantenimiento del avión 1 a "bueno"...';
EXEC SP_ActualizarMantenimientoAvion 1, 'bueno', 0;
PRINT '';

PRINT 'FLUJO 5 COMPLETADO';
PRINT '';
PRINT '============================================================';
PRINT '';

------------------------------------------------------------
-- FLUJO 6: REPORTES GERENCIALES
------------------------------------------------------------
PRINT '--- FLUJO 6: REPORTES GERENCIALES ---';
PRINT '';

-- 6.1. Crear varios clientes y reservas para reportes
PRINT '6.1. Creando datos de prueba para reportes...';

DECLARE @idCliente3 INT, @idCliente4 INT, @idCliente5 INT;

EXEC SP_RegistrarCliente '32111272', 'Maria', 'Rodríguez', '1992-07-10', 'maria.rodriguez@email.com', '1167890123', @idCliente3 OUTPUT;
EXEC SP_RegistrarCliente '38222733', 'Jorge', 'López', '1985-11-25', 'jorge.lopez@email.com', '1178901234', @idCliente4 OUTPUT;
EXEC SP_RegistrarCliente '41373444', 'Marta', 'Fernández', '1998-02-14', 'marta.fernandez@email.com', '1189012345', @idCliente5 OUTPUT;

PRINT 'Clientes adicionales registrados.';
PRINT '';

-- 6.2. Crear múltiples reservas
PRINT '6.2. Creando múltiples reservas...';
DECLARE @idRes1 INT, @idRes2 INT, @idRes3 INT, @idRes4 INT, @idRes5 INT;

EXEC SP_CrearReserva @idCliente3, 2, '5A', 30000.00, 1, @idRes1 OUTPUT;
EXEC SP_CrearReserva @idCliente3, 2, '5B', 30000.00, 1, @idRes2 OUTPUT;
EXEC SP_CrearReserva @idCliente4, 2, '6A', 28000.00, 1, @idRes3 OUTPUT;
EXEC SP_CrearReserva @idCliente5, 2, '7A', 26000.00, 1, @idRes4 OUTPUT;

PRINT 'Reservas creadas para análisis.';
PRINT '';

-- 6.3. Reporte de ocupación mensual
PRINT '6.3. Generando reporte de ocupación mensual (Noviembre 2025)...';
EXEC SP_ReporteOcupacionMensual 2025, 11;
PRINT '';

-- 6.4. Reporte de ingresos por ruta
PRINT '6.4. Generando reporte de ingresos por ruta...';
EXEC SP_ReporteIngresosPorRuta '2025-01-01', '2025-12-31';
PRINT '';

-- 6.5. Reporte de clientes frecuentes
PRINT '6.5. Generando reporte de clientes frecuentes (mínimo 1 vuelo)...';
EXEC SP_ClientesFrecuentes 1;
PRINT '';

PRINT 'FLUJO 6 COMPLETADO';
PRINT '';
PRINT '============================================================';
PRINT '';

------------------------------------------------------------
-- FLUJO 7: PRUEBAS DE VALIDACIONES Y ERRORES
------------------------------------------------------------
PRINT '--- FLUJO 7: PRUEBAS DE VALIDACIONES Y ERRORES ---';
PRINT '';

-- 7.1. Intentar registrar cliente con DNI duplicado (debe fallar)
PRINT '7.1. Intentando registrar cliente con DNI duplicado (debe fallar)...';
BEGIN TRY
    DECLARE @idClienteError INT;
    EXEC SP_RegistrarCliente '40891234', 'Test', 'Error', '1990-01-01', 'test@email.com', '1111111111', @idClienteError OUTPUT;
END TRY
BEGIN CATCH
    PRINT 'ERRO (esta bien que de error): ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- 7.2. Intentar crear reserva en vuelo inexistente (debe fallar)
PRINT '7.2. Intentando crear reserva en vuelo inexistente (debe fallar)...';
BEGIN TRY
    DECLARE @idResError INT;
    EXEC SP_CrearReserva 1, 9999, '1A', 10000.00, 1, @idResError OUTPUT;
END TRY
BEGIN CATCH
    PRINT 'ERROR (esta bien que de error): ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- 7.3. Intentar registrar equipaje excediendo peso (debe fallar)
PRINT '7.3. Intentando registrar equipaje de mano excediendo peso (debe fallar)...';
BEGIN TRY
    DECLARE @idEqError INT;
    EXEC SP_RegistrarEquipaje 1, 15.0, 'de mano', @idEqError OUTPUT;
END TRY
BEGIN CATCH
    PRINT 'ERROR (esta bien que de error): ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- 7.4. Intentar hacer check-in duplicado (debe fallar)
PRINT '7.4. Intentando hacer check-in duplicado (debe fallar)...';
BEGIN TRY
    DECLARE @idChkError INT;
    EXEC SP_RealizarCheckIn 11, 1, @idChkError OUTPUT;
END TRY
BEGIN CATCH
    PRINT 'ERROR (esta bien que de error): ' + ERROR_MESSAGE();
END CATCH
PRINT '';

-- 7.5. Intentar cancelar reserva ya cancelada (debe fallar)
PRINT '7.5. Intentando cancelar reserva ya cancelada (debe fallar)...';
BEGIN TRY
    EXEC SP_CancelarReserva 12, 'Intento de cancelación duplicada';
END TRY
BEGIN CATCH
    PRINT 'ERROR (esta bien que de error): ' + ERROR_MESSAGE();
END CATCH
PRINT '';

PRINT 'FLUJO 7 COMPLETADO';
PRINT '';
PRINT '============================================================';
PRINT '';

------------------------------------------------------------
-- FLUJO 8: CONSULTAS FINALES Y VERIFICACIÓN
------------------------------------------------------------
PRINT '--- FLUJO 8: CONSULTAS FINALES Y VERIFICACIÓN ---';
PRINT '';

-- 8.1. Historial de múltiples clientes
PRINT '8.1. Consultando historial del cliente 1...';
EXEC SP_ConsultarHistorialCliente 1;
PRINT '';

PRINT '8.2. Consultando historial del cliente 3...';
EXEC SP_ConsultarHistorialCliente 3;
PRINT '';

-- 8.2. Disponibilidad de todos los vuelos creados
PRINT '8.3. Verificando disponibilidad de vuelos creados...';
EXEC SP_ObtenerDisponibilidadVuelo 10;
PRINT '';

-- 8.3. Reporte final de clientes frecuentes (Pasamos la cantidad de vuelos minimos que queremos para el reporte)
PRINT '8.4. Reporte final de clientes frecuentes...';
PRINT 'Vuelos minimos 1';
EXEC SP_ClientesFrecuentes 1;
PRINT 'Vuelos minimos 3';
EXEC SP_ClientesFrecuentes 3;
PRINT '';

PRINT 'FLUJO 8 COMPLETADO';
PRINT '';

PRINT '============================================================';
PRINT '=== FIN DE PRUEBAS ===';
PRINT '============================================================';
GO