CREATE DATABASE SecurityReview;
GO
USE SecurityReview;
CREATE TABLE dbo.Roles(IdRol INT PRIMARY KEY,NombreRol VARCHAR(50));
INSERT dbo.Roles VALUES(1,'Administrador'),(2,'Vendedor'),(3,'Cliente'),(4,'Inactivo');
CREATE TABLE dbo.Usuarios(
 IdUsuario INT IDENTITY PRIMARY KEY,Nombre VARCHAR(100),Apellido VARCHAR(100),
 Correo VARCHAR(150) UNIQUE,ContrasenaHash VARCHAR(64) NOT NULL,Telefono VARCHAR(20),
 IdRol INT REFERENCES dbo.Roles(IdRol),Estado VARCHAR(20) DEFAULT 'Activo');
CREATE TABLE dbo.Clientes(
 IdCliente INT IDENTITY PRIMARY KEY,IdUsuario INT REFERENCES dbo.Usuarios(IdUsuario),
 Nombre VARCHAR(100),Apellido VARCHAR(100),Correo VARCHAR(150),Telefono VARCHAR(20),
 Direccion VARCHAR(255),Estado VARCHAR(20),FechaRegistro DATETIME);
CREATE TABLE dbo.IntentosLogin(IdUsuario INT);
GO
