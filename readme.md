# Unidad 1 · Bases de Datos en la Nube

**Universidad Tecnológica de Xicotepec de Juárez · Ingeniería en Tecnologías de la Información e Innovación Digital**

| Dato | Valor |
|---|---|
| Estudiante | Luis Flores |
| Matrícula | 240666 |
| Grupo | 7A |
| Asignatura | Bases de Datos en la Nube · Optativa I |
| Docente | M.T.I. Marco Antonio Ramírez Hernández |

## Entregables

- [Despliegue reproducible](docker-compose.yml)
- [Plantilla de variables privadas](.env.example)
- [SQL de roles, permisos, trazabilidad y verificaciones](sql/)
- [Scripts de configuración y carga de relaciones](scripts/)
- [Registro de comprobaciones](evidencias/VERIFICACION.md)

## Alcance

El reporte separa el laboratorio local compartido de la instancia VPS individual. En el VPS funcionan PostgreSQL y MySQL en `db_test`, además de pgAdmin y phpMyAdmin. La configuración Compose asigna PostgreSQL a TCP 40666, MySQL a TCP 40667, pgAdmin a TCP 40668 y phpMyAdmin a TCP 40669.

Los seis logins de aplicación se mantienen iguales en los dos motores. No se guardan contraseñas reales en este repositorio: `scripts/configure_login_passwords.sh` las toma del `.env` privado del VPS. El rol de aplicación `saler` hereda el rol SQL `seller`.

## Roles de aplicación

| Usuario | Rol de aplicación | Rol SQL |
|---|---|---|
| `luis.david` | `super_admin` | `superadmin` |
| `marco.ramirez` | `admin` | `admin` |
| `ivan.ojeda` | `support` | `support` |
| `alan.cruz` | `saler` | `seller` |
| `jose.luis` | `saler` | `seller` |
| `ivan.macin` | `unregistered` | `not_registered` |

`ivan.macin` puede autenticarse, pero el rol `not_registered` no obtiene privilegios de lectura o escritura sobre las tablas de negocio. Por eso una interfaz puede rechazar la selección directa de `db_test` con ese usuario.

## Despliegue VPS

En un VPS nuevo, prepara `.env` a partir de `.env.example`, completa sus valores privados, protégelo y valida Compose antes de iniciar:

```bash
cp .env.example .env
nano .env
chmod 600 .env
sudo docker compose config --quiet
sudo docker compose up -d
sudo docker compose ps
```

Para el VPS existente, los archivos operativos están en `/home/Flores`. No ejecutar `docker compose down -v`: elimina los volúmenes con los datos.

### Paneles y clientes

- PostgreSQL externo: `cityreport.com.mx:40666`
- MySQL externo: `cityreport.com.mx:40667`
- pgAdmin: `http://cityreport.com.mx:40668`
- phpMyAdmin: `http://cityreport.com.mx:40669`

Para pgAdmin, registra el host Docker `postgres`, puerto `5432` y base `db_test`. Para phpMyAdmin, el host es `mysql` y el puerto interno `3306`. Los puertos de base de datos del VPS están publicados y el firewall actualmente permite conexiones desde cualquier IP; la lista de cotejo pide limitar a orígenes autorizados, por lo que ese punto requiere una regla de origen antes de considerarse conforme.

## SQL y comprobación

Aplica como administrador los scripts de cada motor en el orden descrito en el PDF. Las claves se configuran aparte desde el `.env` privado. Ejecuta `sql/verify_mysql.sql` y `sql/verify_postgresql.sql` para consultar roles, productos, categorías, asociaciones y trazabilidad. Las consultas son de solo lectura.

## Estado de los datos verificados

La instancia contiene 15,007 productos y 100 categorías. La distribución de propietarios verificada es Alan 5,000, José 10,000 y Luis 7. Las asociaciones producto-categoría compatibles con los productos y categorías presentes son 28,653. Las asociaciones nuevas se insertaron usando el login de soporte `ivan.ojeda`; los registros históricos no se reescribieron para atribuirlos a usuarios distintos.

## Seguridad y evidencia

El archivo `.env` y los respaldos no deben subirse a GitHub. El VPS comparte host con otros proyectos; opera únicamente el Compose `matricula240666` y los contenedores `*240666`. El registro de comprobaciones indica qué se validó desde fuera y qué requiere limitar el firewall para cumplir completamente la lista de cotejo.
