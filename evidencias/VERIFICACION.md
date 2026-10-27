# Registro de verificación · 27 de octubre de 2026

## VPS observado

| Comprobación | Resultado |
|---|---|
| Compose `matricula240666` | PostgreSQL, MySQL, pgAdmin y phpMyAdmin activos |
| Estado de los motores | PostgreSQL y MySQL healthy |
| PostgreSQL externo | `cityreport.com.mx:40666` responde por TCP |
| MySQL externo | `cityreport.com.mx:40667` responde por TCP |
| pgAdmin / phpMyAdmin | Puertos publicados 40668 / 40669 |
| Cuentas de aplicación | Seis logins autenticaron en ambos motores; las claves no se registran aquí |
| Productos / categorías | 15,007 / 100 |
| Propiedad de productos | Alan 5,000; José 10,000; Luis 7 |
| Relaciones producto-categoría en MySQL | 28,653 |
| Vista de categorías MySQL | Ivan Ojeda (`ivan.ojeda`, `support`): 99 eventos |

## Pendiente de la lista de cotejo

- **Firewall:** las conexiones están abiertas a cualquier origen. Falta limitarlas a las IP autorizadas para acreditar el punto de seguridad de red.
- **Evidencia de los diez casos:** hay scripts SQL transaccionales para ambos motores, pero faltan capturas actuales de cada ejecución en PostgreSQL y MySQL. No se marcan como casos demostrados hasta adjuntar esas capturas.

Las consultas en `sql/verify_mysql.sql` y `sql/verify_postgresql.sql` permiten repetir la revisión. Las modificaciones demostrativas deben ejecutarse con `ROLLBACK` según cada script.

No se incluyen el `.env`, secretos, contraseñas de servicio, credenciales SSH ni respaldos con datos privados.
