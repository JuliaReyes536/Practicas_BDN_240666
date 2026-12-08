USE db_test_7b;
-- Ejecutar con LOCAL INFILE habilitado en cliente y servidor.
LOAD DATA LOCAL INFILE 'C:/Users/luisd/Desktop/Practicas_BDN_240666/Mysql/seeds/5000_productos.csv'
INTO TABLE tb_products CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\r\n' IGNORE 1 LINES
(ID,SKU,name,description,current_price,current_stock,@status,@creation,@last)
SET status=IF(@status='1',b'1',b'0'),creation_date=STR_TO_DATE(@creation,'%d/%m/%Y %H:%i'),last_update=STR_TO_DATE(@last,'%d/%m/%Y %H:%i');
SHOW WARNINGS;
