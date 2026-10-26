USE db_test;
START TRANSACTION;
INSERT INTO tb_categories(code,name,description) SELECT 'ELE','Electrónica','Productos electrónicos' WHERE NOT EXISTS(SELECT 1 FROM tb_categories WHERE code='ELE');
INSERT INTO tb_categories(code,name,description) SELECT 'HOM','Hogar','Productos para el hogar' WHERE NOT EXISTS(SELECT 1 FROM tb_categories WHERE code='HOM');
INSERT INTO tb_categories(code,name,description) SELECT 'OFF','Oficina','Productos para oficina' WHERE NOT EXISTS(SELECT 1 FROM tb_categories WHERE code='OFF');
INSERT INTO tb_categories(code,name,description) SELECT 'PER','Cuidado personal','Productos de cuidado personal' WHERE NOT EXISTS(SELECT 1 FROM tb_categories WHERE code='PER');
-- Asignacion de demostracion reproducible; no representa clasificacion manual.
INSERT INTO tb_product_categories(product_id,category_id)
SELECT p.ID,c.ID FROM tb_products p JOIN tb_categories c ON c.code=ELT(1+MOD(p.ID,4),'ELE','HOM','OFF','PER')
WHERE NOT EXISTS(SELECT 1 FROM tb_product_categories pc WHERE pc.product_id=p.ID);
COMMIT;
