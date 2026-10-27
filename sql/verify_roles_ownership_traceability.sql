-- Read-only evidence queries for Julia Reyes 240666.
-- MySQL example: run after USE db_test.
SELECT nickname, rol FROM tb_users
WHERE nickname IN ('luis.david','marco.ramirez','ivan.ojeda','alan.cruz','jose.luis','ivan.macin')
ORDER BY nickname;
SELECT nickname, COUNT(p.product_ID) AS products
FROM tb_users u LEFT JOIN tbd_products_users_providers p ON p.user_ID=u.ID
WHERE nickname IN ('alan.cruz','jose.luis','luis.david')
GROUP BY u.ID,u.nickname ORDER BY nickname;
SELECT db_user, db_host, nickname, rol, COUNT(*) AS category_events
FROM vw_trazabilidad_categorias GROUP BY db_user,db_host,nickname,rol ORDER BY category_events DESC;
