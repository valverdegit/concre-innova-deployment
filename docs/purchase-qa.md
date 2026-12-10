# Correcciones funcionales del 10 de diciembre de 2026

Esta versión corrige los comprobantes que indicaban pago confirmado para pedidos pendientes, moneda y fechas; exige presentación al comprar productos con variantes y agrega el listado completo de notificaciones. Las facturas anuladas no cuentan como importe por cobrar. El total del historial excluye pedidos cancelados.

Antes del deploy, ejecutar `migrate-demo-database.yml` con el SHA del API aprobado por el manifiesto y `20261210_CorreccionesCompraYFacturas.sql`. La migración no elimina pedidos, pagos ni archivos. Después ejecutar `deploy-demo.yml` con ambos SHA del manifiesto.

Validación: 92 pruebas frontend, build, 118 pruebas unitarias API y regresión de compra/facturación en SQL Server aislado. El CI aplica la migración dos veces y comprueba variante obligatoria, precio, fecha, reserva/devolución de stock, anulación al cancelar, filtros y exclusión de anuladas del cobro. La regresión de credenciales permanece en su trabajo separado.

La revisión manual recorrió panel, inventario, productos, categorías, cotizaciones, pedidos, facturas, chat, consultas, usuarios, permisos, reportes, información de empresa y bitácora; también perfil, cotizaciones, contacto, asesor y visualizador del cliente, y navegación restringida del vendedor. Las comprobaciones de escritura se limitaron a validaciones y datos QA. No se enviaron respuestas a clientes ni se cambiaron roles, contraseñas o permisos para probarlos.
