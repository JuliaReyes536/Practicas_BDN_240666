# Entrega · Unidad 1 · Bases de Datos en la Nube

**Estudiante:** Luis Flores · **Matrícula:** 240666 · **Grupo:** 7A  
**Asignatura:** Bases de Datos en la Nube · Optativa I  
**Docente:** M.T.I. Marco Antonio Ramírez Hernández

## Manual

Consulta [Reporte_Unidad1_240666.pdf](Reporte_Unidad1_240666.pdf). Incluye la instalación local compartida de PostgreSQL/pgAdmin y el despliegue individual VPS de PostgreSQL/MySQL, configuración de puertos, cuentas, roles, distribución de productos, trazabilidad, verificación y respaldo.

## Configuración del despliegue

- [docker-compose.yml](docker-compose.yml): servicios y volúmenes de PostgreSQL, MySQL, pgAdmin y phpMyAdmin.
- [.env.example](.env.example): plantilla sin credenciales reales. Completa `.env` en el servidor; nunca lo agregues a Git.
- [sql/](sql/): scripts de roles y verificaciones de ambos motores.
- [evidencias/VERIFICACION.md](evidencias/VERIFICACION.md): resultados observados y pendientes de la lista de cotejo.

| Servicio | Acceso |
|---|---|
| PostgreSQL | `cityreport.com.mx:40666` |
| MySQL | `cityreport.com.mx:40667` |
| pgAdmin | `http://cityreport.com.mx:40668` |
| phpMyAdmin | `http://cityreport.com.mx:40669` |

La instancia comprobada contiene 15,007 productos, 100 categorías y 28,653 relaciones producto-categoría. La propiedad verificada es Alan 5,000, José 10,000 y Luis 7. El soporte `ivan.ojeda` tiene 99 eventos de categorías en la vista MySQL.

## Lista de cotejo: estado transparente

Los servicios, los accesos y la distribución de datos se verificaron en el VPS. Falta limitar el firewall a las IP autorizadas y adjuntar capturas actuales que muestren los diez casos en ambos motores; por ello esta entrega no declara cumplimiento del 100 % todavía.

## Seguridad

El repositorio no contiene `.env` ni claves de servicio o SSH. Conserva las contraseñas de aplicación en el `.env` privado del VPS. No ejecutes `docker compose down -v` sobre el proyecto activo.
