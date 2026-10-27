SET search_path = db_test, pg_catalog;
SELECT nickname,rol FROM db_test.tb_users
WHERE nickname IN ('luis.david','marco.ramirez','ivan.ojeda',
                   'alan.cruz','jose.luis','ivan.macin')
ORDER BY nickname;
SELECT u.nickname,COUNT(*) AS products_owned
FROM db_test.tbd_products_users_providers a
JOIN db_test.tb_users u ON u.id=a.user_id
WHERE u.nickname IN ('alan.cruz','jose.luis','luis.david')
GROUP BY u.nickname ORDER BY u.nickname;
SELECT (SELECT COUNT(*) FROM db_test.tb_products) AS products,
       (SELECT COUNT(*) FROM db_test.tbc_categories) AS categories,
       (SELECT COUNT(*) FROM db_test.tbd_products_categories) AS product_category_links;
SELECT split_part(db_user,'@',1) AS actor,COUNT(*) AS category_link_events
FROM db_test.vw_trazabilidad_eventos_actor
WHERE table_name='tbd_products_categories' AND operation='Create'
GROUP BY actor ORDER BY category_link_events DESC LIMIT 10;
SELECT db_user,nickname,rol,db_host,operation_date,description
FROM db_test.vw_trazabilidad_categorias ORDER BY id DESC LIMIT 20;
SELECT r.rolname AS granted_role,m.rolname AS login_user
FROM pg_auth_members am
JOIN pg_roles r ON r.oid=am.roleid
JOIN pg_roles m ON m.oid=am.member
WHERE m.rolname IN ('luis.david','marco.ramirez','ivan.ojeda',
                    'alan.cruz','jose.luis','ivan.macin')
ORDER BY login_user,granted_role;
