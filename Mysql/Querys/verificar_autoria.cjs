// Pruebas reales de captura de autor y rol. Todas las operaciones se revierten.
const fs=require('fs'),path=require('path'),cp=require('child_process'),assert=require('assert/strict');
const mysql='C:/Program Files/MySQL/MySQL Server 8.0/bin/mysql.exe';
function execute(user,password,sql){return cp.execFileSync(mysql,['-h','127.0.0.1','-P','40666','-u',user,'--default-character-set=utf8mb4','--batch','--raw','--skip-column-names','db_test'],{input:'SET SESSION group_concat_max_len=16777216;\n'+sql,encoding:'utf8',maxBuffer:8*1024*1024,env:{...process.env,MYSQL_PWD:password},stdio:['pipe','pipe','pipe']}).trim();}
function rows(s){return s.split(/\r?\n/).filter(Boolean).map(JSON.parse);}
const baseline=execute('root',process.env.MYSQL_PWD,"SELECT SHA2(GROUP_CONCAT(CONCAT(ID,':',db_user,':',db_role) ORDER BY ID SEPARATOR '|'),256) FROM tb_logs; SELECT COUNT(*) FROM tb_logs;");
const report=[];
for(const [user,role,password] of [['alan.cruz','saler','Cambiar_240666_alan!'],['jose.luis','saler','Cambiar_240666_ivan!'],['ivan.ojeda','support','Cambiar_240666_luis!'],['marco.ramirez','admin','Cambiar_240666_marco!'],['luis.david','super_admin','Cambiar_240666_luis!']]){
 let sql="START TRANSACTION; SELECT JSON_OBJECT('tipo','sesion','usuario',USER(),'rol_activo',CAST(CURRENT_ROLE() AS CHAR));\n";
 if(role==='saler')sql+=`INSERT INTO tb_products(SKU,name,current_price,current_stock,last_update) VALUES('VERIFY-AUTHOR-${user}','Prueba de autoria',10,1,NOW()); SET @id=LAST_INSERT_ID(); SET @table='tb_products';\n`;
 else if(role==='support')sql+="INSERT INTO tbc_categories(name,description) VALUES('VERIFY-AUTHOR-SUPPORT','Prueba de autoria'); SET @cat=LAST_INSERT_ID(); INSERT INTO tbd_products_categories(category_ID,product_ID,last_update) SELECT @cat,MIN(ID),NOW() FROM tb_products; SET @id=(SELECT MIN(ID) FROM tb_products); SET @table='tb_product_categories'; SET @create_log=(SELECT MAX(ID) FROM tb_logs WHERE table_name=@table AND table_operation='Create'); UPDATE tbd_products_categories SET status=b'0' WHERE category_ID=@cat; SELECT JSON_OBJECT('tipo','relacion','creador_log_ok',log_id=@create_log,'creador',inserted_by,'modificador',updated_by) FROM vw_product_category_trace WHERE product_id=@id AND category_id=@cat;\n";
 else sql+=`INSERT INTO tb_users(email,nick,password,rol) VALUES('verify-${user}@example.test','VERIFY-${user}',SHA2(UUID(),256),'unregistered'); SET @id=LAST_INSERT_ID(); SET @table='tb_users';\n`;
 sql+="SELECT JSON_OBJECT('tipo','evento','usuario',db_user,'cuenta',db_account,'roles',db_role,'origen',role_source,'entidad',entity_id) FROM tb_logs WHERE table_name=@table AND entity_id=@id AND table_operation='Create' ORDER BY ID DESC LIMIT 1;\n";
 // Intentar atribuir la operación a otra persona debe conservar el autor real.
 if(role==='admin'||role==='super_admin')sql+="SET @log=(SELECT MAX(ID) FROM tb_logs WHERE table_name=@table AND entity_id=@id AND table_operation='Create'); UPDATE tb_logs SET db_user='FALSO',db_role='FALSO',role_source='FALSO',db_account='FALSO' WHERE ID=@log; SELECT JSON_OBJECT('tipo','protegido','usuario',db_user,'roles',db_role) FROM tb_logs WHERE ID=@log;\n";
 sql+='ROLLBACK;';
 const out=rows(execute(user,password,sql));
 const event=out.find(r=>r.tipo==='evento');assert(event);
 assert.equal(event.usuario.split('@')[0],user);assert.equal(event.cuenta,user+'@%');
 assert.equal(event.roles,role+'@%');assert.equal(event.origen,'ASSIGNED_ROLES_AT_EVENT');
 assert(event.entidad>0);assert(out[0].rol_activo.includes(role));
 const relation=out.find(r=>r.tipo==='relacion');if(relation)assert.equal(relation.creador_log_ok,true);
 const protectedEvent=out.find(r=>r.tipo==='protegido');if(protectedEvent){assert.equal(protectedEvent.usuario.split('@')[0],user);assert.equal(protectedEvent.roles,role+'@%');}
 report.push(...out.map(r=>JSON.stringify(r)));
}
// root no tiene roles asignados; debe distinguirse de los roles del cliente vendedor.
const rootRows=rows(execute('root',process.env.MYSQL_PWD,"START TRANSACTION; INSERT INTO tbc_categories(name) VALUES('VERIFY-AUTHOR-ROOT'); SET @cat=LAST_INSERT_ID(); SELECT JSON_OBJECT('tipo','root','usuario',db_user,'cuenta',db_account,'roles',db_role) FROM tb_logs WHERE table_name='tb_categories' AND entity_id=@cat AND table_operation='Create'; ROLLBACK;"));
assert.equal(rootRows[0].roles,'SIN_ROL_ASIGNADO');assert.equal(rootRows[0].cuenta,'root@localhost');
report.push(...rootRows.map(r=>JSON.stringify(r)));
assert.equal(execute('root',process.env.MYSQL_PWD,"SELECT SHA2(GROUP_CONCAT(CONCAT(ID,':',db_user,':',db_role) ORDER BY ID SEPARATOR '|'),256) FROM tb_logs; SELECT COUNT(*) FROM tb_logs;"),baseline);
report.push('OK: identidad, cuenta, roles asignados, creador separado de modificador y proteccion de autoria. Pruebas revertidas; bitacora historica conservada.');
fs.writeFileSync(path.join(__dirname,'../evidencias/pruebas_autoria_20261007.txt'),report.join('\n')+'\n','utf8');
console.log(report.join('\n'));
