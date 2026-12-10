IF COL_LENGTH('dbo.Usuarios', 'SecurityStamp') <> 16
    OR COL_LENGTH('dbo.Usuarios', 'ContrasenaHash') <> 255
    OR COL_LENGTH('dbo.Usuarios', 'SecurityStamp') IS NULL
    THROW 51000, 'Security credential columns are missing or incorrect.', 1;
IF OBJECT_ID('dbo.TR_Usuarios_RevokeSessions', 'TR') IS NULL
    OR OBJECT_ID('dbo.HashCredential', 'FN') IS NULL
    THROW 51001, 'Session revocation trigger or credential function is missing.', 1;
IF OBJECT_DEFINITION(OBJECT_ID('dbo.SP_RegistrarCliente')) NOT LIKE '%HashCredential%'
    OR OBJECT_DEFINITION(OBJECT_ID('dbo.SP_RestablecerContrasena')) NOT LIKE '%HashCredential%'
    THROW 51002, 'Credential procedures were not migrated.', 1;
SELECT 'SECURITY_SCHEMA_VERIFIED' AS Result;
