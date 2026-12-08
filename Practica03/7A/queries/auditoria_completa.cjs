const fs = require('fs');
const path = require('path');
const cp = require('child_process');
const assert = require('assert/strict');
const base = path.resolve(__dirname, '..');
const mysql = 'C:/Program Files/MySQL/MySQL Server 8.0/bin/mysql.exe';
if (!process.env.MYSQL_PWD) throw Error('Configurar MYSQL_PWD temporalmente para root');
function q(sql, user = 'root', password = process.env.MYSQL_PWD) {
  return cp.execFileSync(mysql, ['-h', '127.0.0.1', '-P', '40666', '-u', user,
    '--default-character-set=utf8mb4', '--batch', '--raw', '--skip-column-names'], {
    input: 'SET NAMES utf8mb4; USE db_test;\n' + sql, encoding: 'utf8',
    env: { ...process.env, MYSQL_PWD: password }, maxBuffer: 32e6,
    stdio: ['pipe', 'pipe', 'pipe'],
  }).trim();
}
const report = [];
const zero = (label, sql) => { assert.equal(q(sql), '0', label); report.push('OK: ' + label); };
const before = q("SELECT JSON_ARRAY(ID,table_name,table_operation,db_user,operation_description,CAST(operation_date AS CHAR)) FROM tb_logs ORDER BY ID");
zero('Sin productos, categorías ni relaciones huérfanas',
  'SELECT (SELECT COUNT(*) FROM tbd_products_categories pc LEFT JOIN tb_products p ON p.ID=pc.product_ID WHERE p.ID IS NULL)+(SELECT COUNT(*) FROM tbd_products_categories pc LEFT JOIN tbc_categories c ON c.ID=pc.category_ID WHERE c.ID IS NULL)+(SELECT COUNT(*) FROM tbc_categories c LEFT JOIN tbc_categories parent ON parent.ID=c.sup_id_category WHERE c.sup_id_category IS NOT NULL AND parent.ID IS NULL)');
zero('Importes y existencias válidos', 'SELECT COUNT(*) FROM tb_products WHERE current_price<0 OR current_stock<0');
zero('Columnas de las cinco tablas en utf8mb4', "SELECT COUNT(*) FROM information_schema.columns c JOIN information_schema.tables t USING(table_schema,table_name) WHERE c.table_schema='db_test' AND t.table_type='BASE TABLE' AND c.character_set_name IS NOT NULL AND c.character_set_name<>'utf8mb4'");
const columns = q("SELECT JSON_ARRAY(c.table_name,c.column_name) FROM information_schema.columns c JOIN information_schema.tables t USING(table_schema,table_name) WHERE c.table_schema='db_test' AND t.table_type='BASE TABLE' AND c.character_set_name IS NOT NULL").split(/\r?\n/).map(JSON.parse);
for (const [table, column] of columns) {
  const value = q('SELECT JSON_QUOTE(`' + column + '`) FROM `' + table + '` WHERE `' + column + '` IS NOT NULL');
  assert(!/[\ufffd\u00c3\u00c2]/.test(value), 'Texto dañado: ' + table + '.' + column);
}
report.push('OK: todos los textos almacenados revisados; sin caracteres de reemplazo ni mojibake');
// Cambiar nick/email no debe cambiar ni perder al autor original del usuario.
assert.equal(q("START TRANSACTION; UPDATE tb_users SET nick='AUDIT-NICK',email='audit@example.test' WHERE ID=1; SELECT COUNT(*) FROM vw_trazabilidad_usuarios WHERE nick='AUDIT-NICK' AND email='audit@example.test' AND inserted_by='luis.david'; ROLLBACK;"), '1');
report.push('OK: trazabilidad por ID conserva el autor tras cambiar correo y apodo');
const clients = [
  ['alan.cruz', 'Cambiar_240666_alan!'], ['jose.luis', 'Cambiar_240666_ivan!'],
];
for (const [user, password] of clients) {
  const result = q("START TRANSACTION; INSERT INTO tb_products(SKU,name,last_update) VALUES('AUDIT-ROLE','Auditoría áéíóú 😀',NOW()); SET @p=LAST_INSERT_ID(); UPDATE tb_products SET name='Auditoría actualizada' WHERE ID=@p; SELECT COUNT(*) FROM vw_trazabilidad_productos WHERE id=@p AND inserted_by='" + user + "' AND roles='saler'; ROLLBACK;", user, password);
  assert.equal(result, '1');
  for (const operation of ['UPDATE tb_logs SET db_user=\'FALSO\' WHERE ID=(SELECT n FROM (SELECT MIN(ID) n FROM tb_logs) x)', 'DELETE FROM tb_products WHERE ID=8']) {
    assert.throws(() => q('START TRANSACTION; ' + operation + '; ROLLBACK;', user, password), error => /1142|1143/.test(error.stderr || ''));
  }
  report.push('OK: ' + user + ' inserta/actualiza productos con autor correcto y no altera bitácora ni elimina productos');
}
assert.equal(q("START TRANSACTION; INSERT INTO tbc_categories(name,last_update) VALUES('AUDIT-CATEGORÍA-😀',NOW()); SET @c=LAST_INSERT_ID(); UPDATE tbc_categories SET description='Descripción válida' WHERE ID=@c; INSERT INTO tbd_products_categories(category_ID,product_ID,last_update) VALUES(@c,8,NOW()); SELECT COUNT(*) FROM tb_logs WHERE table_name='tbd_products_categories' AND table_operation='Create' AND db_user='ivan.ojeda' AND operation_description LIKE CONCAT('%category_ID=',@c,', product_ID=8,%'); ROLLBACK;", 'ivan.ojeda', 'Cambiar_240666_luis!'), '1');
report.push('OK: soporte crea categorías con emoji y relaciones; autor y UTF-8 correctos');
for (const sql of [
  "INSERT INTO tb_products(SKU,name,last_update) SELECT SKU,'duplicado',NOW() FROM tb_products LIMIT 1",
  "INSERT INTO tb_users(email,nick,password) SELECT email,'audit-duplicate','test' FROM tb_users LIMIT 1",
  'INSERT INTO tbd_products_categories(category_ID,product_ID,last_update) VALUES(4294967295,8,NOW())',
  'INSERT INTO tbd_products_categories(category_ID,product_ID,last_update) VALUES(1,4294967295,NOW())',
  'UPDATE tbc_categories SET sup_id_category=4294967295 WHERE ID=1',
]) assert.throws(() => q('START TRANSACTION; ' + sql + '; ROLLBACK;'), error => /1062|1452/.test(error.stderr || ''));
report.push('OK: unicidad y las tres claves foráneas rechazan duplicados y referencias inexistentes');
assert.equal(q("SELECT JSON_ARRAY(ID,table_name,table_operation,db_user,operation_description,CAST(operation_date AS CHAR)) FROM tb_logs ORDER BY ID"), before);
report.push('OK: todas las operaciones de prueba revertidas; bitácora persistente intacta');
cp.execFileSync(process.execPath, [path.join(base, 'queries/verificar_7A.cjs')], { env: process.env, stdio: 'inherit' });
fs.writeFileSync(path.join(base, 'evidencias/auditoria_completa.txt'), report.join('\n') + '\n', 'utf8');
console.log(report.join('\n'));
