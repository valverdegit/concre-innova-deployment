# Correo real con Gmail

Remitente: `innovaconcre@gmail.com`, con nombre visible **Concre Innova**.
El servidor es `smtp.gmail.com`, puerto `587`, con STARTTLS.
`UseSsl=false` selecciona STARTTLS; `true` se reserva para TLS implicito en 465.

Configurar los secretos **del entorno demo** del repositorio de deployment:

- `EMAIL_USERNAME`: direccion completa de la cuenta Gmail del proyecto.
- `EMAIL_PASSWORD`: contraseña de aplicacion de Google, no la contraseña normal.

El workflow `Deploy demo applications` configura los valores en Azure antes de
publicar la API. Las siguientes ejecuciones conservan esta configuracion y el
provisionamiento Bicep usa los mismos valores; no se vuelve al sandbox.
El password se pasa mediante un archivo temporal que se elimina al terminar.

El deploy verifica la autenticacion SMTP sin enviar mensajes genericos de prueba.
Los correos de la aplicacion se envian al destinatario de cada accion:

- Registro de cliente: bienvenida al correo que ingreso ese cliente.
- Recuperar contraseña: codigo de seis digitos al correo de esa cuenta.
- Restablecimiento completado: confirmacion al correo del mismo usuario.

El workflow manual `Verify welcome and password recovery emails` verifica el flujo
completo contra la API publicada. Crea una cuenta temporal con un alias Gmail del
proyecto, comprueba en la bandeja que llegaron bienvenida y codigo, utiliza ese
codigo y prueba el inicio de sesion con la nueva contraseña. Solo consulta los
mensajes de ese alias y no registra contraseñas, tokens ni codigos. No se ejecuta
automaticamente con cada deploy; cada ejecucion manual agrega una cuenta de prueba.

Los codigos de recuperacion van al correo registrado de cada usuario. Las cuentas
ficticias o con direcciones que nadie controla no podran recibirlos. La API usa el
mismo servicio para bienvenida, recuperacion, cambio de contraseña, respuestas a
consultas y cambios de cotizacion. No hay que modificar el frontend ni la base.

Si Google rechaza la autenticacion, actualizar `EMAIL_PASSWORD` con una contraseña
de aplicacion vigente y repetir el deploy. Cambiar la contraseña normal de Gmail
puede revocar sus contraseñas de aplicacion. Gmail aplica limites diarios de envio;
esta configuracion esta destinada al volumen de una demostracion del proyecto.

Documentacion oficial:
https://developers.google.com/workspace/gmail/imap/imap-smtp
https://support.google.com/accounts/answer/185833?hl=es
