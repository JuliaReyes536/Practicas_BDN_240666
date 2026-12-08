SET NAMES utf8mb4;
USE db_test;
UPDATE tb_logs SET operation_description=REPLACE(REPLACE(REPLACE(operation_description,'Categor�a','Categoría'),'categor�a','categoría'),'Relaci�n','Relación') WHERE operation_description LIKE '%�%';
