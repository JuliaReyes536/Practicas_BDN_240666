SET NAMES utf8mb4;
/* Normalizar la presentacion del autor, conservando su nombre y operacion.
   El respaldo antes_quitar_host.sql conserva los valores anteriores. */
USE db_test;
UPDATE tb_logs SET db_user=SUBSTRING_INDEX(db_user,'@',1) WHERE db_user LIKE '%@%';
