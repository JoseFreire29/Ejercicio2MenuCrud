    SELECT idGenero, nombreGenero
    FROM [Catalogo].[Genero]
    ORDER BY nombreGenero;
END;
GO

CREATE OR ALTER PROCEDURE [Catalogo].[sp_InsertarGenero]
    @nombreGenero NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;

    IF NULLIF(LTRIM(RTRIM(@nombreGenero)), N'') IS NULL
    BEGIN
        THROW 51010, 'El nombre del genero es obligatorio.', 1;
    END;

    INSERT INTO [Catalogo].[Genero](nombreGenero)
    VALUES (LTRIM(RTRIM(@nombreGenero)));
END;
GO

CREATE OR ALTER PROCEDURE [Catalogo].[sp_ActualizarGenero]
    @idGenero INT,
    @nombreGenero NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM [Catalogo].[Genero] WHERE idGenero = @idGenero)
    BEGIN
        THROW 51011, 'El genero indicado no existe.', 1;
    END;

    IF NULLIF(LTRIM(RTRIM(@nombreGenero)), N'') IS NULL
    BEGIN
        THROW 51012, 'El nombre del genero es obligatorio.', 1;
    END;

    UPDATE [Catalogo].[Genero]
    SET nombreGenero = LTRIM(RTRIM(@nombreGenero))
    WHERE idGenero = @idGenero;
END;
GO

CREATE OR ALTER PROCEDURE [Catalogo].[sp_EliminarGenero]
    @idGenero INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM [Catalogo].[Genero] WHERE idGenero = @idGenero)
    BEGIN
        THROW 51013, 'El genero indicado no existe.', 1;
    END;

    DELETE FROM [Catalogo].[Genero]
    WHERE idGenero = @idGenero;
END;
GO

GRANT EXECUTE ON OBJECT::[Catalogo].[sp_ConsultarGeneros] TO [user_admin_streamflow];
GRANT EXECUTE ON OBJECT::[Catalogo].[sp_InsertarGenero] TO [user_admin_streamflow];
GRANT EXECUTE ON OBJECT::[Catalogo].[sp_ActualizarGenero] TO [user_admin_streamflow];
GRANT EXECUTE ON OBJECT::[Catalogo].[sp_EliminarGenero] TO [user_admin_streamflow];
GO

/* 11. PRUEBAS CONTROLADAS DE REGLAS DE NEGOCIO */
PRINT 'Prueba controlada: trigger de cancion inactiva. Debe mostrar error controlado y hacer rollback.';
BEGIN TRY
    INSERT INTO [Interaccion].[Reproduccion]
    (idUsuario, idCancion, paisReproduccion, duracionEscuchada, fueSaltada)
    VALUES (1, 22, 'Ecuador', 100, 0);
END TRY
BEGIN CATCH
    PRINT ERROR_MESSAGE();
END CATCH;
GO

PRINT 'Prueba pago aprobado';
INSERT INTO [Finanzas].[Pago](idSuscripcion, monto, metodoPago, resultado)
VALUES (1, 5.99, 'Tarjeta', 'Aprobado');

SELECT nombre, tipoUsuario
FROM [Seguridad].[Usuario]
WHERE idUsuario = 1;
GO

PRINT 'Prueba pago fallido';
INSERT INTO [Finanzas].[Pago](idSuscripcion, monto, metodoPago, resultado)
VALUES (1, 5.99, 'Tarjeta', 'Fallido');

SELECT nombre, tipoUsuario
FROM [Seguridad].[Usuario]
WHERE idUsuario = 1;
GO

PRINT 'Prueba trigger album';
INSERT INTO [Catalogo].[Album](idArtista, titulo, fechaLanzamiento, tipo)
VALUES (1, 'Album Test', '2026-04-25', 'Album');

SELECT TOP 5 *
FROM [Seguridad].[Notificacion]
ORDER BY fechaCreacion DESC;
GO

PRINT 'Prueba procedimiento Finanzas.SP_VencerSuscripciones';
UPDATE [Finanzas].[Suscripcion]
SET estadoSuscripcion = 'Activo',
    tipoPlan = 'Premium Individual',
    fechaVencimiento = DATEADD(DAY, -1, GETDATE())
WHERE idSuscripcion = 1;

EXEC [Finanzas].[SP_VencerSuscripciones];

SELECT estadoSuscripcion, tipoPlan, fechaVencimiento
FROM [Finanzas].[Suscripcion]
WHERE idSuscripcion = 1;
GO

/* 12. CURSOR PARA RECORRER USUARIOS */
DECLARE @idUsuario INT;
DECLARE @nombre NVARCHAR(100);

DECLARE cursor_usuarios CURSOR LOCAL FAST_FORWARD FOR
SELECT idUsuario, nombre
FROM [Seguridad].[Usuario];

OPEN cursor_usuarios;
FETCH NEXT FROM cursor_usuarios INTO @idUsuario, @nombre;

WHILE @@FETCH_STATUS = 0
BEGIN
    PRINT 'Usuario: ' + CAST(@idUsuario AS VARCHAR(20)) + ' - ' + @nombre;
    FETCH NEXT FROM cursor_usuarios INTO @idUsuario, @nombre;
END;

CLOSE cursor_usuarios;
DEALLOCATE cursor_usuarios;
GO

USE [master];
GO
ALTER DATABASE [StreamFlowDB] SET MULTI_USER;
GO

PRINT 'Script ejecutado correctamente. StreamFlowDB quedo lista para Python.';
GO