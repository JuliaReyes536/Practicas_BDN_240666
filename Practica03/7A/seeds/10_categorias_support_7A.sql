SET NAMES utf8mb4;
/* SOPORTE: ivan.ojeda. Primeras diez categorías de db_test, no de db_test_7b. */
USE db_test;
START TRANSACTION;
INSERT INTO tbc_categories VALUES
(1,'Electrónicos','Cualquier aparato que requiera de electricidad para su correcto funcionamiento',NULL,_binary '','2026-09-30 18:18:23','2026-09-30 18:18:23'),
(2,'Hombre','Ropa para hombre.',1,_binary '','2026-10-01 14:18:10','2026-10-01 14:18:10'),
(3,'Mujer','Ropa para mujer.',1,_binary '','2026-10-01 14:18:10','2026-10-01 14:18:10'),
(4,'Unisex','Ropa y prendas sin distinción de género.',1,_binary '','2026-10-01 14:18:10','2026-10-01 14:18:10'),
(5,'Caballero','Prendas de línea formal y casual para caballero.',2,_binary '','2026-10-01 14:18:10','2026-10-01 14:18:10'),
(6,'Juvenil Hombre','Moda juvenil para hombre.',2,_binary '','2026-10-01 14:18:10','2026-10-01 14:18:10'),
(7,'Dama','Prendas de línea formal y casual para dama.',3,_binary '','2026-10-01 14:18:10','2026-10-01 14:18:10'),
(8,'Juvenil Mujer','Moda juvenil para mujer.',3,_binary '','2026-10-01 14:18:10','2026-10-01 14:18:10'),
(9,'Bebés','Ropa para bebés.',4,_binary '','2026-10-01 14:18:10','2026-10-01 14:18:10'),
(10,'Niños','Ropa para niños.',4,_binary '','2026-10-01 14:18:10','2026-10-01 14:18:10');
COMMIT;
