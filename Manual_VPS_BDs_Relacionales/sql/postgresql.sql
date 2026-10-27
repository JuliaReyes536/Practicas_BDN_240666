-- Practica 03 | Julia Reyes | Matricula 240666 | PostgreSQL 18
-- Ejecutar en db_test con el administrador del contenedor.
-- Las claves de cuentas se configuran aparte desde el .env privado.
SET search_path = db_test, pg_catalog;

-- Roles del checklist, sin inicio de sesion propio.
DO $$
DECLARE role_name text;
BEGIN
  FOREACH role_name IN ARRAY ARRAY[
    'superadmin','admin','seller','buyer','support','common','not_registered'
  ] LOOP
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname=role_name) THEN
      EXECUTE format('CREATE ROLE %I NOLOGIN INHERIT', role_name);
    END IF;
  END LOOP;
END $$;
ALTER ROLE superadmin NOLOGIN INHERIT;
ALTER ROLE admin NOLOGIN INHERIT;
ALTER ROLE seller NOLOGIN INHERIT;
ALTER ROLE buyer NOLOGIN INHERIT;
ALTER ROLE support NOLOGIN INHERIT;
ALTER ROLE common NOLOGIN INHERIT;
ALTER ROLE not_registered NOLOGIN INHERIT;

-- Mantener las etiquetas que ya consume la aplicacion de Julia.
ALTER TYPE db_test.tb_users_rol_t ADD VALUE IF NOT EXISTS 'super_admin';
ALTER TYPE db_test.tb_users_rol_t ADD VALUE IF NOT EXISTS 'saler';
ALTER TYPE db_test.tb_users_rol_t ADD VALUE IF NOT EXISTS 'unregistered';
ALTER TABLE db_test.tb_users ALTER COLUMN rol SET DEFAULT 'unregistered';

-- Alcance restringido a db_test y su esquema.
GRANT CONNECT ON DATABASE db_test
  TO superadmin, admin, seller, buyer, support, common, not_registered;
GRANT USAGE ON SCHEMA db_test TO superadmin, admin, seller, buyer, support, common;
GRANT ALL PRIVILEGES ON DATABASE db_test TO admin;
GRANT ALL PRIVILEGES ON SCHEMA db_test TO admin;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA db_test TO admin;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA db_test TO admin;
GRANT ALL PRIVILEGES ON ALL FUNCTIONS IN SCHEMA db_test TO admin;
GRANT admin TO superadmin;

-- Vistas de auditoria que faltaban en el esquema PostgreSQL.
DROP VIEW IF EXISTS db_test.vw_trazabilidad_usuarios;
DROP VIEW IF EXISTS db_test.vw_trazabilidad_productos;
CREATE OR REPLACE VIEW db_test.vw_trazabilidad_usuarios AS
SELECT l.id, l.table_name, l.operation,
       split_part(l.db_user, '@', 1)::varchar(80) AS db_user,
       COALESCE(u.nickname, split_part(l.db_user, '@', 1)) AS nickname,
       u.rol, l.description, l.operation_date, l.operation_status,
       NULLIF(split_part(l.db_user, '@', 2), '') AS db_host
FROM db_test.tb_logs l
LEFT JOIN db_test.tb_users u ON u.nickname=split_part(l.db_user, '@', 1)
WHERE l.table_name='tb_users';
CREATE OR REPLACE VIEW db_test.vw_trazabilidad_productos AS
SELECT l.id, l.table_name, l.operation,
       split_part(l.db_user, '@', 1)::varchar(80) AS db_user,
       COALESCE(u.nickname, split_part(l.db_user, '@', 1)) AS nickname,
       u.rol, l.description, l.operation_date, l.operation_status,
       NULLIF(split_part(l.db_user, '@', 2), '') AS db_host
FROM db_test.tb_logs l
LEFT JOIN db_test.tb_users u ON u.nickname=split_part(l.db_user, '@', 1)
WHERE l.table_name='tb_products';
GRANT SELECT ON db_test.vw_trazabilidad_usuarios, db_test.vw_trazabilidad_productos TO support;

-- Objetos nuevos creados por el administrador siguen quedando administrables.
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname='admin') THEN
    EXECUTE 'ALTER DEFAULT PRIVILEGES FOR ROLE admin IN SCHEMA db_test GRANT ALL ON TABLES TO admin';
    EXECUTE 'ALTER DEFAULT PRIVILEGES FOR ROLE admin IN SCHEMA db_test GRANT ALL ON SEQUENCES TO admin';
    EXECUTE 'ALTER DEFAULT PRIVILEGES FOR ROLE admin IN SCHEMA db_test GRANT ALL ON FUNCTIONS TO admin';
  END IF;
END $$;

