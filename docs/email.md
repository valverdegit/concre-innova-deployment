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

Cada deploy envia un solo correo de prueba **a la misma cuenta del proyecto**,
con asunto `Prueba SMTP de Concre Innova`; no envia pruebas a clientes.
La aceptacion SMTP confirma que Gmail acepto el mensaje. Revisar Entrada o Spam
para comprobar su ubicacion final.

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
