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

El repositorio deja de incluir filas exportadas de clientes, credenciales,
pedidos y otros datos transaccionales. Las versiones antiguas en Git conservan
esas filas: la eliminación del historial requiere un trabajo coordinado de
reescritura de ramas y clones. Si esas credenciales se usaron fuera de la demo,
deben rotarse; eliminar el archivo actual no revoca copias previas.

Los JWT siguen en almacenamiento local; la política CSP reduce la superficie
de scripts, pero no convierte ese almacenamiento en una cookie HttpOnly.
Los códigos de recuperación, límites e imágenes usan estado local de instancia;
antes de escalar a varias instancias se necesita almacenamiento y límites
compartidos. Las firmas y cuotas de imágenes no sustituyen un antivirus ni un
servicio de análisis de archivos.

El frontend usa Vite y Jest. `npm ci`, `npm test -- --watchAll=false --runInBand`
y `npm run build` conservan la carpeta de salida `build`. Solo se exponen las
variables públicas con prefijo `REACT_APP_`; nunca colocar secretos en ellas.