-- Soporte: usuarios, categorias y relaciones producto-categoria.
GRANT SELECT, INSERT, UPDATE ON db_test.tb_users TO support;
GRANT USAGE, SELECT ON SEQUENCE db_test.tb_users_id_seq TO support;
GRANT SELECT, UPDATE ON db_test.tb_products TO support;
GRANT SELECT, INSERT, UPDATE ON db_test.tbc_categories TO support;
GRANT USAGE, SELECT ON SEQUENCE db_test.tbc_categories_id_seq TO support;
GRANT SELECT, INSERT, UPDATE, DELETE ON db_test.tbd_products_categories TO support;
GRANT SELECT ON db_test.vw_trazabilidad_usuarios TO support;
GRANT SELECT ON db_test.vw_trazabilidad_productos TO support;
GRANT SELECT ON db_test.vw_trazabilidad_categorias TO support;
GRANT SELECT ON db_test.vw_trazabilidad_productos_categorias TO support;
GRANT SELECT ON db_test.vw_trazabilidad_products_users_providers TO support;

-- Seller y comprador: privilegio minimo necesario para cada operacion.
GRANT SELECT, INSERT, UPDATE ON db_test.tb_products TO seller;
GRANT USAGE, SELECT ON SEQUENCE db_test.tb_products_id_seq TO seller;
GRANT SELECT ON db_test.tbc_categories TO seller;
GRANT SELECT, INSERT, UPDATE ON db_test.tbd_products_users_providers TO seller;
GRANT SELECT ON db_test.tb_products, db_test.tbc_categories TO buyer, common;
GRANT SELECT, INSERT, UPDATE ON db_test.tb_carts TO buyer;
GRANT USAGE, SELECT ON SEQUENCE db_test.tb_carts_id_seq TO buyer;
GRANT SELECT, INSERT, UPDATE ON db_test.tbd_carts_items TO buyer;
GRANT SELECT, INSERT ON db_test.tb_buyer_orders TO buyer;
GRANT USAGE, SELECT ON SEQUENCE db_test.tb_buyer_orders_id_seq TO buyer;
GRANT SELECT, INSERT, UPDATE ON db_test.tbd_users_wishlist_products TO buyer;
-- not_registered solo puede conectarse: no recibe USAGE ni privilegios de datos.

-- Eliminar solo membresias heredadas de estas seis cuentas y aplicar las actuales.
DO $$
DECLARE m record;
BEGIN
  FOR m IN
    SELECT old_role.rolname AS role_name, login_role.rolname AS login_name
    FROM pg_auth_members am
    JOIN pg_roles old_role ON old_role.oid=am.roleid
    JOIN pg_roles login_role ON login_role.oid=am.member
    WHERE old_role.rolname IN ('super_admin','saler','unregistered')
      AND login_role.rolname IN ('luis.david','marco.ramirez','ivan.ojeda',
                                 'alan.cruz','jose.luis','ivan.macin')
  LOOP
    EXECUTE format('REVOKE %I FROM %I', m.role_name, m.login_name);
  END LOOP;
END $$;
GRANT superadmin TO "luis.david";
GRANT admin TO "marco.ramirez";
GRANT support TO "ivan.ojeda";
GRANT seller TO "alan.cruz";
GRANT seller TO "jose.luis";
GRANT not_registered TO "ivan.macin";
ALTER ROLE "luis.david" INHERIT;
ALTER ROLE "marco.ramirez" INHERIT;
ALTER ROLE "ivan.ojeda" INHERIT;
ALTER ROLE "alan.cruz" INHERIT;
ALTER ROLE "jose.luis" INHERIT;
ALTER ROLE "ivan.macin" INHERIT;

-- La traza identifica el login real y la IP cliente; no se reescriben eventos antiguos.
CREATE OR REPLACE FUNCTION db_test.audit_row_change() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog, db_test
AS $$
DECLARE
  row_data jsonb;
  affected_key text;
  op db_test.tb_logs_operation_t;
  client_host text;
BEGIN
  IF TG_OP='DELETE' THEN row_data := to_jsonb(OLD); ELSE row_data := to_jsonb(NEW); END IF;
  IF TG_TABLE_NAME='tbd_products_categories' THEN
    affected_key := 'category_id=' || COALESCE(row_data->>'category_id','?') ||
                    ', product_id=' || COALESCE(row_data->>'product_id','?');
  ELSE
    affected_key := COALESCE(row_data->>'id', row_data->>'ID', row_data->>'product_id',
                             row_data->>'user_id', 'composite-key');
  END IF;
  op := CASE TG_OP WHEN 'INSERT' THEN 'Create'::db_test.tb_logs_operation_t
                   WHEN 'UPDATE' THEN 'Update'::db_test.tb_logs_operation_t
                   ELSE 'Delete'::db_test.tb_logs_operation_t END;
  client_host := COALESCE(inet_client_addr()::text, 'local');
  INSERT INTO db_test.tb_logs(table_name, operation, db_user, description, operation_date, operation_status)
  VALUES (TG_TABLE_NAME, op, session_user || '@' || client_host,
          TG_TABLE_NAME || ' ' || affected_key, clock_timestamp(), true);
  IF TG_OP='DELETE' THEN RETURN OLD; ELSE RETURN NEW; END IF;
