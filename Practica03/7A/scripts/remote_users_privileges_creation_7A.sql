SET NAMES utf8mb4;
-- Fuente: MTI-MarcoRH/Praticas_BDN_MATRICULA, rama Practica03.
-- Adaptado a matricula 240666; CREATE USER IF NOT EXISTS conserva contrasenas.
USE db_test;

/* ============================================================
   CREACIÓN DE USUARIOS REMOTOS
   ============================================================ */

CREATE USER IF NOT EXISTS 'marco.ramirez'@'%'
IDENTIFIED BY 'Cambiar_240666_marco!';

CREATE USER IF NOT EXISTS 'luis.david'@'%'
IDENTIFIED BY 'Cambiar_240666_luis!';

CREATE USER IF NOT EXISTS 'ivan.macin'@'%'
IDENTIFIED BY 'Cambiar_240666_ivan!';

CREATE USER IF NOT EXISTS 'ivan.ojeda'@'%'
IDENTIFIED BY 'Cambiar_240666_luis!';

CREATE USER IF NOT EXISTS 'jose.luis'@'%'
IDENTIFIED BY 'Cambiar_240666_ivan!';

CREATE USER IF NOT EXISTS 'alan.cruz'@'%'
IDENTIFIED BY 'Cambiar_240666_alan!';


/* ============================================================
   ASIGNACIÓN DE PRIVILEGIOS DIRECTOS
   ============================================================ */

/*
IMPORTANTE:
Este privilegio solamente debe asignarse al usuario administrador
*/

GRANT ALL PRIVILEGES ON *.*
TO 'luis.david'@'%';


/*
Asignar privilegios CRUD sobre la base db_test. solo 1 vez al usuario sin rol
no es considerada una buena práctica ya podría generar problemas de seguridad,
pero es para fines de aprendizaje.
*/

-- Ejemplo conservado para aprendizaje; ivan.macin mantiene unregistered.
-- GRANT SELECT, INSERT, UPDATE, DELETE
-- ON db_test.*
-- TO 'ivan.macin'@'%';


/* ============================================================
   CREACIÓN DE ROLES PARA EL SISTEMA E-COMMERCE
   ============================================================ */

CREATE ROLE IF NOT EXISTS 'super_admin';
CREATE ROLE IF NOT EXISTS 'admin';
CREATE ROLE IF NOT EXISTS 'saler';
CREATE ROLE IF NOT EXISTS 'buyer';
CREATE ROLE IF NOT EXISTS 'support';
CREATE ROLE IF NOT EXISTS 'common';
CREATE ROLE IF NOT EXISTS 'unregistered';


/* ============================================================
   ASIGNACIÓN DE PRIVILEGIOS A LOS ROLES
   ============================================================ */

/* SUPERADMIN */
GRANT ALL PRIVILEGES
ON *.*
TO 'super_admin';

/* ADMIN */
GRANT ALL PRIVILEGES
ON db_test.*
TO 'admin';


/* SUPPORT */
GRANT SELECT, INSERT, UPDATE
ON db_test.tb_users
TO 'support';

GRANT SELECT, UPDATE
ON db_test.tb_products
TO 'support';

GRANT SELECT, INSERT, UPDATE
ON db_test.tbc_categories
TO 'support';

GRANT SELECT, INSERT, UPDATE
ON db_test.tbd_products_categories
TO 'support';



/* SELLER */
GRANT SELECT, INSERT, UPDATE
ON db_test.tb_products
TO 'saler';

GRANT SELECT
ON db_test.tbc_categories
TO 'saler';

/* ============================================================
   ASIGNACIÓN DE ROLES A LOS USUARIOS
   ============================================================ */

-- Este deben ser ustedes
GRANT 'super_admin'
TO 'luis.david'@'%';

-- Este debe ser el Prof. Marco
GRANT 'admin'
TO 'marco.ramirez'@'%';

-- SOPORTE
GRANT 'support'
TO 'ivan.ojeda'@'%';

-- VENDEDORES
GRANT 'saler'
TO 'alan.cruz'@'%';

GRANT 'saler'
TO 'jose.luis'@'%';

/* ============================================================
   ESTABLECER ROLES PREDETERMINADOS
   ============================================================ */

/*
Esto permite que el rol se active automáticamente cuando
el usuario inicia sesión.
*/
SET DEFAULT ROLE 'super_admin'
TO 'luis.david'@'%';

SET DEFAULT ROLE 'admin'
TO 'marco.ramirez'@'%';

SET DEFAULT ROLE 'support'
TO 'ivan.ojeda'@'%';

SET DEFAULT ROLE 'saler'
TO 'alan.cruz'@'%';
SET DEFAULT ROLE 'saler'
TO 'jose.luis'@'%';


/* ============================================================
   MENSAJE DE CONFIRMACIÓN
   ============================================================ */

SELECT "Los usuarios y privilegios han sido creados correctamente" AS mensaje;






/* USUARIO NO REGISTRADO */
GRANT 'unregistered' TO 'ivan.macin'@'%';
SET DEFAULT ROLE 'unregistered' TO 'ivan.macin'@'%';


USE db_test;

GRANT SELECT ON db_test.tb_logs TO support,saler;
GRANT SELECT ON db_test.vw_trazabilidad_categorias TO support,saler;
GRANT SELECT ON db_test.vw_trazabilidad_productos TO support,saler;
GRANT SELECT ON db_test.vw_trazabilidad_usuarios TO support,saler;
