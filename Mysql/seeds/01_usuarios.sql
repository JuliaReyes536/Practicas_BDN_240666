USE db_test;
START TRANSACTION;
INSERT INTO tb_users(email,nick,password,rol) SELECT 'luis.david@example.test','luis.david',SHA2(UUID(),256),'super_admin' WHERE NOT EXISTS(SELECT 1 FROM tb_users WHERE nick='luis.david');
INSERT INTO tb_users(email,nick,password,rol) SELECT 'marco.ramirez@example.test','marco.ramirez',SHA2(UUID(),256),'admin' WHERE NOT EXISTS(SELECT 1 FROM tb_users WHERE nick='marco.ramirez');
INSERT INTO tb_users(email,nick,password,rol) SELECT 'ivan.ojeda@example.test','ivan.ojeda',SHA2(UUID(),256),'support' WHERE NOT EXISTS(SELECT 1 FROM tb_users WHERE nick='ivan.ojeda');
INSERT INTO tb_users(email,nick,password,rol) SELECT 'alan.cruz@example.test','alan.cruz',SHA2(UUID(),256),'saler' WHERE NOT EXISTS(SELECT 1 FROM tb_users WHERE nick='alan.cruz');
INSERT INTO tb_users(email,nick,password,rol) SELECT 'jose.luis@example.test','jose.luis',SHA2(UUID(),256),'saler' WHERE NOT EXISTS(SELECT 1 FROM tb_users WHERE nick='jose.luis');
INSERT INTO tb_users(email,nick,password,rol) SELECT 'ivan.macin@example.test','ivan.macin',SHA2(UUID(),256),'unregistered' WHERE NOT EXISTS(SELECT 1 FROM tb_users WHERE nick='ivan.macin');
COMMIT;