END $$;
ALTER FUNCTION db_test.audit_row_change() OWNER TO admin;
REVOKE ALL ON FUNCTION db_test.audit_row_change() FROM PUBLIC;

DROP TRIGGER IF EXISTS trg_audit_tb_users ON db_test.tb_users;
CREATE TRIGGER trg_audit_tb_users AFTER INSERT OR UPDATE OR DELETE ON db_test.tb_users
FOR EACH ROW EXECUTE FUNCTION db_test.audit_row_change();
DROP TRIGGER IF EXISTS trg_audit_tb_products ON db_test.tb_products;
CREATE TRIGGER trg_audit_tb_products AFTER INSERT OR UPDATE OR DELETE ON db_test.tb_products
FOR EACH ROW EXECUTE FUNCTION db_test.audit_row_change();
DROP TRIGGER IF EXISTS trg_audit_tbc_categories ON db_test.tbc_categories;
CREATE TRIGGER trg_audit_tbc_categories AFTER INSERT OR UPDATE OR DELETE ON db_test.tbc_categories
FOR EACH ROW EXECUTE FUNCTION db_test.audit_row_change();
DROP TRIGGER IF EXISTS trg_audit_tbd_products_categories ON db_test.tbd_products_categories;
CREATE TRIGGER trg_audit_tbd_products_categories AFTER INSERT OR UPDATE OR DELETE ON db_test.tbd_products_categories
FOR EACH ROW EXECUTE FUNCTION db_test.audit_row_change();
DROP TRIGGER IF EXISTS trg_audit_tbd_products_users_providers ON db_test.tbd_products_users_providers;
CREATE TRIGGER trg_audit_tbd_products_users_providers AFTER INSERT OR UPDATE OR DELETE ON db_test.tbd_products_users_providers
FOR EACH ROW EXECUTE FUNCTION db_test.audit_row_change();

-- Mantener la estructura actual de columnas y anexar nickname, rol y host.
CREATE OR REPLACE VIEW db_test.vw_trazabilidad_categorias AS
SELECT l.id, l.table_name, l.operation,
       split_part(l.db_user, '@', 1)::varchar(80) AS db_user,
       COALESCE(u.nickname, split_part(l.db_user, '@', 1)) AS nickname,
       u.rol, l.description, l.operation_date, l.operation_status,
       NULLIF(split_part(l.db_user, '@', 2), '') AS db_host
FROM db_test.tb_logs AS l
LEFT JOIN db_test.tb_users AS u ON u.nickname=split_part(l.db_user, '@', 1)
WHERE l.table_name='tbc_categories' AND l.operation_status IS TRUE;
GRANT SELECT ON db_test.vw_trazabilidad_categorias TO support;

CREATE OR REPLACE VIEW db_test.vw_trazabilidad_eventos_actor AS
SELECT l.id, l.table_name, l.operation,
       split_part(l.db_user, '@', 1) AS db_user,
       COALESCE(u.nickname, split_part(l.db_user, '@', 1)) AS nickname,
       u.rol, l.description, l.operation_date, l.operation_status,
       NULLIF(split_part(l.db_user, '@', 2), '') AS db_host
FROM db_test.tb_logs AS l
LEFT JOIN db_test.tb_users AS u ON u.nickname=split_part(l.db_user, '@', 1)
WHERE l.operation_status IS TRUE;
GRANT SELECT ON db_test.vw_trazabilidad_eventos_actor TO support;

-- Mantener los roles que interpreta la aplicacion.
UPDATE db_test.tb_users SET rol='super_admin' WHERE nickname='luis.david' AND rol<>'super_admin';
UPDATE db_test.tb_users SET rol='admin' WHERE nickname='marco.ramirez' AND rol<>'admin';
UPDATE db_test.tb_users SET rol='support' WHERE nickname='ivan.ojeda' AND rol<>'support';
UPDATE db_test.tb_users SET rol='saler' WHERE nickname='alan.cruz' AND rol<>'saler';
UPDATE db_test.tb_users SET rol='saler' WHERE nickname='jose.luis' AND rol<>'saler';
UPDATE db_test.tb_users SET rol='unregistered' WHERE nickname='ivan.macin' AND rol<>'unregistered';

-- El producto 15008 estaba sin propietario; completa los conteos acordados.
INSERT INTO db_test.tbd_products_users_providers
  (user_id, product_id, type_ownership, status, avalaible_date, creation_date, last_update)
SELECT u.id, 15008, 'Owner', true, clock_timestamp(), clock_timestamp(), clock_timestamp()
FROM db_test.tb_users u
WHERE u.nickname='jose.luis'
  AND EXISTS (SELECT 1 FROM db_test.tb_products p WHERE p.id=15008)
  AND NOT EXISTS (
    SELECT 1 FROM db_test.tbd_products_users_providers a WHERE a.product_id=15008
  );

SELECT nickname,rol FROM db_test.tb_users
WHERE nickname IN ('luis.david','marco.ramirez','ivan.ojeda',
                   'alan.cruz','jose.luis','ivan.macin')
ORDER BY nickname;
