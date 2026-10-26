# MySQL — matrícula 240666

Integración basada en la estructura del ZIP 240793 y adaptada al esquema y usuarios del proyecto 240666. Base: db_test. Conexión local: localhost:40666.

Se conservan Practica02 y Practica03. Mysql contiene Backups, Scripts, Querys, seeds y evidencias como el proyecto de referencia. No se importan cuentas ni personas del respaldo ajeno.

1. Respaldar la base existente.
2. Ejecutar Scripts/instalar_db_test.sql con una cuenta administradora. Mantiene datos y agrega columnas/tablas; reemplaza triggers y vistas.
3. Ejecutar seeds/01_usuarios.sql y cargar los 5,000 productos del CSV original usando seeds/02_productos_portable.sql (solo si aún no están cargados). Este SQL funciona en Workbench sin habilitar LOCAL INFILE. seeds/02_productos.sql es la alternativa de importación directa del CSV.
4. Ejecutar seeds/03_categorias.sql. Incluye cuatro categorías y una asignación de demostración por ID, documentada y reproducible.
5. Ejecutar Querys/consulta_de_verificacion.sql y Querys/probar_operaciones_rollback.sql. Los campos *_ok deben devolver 1. Las pruebas se revierten; los AUTO_INCREMENT pueden avanzar.

Los usuarios de aplicación usan example.test y hashes aleatorios sin contraseña de acceso conocida; son datos de práctica. Las cuentas MySQL existentes no cambian de contraseña; las faltantes usan los ejemplos originales de tus scripts. Las cuentas adicionales del servidor permanecen.

Pedidos, detalles, compras y pagos se verifican con transacciones revertidas y permanecen sin datos de negocio inventados. No se descuenta inventario automáticamente. Las vistas respetan los permisos del lector.

## Resultado real — 7 de octubre de 2026

Instalado en MySQL 8.0.46, localhost:40666, base db_test, y consultado desde MySQL Workbench. Conserva las cuentas previas y añade las seis del proyecto: luis.david, marco.ramirez, ivan.ojeda, alan.cruz, jose.luis e ivan.macin.

- 9 tablas, 17 vistas, 27 triggers y 3 procedimientos. tbc_categories y tbd_products_categories son tablas físicas con los nombres de la rama Practica03; tb_categories y tb_product_categories son vistas de compatibilidad.
- 6 usuarios de aplicación, 5,000 productos del CSV propio, 4 categorías, 5,000 asociaciones de demostración y 10,010 eventos persistentes en bitácora.
- Los 45,000 campos de productos coinciden con el CSV; claves únicas, relaciones, importes, auditoría, bajas/restauración y permisos comprobados con datos reales del servidor.
- Las pruebas de pedidos y pagos se ejecutaron y revirtieron; no quedan movimientos de prueba. Todos los resultados *_ok devuelven 1.

Evidencias: [datos y permisos](evidencias/datos_y_permisos_20261007.txt), [verificación](evidencias/consulta_de_verificacion_20261007.txt), [operaciones revertidas](evidencias/probar_operaciones_rollback_20261007.txt).

Backups/DB Con Datos.sql y Backups/DB Estructura.sql son respaldos finales del servidor. antes_integracion_20261007.sql conserva la base antes de los cambios. Restaurar un dump reemplaza sus tablas: usar una base de prueba o guardar primero el estado actual.

Querys/verificar_datos.cjs ejecuta la comparación completa, consultas, pruebas y permisos. Requiere Node.js y MYSQL_PWD configurada temporalmente para la cuenta root; no guarda la contraseña de root. Los ejemplos de contraseña de las seis cuentas son los de los scripts originales.

## Estructura y comentarios del repositorio docente

Fuente revisada: https://github.com/MTI-MarcoRH/Praticas_BDN_MATRICULA/tree/Practica03, commit 4ae4fc54b7d75acbaedf4019ce7f6a698fc91609. Se comprobaron ambas ramas: master y Practica03. La segunda contiene los scripts, respaldos y semillas.

Se conservan Practica02 y Practica03 y sus carpetas scripts, queries, seeds y backups. Los scripts de usuarios mantienen las secciones y comentarios del docente: creación de usuarios, privilegios directos, creación de roles, privilegios de roles, asignación de roles, roles predeterminados y confirmación. Se sustituyen únicamente los usuarios, las contraseñas de ejemplo y los nombres de roles ya usados por este proyecto. Las variantes 7A y 7B se ejecutan contra db_test, que es la base local solicitada.

Los ejemplos de CRUD directo quedan comentados para ivan.macin, que conserva su rol unregistered sin acceso a datos. Se crean buyer y common como roles del esquema docente sin asignarlos a los seis usuarios. No se importan las cuentas del profesor ni de otros alumnos. Los logs mantienen el rol histórico de cada operación; el rol actual del usuario se consulta por separado.

Querys/ejecutar_todos.cjs ejecuta todos los instaladores modulares, los cuatro scripts de cuentas de las prácticas, sus verificaciones y las pruebas transaccionales. Las semillas ya cargadas y los dumps de restauración se conservan como recursos; no se vuelven a importar sobre los mismos registros. Evidencia: [ejecución completa](evidencias/ejecucion_completa_20261007.txt).

## Autoría y roles: corrección verificada

La carga persistente se realizó realmente como root@localhost: 6 usuarios de aplicación, 5,000 productos, 4 categorías y 5,000 relaciones. Sus 10,010 registros históricos conservan usuario, rol y fecha; no se atribuyen esas operaciones a los vendedores por el nombre del archivo de semilla.

El repositorio docente calcula roles actuales desde mysql.role_edges al consultar las vistas. El ZIP adicional intentaba guardar CURRENT_ROLE() en triggers, con un respaldo de roles por nombre de usuario. En un trigger, CURRENT_ROLE() pertenece al contexto del DEFINER: la prueba mostró saler activo en la conexión de Alan pero NONE en la bitácora. Se corrigió con Scripts/04_autoria_bitacora.sql: captura USER(), resuelve la cuenta según usuario y HOST y guarda sus roles ASIGNADOS en el momento de la operación. Estos roles asignados no se presentan como los roles activos de la sesión. Los roles activos se comprueban desde la propia conexión en las pruebas.

tb_logs ahora conserva entity_id y related_id para asociar cada evento con IDs exactos, db_account para la cuenta MySQL y role_source para distinguir ASSIGNED_ROLES_AT_EVENT de LEGACY_UNSPECIFIED. El origen histórico sin esta captura permanece marcado como histórico. La columna rol de tb_users es el rol de la aplicación, distinto del rol de la cuenta que insertó ese usuario.

Las vistas de relaciones separan inserted_by de updated_by. Un UPDATE ya no reemplaza al creador. La bitácora protege db_user, db_role, db_account y role_source frente a cambios posteriores.

Pruebas con las cuentas de Alan, José, Iván, Marco y Luis verificaron identidad, HOST, rol activo de sesión, roles asignados en el evento e IDs correctos. Se intentó cambiar la autoría y se comprobó su conservación. Todas las pruebas se revirtieron y se comprobó que los registros históricos siguen iguales.

Consultas: [verificar_autoria.sql](Querys/verificar_autoria.sql). Evidencia: [pruebas de autoría](evidencias/pruebas_autoria_20261007.txt). Respaldo previo: Backups/antes_correccion_autoria_20261007.sql.
