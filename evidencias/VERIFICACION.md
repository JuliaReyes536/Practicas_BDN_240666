# Registro de verificación · 26 de octubre de 2026

## Comprobaciones ejecutadas

| Comprobación | Resultado |
|---|---|
| Resolución de `cityreport.com.mx` | `177.7.61.91` |
| Acceso externo PostgreSQL TCP 40666 | Conexión TCP correcta |
| Acceso externo MySQL TCP 40667 | Conexión TCP correcta |
| Acceso externo pgAdmin TCP 40668 | Conexión TCP correcta |
| Acceso externo phpMyAdmin TCP 40669 | Conexión TCP correcta |
| Autenticación de las seis cuentas de aplicación en ambos motores | Correcta; credenciales omitidas |
| Productos y categorías | 15,007 productos; 100 categorías |
| Propietarios de productos | Alan 5,000; José 10,000; Luis 7 |
| Relaciones producto-categoría compatibles | 28,653 |

Las comprobaciones de red y autenticación se hicieron contra el VPS activo. Las
consultas detalladas y los casos SQL repetibles están en `sql/`. Los casos de
modificación de datos usan transacciones y deben ejecutarse con `ROLLBACK`; este
registro no los presenta como capturas ni como evidencia visual de pgAdmin.

## Pendiente de la lista de cotejo

El firewall acepta conexiones a los puertos publicados desde cualquier IP,
según la decisión de despliegue. Por ello todavía falta restringir el origen a
las IP autorizadas para satisfacer el control de acceso de red. No se afirma
cumplimiento total de ese punto.

Las contraseñas reales y el archivo `.env` no forman parte de este repositorio.
