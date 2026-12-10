# Preparación de la versión de seguridad

Antes de desplegar la API seleccionada en el manifiesto, ejecutar la migración
`20261209_SeguridadCredencialesYSesiones.sql` desde el workflow de migraciones.
La validación de CI usa un SQL Server efímero, aplica el script dos veces y prueba
registro, actualización de hashes y revocación de sesiones. No utiliza Azure.

La migración amplía el hash y agrega un sello por cuenta. Conserva los datos y
acepta los procedimientos del API anterior durante la transición. Después de
que una cuenta migre a PBKDF2 al iniciar sesión, no se debe volver a una API que
solo entienda SHA256. Un rollback debe conservar el lector de ambos formatos.
Los tokens anteriores carecen del sello y requieren iniciar sesión nuevamente.
Cambiar contraseña, correo o rol revoca las sesiones. Cerrar sesión revoca las
sesiones de esa cuenta en todos los dispositivos. El límite absoluto es ocho horas.

Las imágenes privadas nuevas se guardan fuera de `wwwroot`. Las antiguas se
sirven por el mismo controlador autenticado. El frontend pide estos archivos con
Bearer y presenta una URL temporal del navegador. Conservar el almacenamiento
persistente de ambos directorios al desplegar para no perder adjuntos.

Se depuraron las filas SQL exportadas del historial de las 13 ramas de la API.
El nuevo SHA de main conserva exactamente el arbol de codigo de la version
revisada anterior. Los colaboradores deben clonar de nuevo; no deben fusionar
ni volver a publicar el historial anterior. Los PR y caches internos de GitHub
pueden conservar los objetos antiguos: su retirada requiere GitHub Support.
Si esas credenciales se usaron fuera de la demo, deben rotarse; la limpieza no
revoca copias descargadas previamente.

El deploy de API usa explicitamente `az webapp deploy --clean false` para
conservar los adjuntos existentes. La migracion espera el arranque de Azure SQL
serverless antes de ejecutar SQL y verifica el esquema al terminar.

Los JWT siguen en almacenamiento local; la política CSP reduce la superficie
de scripts, pero no convierte ese almacenamiento en una cookie HttpOnly.
Los códigos de recuperación, límites e imágenes usan estado local de instancia;
antes de escalar a varias instancias se necesita almacenamiento y límites
compartidos. Las firmas y cuotas de imágenes no sustituyen un antivirus ni un
servicio de análisis de archivos.

El frontend usa Vite y Jest. `npm ci`, `npm test -- --watchAll=false --runInBand`
y `npm run build` conservan la carpeta de salida `build`. Solo se exponen las
variables públicas con prefijo `REACT_APP_`; nunca colocar secretos en ellas.
