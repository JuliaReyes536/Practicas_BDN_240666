const fs=require('fs'),path=require('path'),cp=require('child_process'),assert=require('assert/strict');
const mysql='C:/Program Files/MySQL/MySQL Server 8.0/bin/mysql.exe';
function query(sql,user='root',password=process.env.MYSQL_PWD){
 return cp.execFileSync(mysql,['-h','127.0.0.1','-P','40666','-u',user,'--default-character-set=utf8mb4','--batch','--raw','--skip-column-names','db_test','-e',sql],{encoding:'utf8',maxBuffer:16*1024*1024,env:{...process.env,MYSQL_PWD:password},stdio:['pipe','pipe','pipe']}).trim();
}
const expected=JSON.parse(fs.readFileSync(path.join(__dirname,'../seeds/productos_esperados.json'),'utf8')).sort((a,b)=>a[0]-b[0]);
const actual=query("SELECT JSON_ARRAY(ID,SKU,name,description,current_price,current_stock,CAST(status AS UNSIGNED),DATE_FORMAT(creation_date,'%Y-%m-%d %H:%i:%s'),DATE_FORMAT(last_update,'%Y-%m-%d %H:%i:%s')) FROM tb_products ORDER BY ID").split('\n').map(JSON.parse);
assert.deepEqual(actual,expected,'Todos los campos de cada producto deben coincidir con el CSV');
const results=['5000 productos: 45000 campos coinciden exactamente con el CSV original.'];
for(const file of ['consulta_de_verificacion.sql','probar_operaciones_rollback.sql']){
 const sql=fs.readFileSync(path.join(__dirname,file),'utf8');
 const output=cp.execFileSync(mysql,['-h','127.0.0.1','-P','40666','-u','root','--default-character-set=utf8mb4','--batch','db_test'],{input:sql,encoding:'utf8',maxBuffer:16*1024*1024,env:process.env,stdio:['pipe','pipe','pipe']});
 const lines=output.trim().split(/\r?\n/);
 for(let i=0;i<lines.length-1;i++)if(lines[i].split('\t').every(c=>c.endsWith('_ok')))assert(lines[i+1].split('\t').every(v=>v==='1'),lines[i]);
 fs.writeFileSync(path.join(__dirname,'../evidencias/'+file.replace('.sql','_20261007.txt')),output,'utf8');
 results.push(file+': ejecutado sin errores; comprobaciones *_ok = 1.');
}
for(const view of ['vw_product_insertions','vw_product_audit'])assert.equal(query(`SELECT COUNT(*) FROM ${view} WHERE inserted_by IS NULL`),'0');
for(const file of ['../Scripts/Orders_Purchases/00_precheck.sql','../Scripts/Orders_Purchases/05_verify.sql','../Scripts/Orders_Purchases/08_verify_audit_views.sql','../Scripts/Soft_Delete/05_verify.sql'])query(fs.readFileSync(path.join(__dirname,file),'utf8'));
query('START TRANSACTION; SET @p=(SELECT MIN(ID) FROM tb_products WHERE status=1); CALL sp_soft_delete_product(@p); CALL sp_restore_product(@p); ROLLBACK;');
results.push('Verificaciones modulares y procedimientos de baja/restauracion de productos: sin errores.');
function rejected(sql,code){let denied=false;try{query('START TRANSACTION; '+sql+'; ROLLBACK;');}catch(e){denied=new RegExp(code).test(e.stderr);}assert(denied,'Debe rechazar datos invalidos: '+code);}
rejected("INSERT INTO tb_product_categories(product_id,category_id) VALUES(4294967295,1)",'1452');
rejected("INSERT INTO tb_categories(code,name) SELECT code,name FROM tb_categories LIMIT 1",'1062');
rejected("INSERT INTO tb_orders(order_number,user_id,recipient_name,recipient_phone,address_line,neighborhood,city,state_region,postal_code,subtotal,total_amount) SELECT 'VERIFY-INVALID',ID,'Prueba','000','Prueba','Prueba','Prueba','Prueba','00000',20,19 FROM tb_users LIMIT 1",'3819');
results.push('Claves foraneas, unicidad y restricciones de importes: rechazan datos invalidos.');
const users=[['luis.david','super_admin','Cambiar_240666_luis!'],['marco.ramirez','admin','Cambiar_240666_marco!'],['ivan.ojeda','support','Cambiar_240666_luis!'],['alan.cruz','saler','Cambiar_240666_alan!'],['jose.luis','saler','Cambiar_240666_ivan!'],['ivan.macin','unregistered','Cambiar_240666_ivan!']];
for(const [user,role,pw] of users){
 // unregistered no tiene USAGE sobre db_test: conectar sin elegir esquema.
 let current;
 if(role==='unregistered')current=cp.execFileSync(mysql,['-h','127.0.0.1','-P','40666','-u',user,'-N','-B','-e','SELECT CURRENT_ROLE()'],{encoding:'utf8',env:{...process.env,MYSQL_PWD:pw},stdio:['pipe','pipe','pipe']}).trim();
 else current=query('SELECT CURRENT_ROLE()',user,pw);
 assert(current.includes(role));
 if(role!=='unregistered')assert.equal(query('SELECT COUNT(*) FROM tb_products',user,pw),'5000');
 if(role==='saler'){
  query("START TRANSACTION; INSERT INTO tb_products(SKU,name,current_price,current_stock,last_update) VALUES('VERIFY-ROLE','Verificacion',10,1,NOW()); ROLLBACK;",user,pw);
  let denied=false;try{query('DELETE FROM tb_users WHERE ID=-1',user,pw);}catch(e){denied=/1142/.test(e.stderr);}
  assert(denied,'Seller no debe borrar usuarios');
 }
 if(role==='support'){
  query("START TRANSACTION; UPDATE tb_products SET current_stock=current_stock+1 WHERE ID=(SELECT ID FROM (SELECT MIN(ID) AS ID FROM tb_products) p); ROLLBACK;",user,pw);
  query("START TRANSACTION; INSERT INTO tbc_categories(name,description) VALUES('VERIFY-NATIVE-PARENT','Prueba'); SET @cat=LAST_INSERT_ID(); INSERT INTO tbc_categories(name,sup_id_category) VALUES('VERIFY-NATIVE-CHILD',@cat); INSERT INTO tbd_products_categories(category_ID,product_ID,status,creation_date,last_update) SELECT @cat,MIN(ID),b'1',NOW(),NOW() FROM tb_products; UPDATE tbd_products_categories SET status=b'0' WHERE category_ID=@cat; ROLLBACK;",user,pw);
 }
 if(role!=='unregistered')for(const view of ['vw_product_category_summary','vw_product_category_trace','vw_trazabilidad_categorias','vw_orders_summary','vw_purchases_summary','vw_payments_detail'])query('SELECT COUNT(*) FROM '+view,user,pw);
 if(role==='unregistered'){
  let denied=false;try{query('SELECT COUNT(*) FROM tb_products',user,pw);}catch(e){denied=/1044|1142/.test(e.stderr);}
  assert(denied,'Unregistered no debe leer los datos');
 }
 results.push(`${user}: login, rol ${role} y permisos comprobados.`);
}
assert.equal(query("SELECT COUNT(*) FROM tb_products WHERE SKU='VERIFY-ROLE'"),'0');
assert.equal(query('SELECT COUNT(*) FROM tb_orders'),'0');
assert.equal(query('SELECT COUNT(*) FROM tb_purchases'),'0');
assert.equal(query('SELECT COUNT(*) FROM tb_payments'),'0');
cp.execFileSync(process.execPath,[path.join(__dirname,'verificar_autoria.cjs')],{encoding:'utf8',env:process.env,stdio:['pipe','pipe','pipe']});
results.push('Autoria y roles de cada cuenta, creador/modificador y proteccion de bitacora: comprobados con operaciones revertidas.');
const text=results.join('\n')+'\n';
fs.writeFileSync(path.join(__dirname,'../evidencias/datos_y_permisos_20261007.txt'),text,'utf8');
console.log(text);
