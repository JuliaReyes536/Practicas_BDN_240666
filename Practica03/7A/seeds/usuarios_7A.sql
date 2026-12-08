SET NAMES utf8mb4;
/* Super administrador: mismos seis usuarios de aplicacion. */
USE db_test;
INSERT INTO tb_users(ID,email,nick,password,creation_date,last_update,last_login) VALUES
(1,'luis.david@example.test','luis.david','346fbb4c8d7c98ff20343ccf53e03cdc670f0b9eab30578de522065edc094e9f','2026-10-07 14:34:38','2026-10-07 14:34:38',NULL),
(2,'marco.ramirez@example.test','marco.ramirez','684ec93796688665d8733b3b333351253149d507bc047f99cea41d6cc5d24818','2026-10-07 14:34:38','2026-10-07 14:34:38',NULL),
(3,'ivan.ojeda@example.test','ivan.ojeda','6f6d364ed23e9a715327ae31962d95fd4bbd5f9ea7c2b1c2cae76745a66750cc','2026-10-07 14:34:38','2026-10-07 14:34:38',NULL),
(4,'alan.cruz@example.test','alan.cruz','4a26df03ee1573243bf7ee4088a49c66c37cd1217e4ba897b3149dd8bc4b2002','2026-10-07 14:34:38','2026-10-07 14:34:38',NULL),
(5,'jose.luis@example.test','jose.luis','1f13f86260ae4667a23fcaa94acfa2535a290ce91f369636c3f7502aed6cce8e','2026-10-07 14:34:38','2026-10-07 14:34:38',NULL),
(6,'ivan.macin@example.test','ivan.macin','c4e1079afe122c030882674dd5958b9e5382011de722dfc125ed535131afa365','2026-10-07 14:34:38','2026-10-07 14:34:38',NULL);
