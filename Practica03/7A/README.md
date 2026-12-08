# Practica 03 - 7A - Luis David

Base: db_test. Servidor local: 127.0.0.1:40666.

Referencia: clon de MTI-MarcoRH/Praticas_BDN_MATRICULA, rama Practica03, commit 4ae4fc54b7d75acbaedf4019ce7f6a698fc91609. Se usa exclusivamente la base db_test (7A) del respaldo_0610.sql; db_test_7b no se importa.

Estructura: las cinco tablas originales, con sus columnas y llaves; doce triggers originales y tres vistas de trazabilidad. Sin tablas de ordenes, pagos ni procedimientos del ZIP.

Reparto confirmado, igual al de la bitacora 7A de Marco:
- alan.cruz / saler: 5000 productos del CSV propio de Luis, sin modificar sus 45000 campos.
- jose.luis / saler: cinco productos de ejemplo de 7A de Marco.
- root: los dos productos iniciales de 7A de Marco.
- ivan.ojeda / support: diez categorias y categorizacion de los 5007 productos.
- luis.david / super_admin: los seis usuarios de aplicacion conservados.
- marco.ramirez / admin e ivan.macin / unregistered: cuentas y contrasenas conservadas.

Las primeras diez categorias se conservan de 7A. Electronicos: 5006 productos; Unisex: un par de lentes. Las ocho categorias de ropa restantes permanecen disponibles sin asignaciones inventadas.

Los doce triggers guardan SUBSTRING_INDEX(USER(),'@',1): solo el nombre del autor. La bitacora existente tambien se normalizo; antes_quitar_host.sql conserva el respaldo anterior. Las vistas muestran inserted_by sin host. Los roles se consultan en mysql.role_edges, igual que Marco: son las asignaciones actuales, no una captura historica de roles activos. La vista de productos vincula el ID exacto extraido de la descripcion para evitar la consulta lenta de coincidencia de texto; conserva las columnas del docente.

En Workbench abrir queries/consultas_docente_adaptadas.sql y ejecutar todo. Resultados: evidencias/verificacion_7A.txt. Respaldo final: backups/db_test_con_datos.sql.

Instalar en una base vacia: configurar MYSQL_PWD temporalmente para root y ejecutar node Practica03/7A/queries/ejecutar_7A.cjs. El instalador usa cuentas reales, no repite semillas cargadas y ejecuta las verificaciones. Verificar: node Practica03/7A/queries/verificar_7A.cjs.

Los respaldos previos y semillas_anteriores son historial, no se ejecutan como parte de la entrega.

## Auditoria completa

Se compararon las cinco definiciones de tablas con el respaldo original de Marco, incluidos tipos, llaves y restricciones. Las pruebas comprueban datos propios, cuentas, permisos permitidos y prohibidos, claves foraneas, unicidad, UTF-8 con emojis, los doce triggers y trazabilidad despues de cambiar correo/apodo. Las operaciones de prueba se revierten.

Se limpiaron 60 permisos heredados de objetos anteriores. Las vistas relacionan los usuarios por ID exacto y filtran el host de la cuenta remota (`%`). No confundir `roles` del autor con el rol de cada usuario: las seis cuentas de aplicacion fueron insertadas por luis.david, por lo que el autor y su rol super_admin son correctos. La consulta final del archivo de verificacion muestra ambos conceptos por separado.

Prueba de instalacion: se monto todo desde una base temporal vacia usando las cuentas reales. Tambien se verifica que una segunda ejecucion no repita registros. Esa base temporal se elimina al terminar la auditoria.

Auditoria: node Practica03/7A/queries/auditoria_completa.cjs (MYSQL_PWD temporal de root). Evidencia: evidencias/auditoria_completa.txt. Los scripts 04, 05 y 06 documentan reparaciones del montaje anterior; 06 contiene revocaciones ya aplicadas y no debe repetirse como instalacion.
