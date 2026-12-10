-- Read-only checks after applying the role/privacy migration in the demo database.
SET NOCOUNT ON;
IF COL_LENGTH('dbo.Chats','CompartidaConSoporte') IS NULL
    THROW 53000,'Missing support-sharing column',1;
IF NOT EXISTS(SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID('dbo.Chats') AND name='CompartidaConSoporte' AND is_nullable=0 AND TYPE_NAME(user_type_id)='bit')
    THROW 53001,'Invalid support-sharing column definition',1;
IF OBJECT_ID('dbo.SP_AdministrarRolUsuario','P') IS NULL
    THROW 53002,'Missing restricted role operation',1;
IF NOT EXISTS(SELECT 1 FROM sys.parameters WHERE object_id=OBJECT_ID('dbo.SP_AdministrarRolUsuario') AND name='@ActorId')
    THROW 53003,'Role operation must require the authenticated actor',1;
IF EXISTS(SELECT 1 FROM sys.parameters WHERE object_id=OBJECT_ID('dbo.SP_AdministrarRolUsuario') AND name IN('@Contrasena','@Correo','@Nombre','@Telefono'))
    THROW 53004,'Role operation accepts personal credentials',1;
IF OBJECT_DEFINITION(OBJECT_ID('dbo.SP_AdministrarRolUsuario')) NOT LIKE '%sp_getapplock%'
    THROW 53005,'Missing concurrent-role protection',1;
IF NOT EXISTS(SELECT 1 FROM dbo.Usuarios WHERE IdRol=1 AND Estado='Activo')
    THROW 53006,'No active administrator',1;
IF OBJECT_DEFINITION(OBJECT_ID('dbo.SP_ObtenerChatsAdmin')) NOT LIKE '%CompartidaConSoporte=1%'
 OR OBJECT_DEFINITION(OBJECT_ID('dbo.SP_ObtenerResumenChatsAdmin')) NOT LIKE '%CompartidaConSoporte=1%'
 OR OBJECT_DEFINITION(OBJECT_ID('dbo.SP_EscalarChatASoporte')) NOT LIKE '%CompartidaConSoporte = 1%'
 OR OBJECT_DEFINITION(OBJECT_ID('dbo.SP_RegistrarMensajeChat')) NOT LIKE '%CompartidaConSoporte=1%'
    THROW 53007,'Support-sharing guards missing from procedures',1;
IF EXISTS(SELECT 1 FROM dbo.Chats WHERE Estado='Escalado' AND CompartidaConSoporte=0)
    THROW 53008,'Escalated conversation not backfilled',1;
PRINT 'ROLE_PRIVACY_MIGRATION_VERIFIED';
