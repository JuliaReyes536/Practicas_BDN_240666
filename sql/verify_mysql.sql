USE `db_test`;
SELECT `nickname`,`rol` FROM `tb_users`
WHERE `nickname` IN ('luis.david','marco.ramirez','ivan.ojeda',
                     'alan.cruz','jose.luis','ivan.macin')
ORDER BY `nickname`;
SELECT u.`nickname`,COUNT(*) AS `products_owned`
FROM `tbd_products_users_providers` a
JOIN `tb_users` u ON u.`ID`=a.`user_ID`
WHERE u.`nickname` IN ('alan.cruz','jose.luis','luis.david')
GROUP BY u.`nickname` ORDER BY u.`nickname`;
SELECT COUNT(*) AS `products` FROM `tb_products`;
SELECT COUNT(*) AS `categories` FROM `tbc_categories`;
SELECT COUNT(*) AS `product_category_links` FROM `tbd_products_categories`;
SELECT `db_user`,COUNT(*) AS `category_link_events`
FROM `vw_trazabilidad_eventos_actor`
WHERE `table_name`='tbd_products_categories'
  AND `operation`='Create'
GROUP BY `db_user` ORDER BY `category_link_events` DESC LIMIT 10;
SELECT `db_user`,`nickname`,`rol`,`db_host`,`operation_date`,`description`
FROM `vw_trazabilidad_categorias` ORDER BY `ID` DESC LIMIT 20;
SELECT FROM_USER,TO_USER FROM mysql.role_edges
WHERE TO_USER IN ('luis.david','marco.ramirez','ivan.ojeda',
                  'alan.cruz','jose.luis','ivan.macin')
ORDER BY TO_USER,FROM_USER;
