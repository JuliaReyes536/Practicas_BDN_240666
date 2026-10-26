// Instalacion y verificaciones sobre db_test; conserva cuentas, contrasenas y datos.
// Los dumps son respaldos de restauracion y las semillas cargadas no se repiten.
const fs=require('fs'),path=require('path'),cp=require('child_process'),assert=require('assert/strict');
const root=path.resolve(__dirname,'..');
const mysql='C:/Program Files/MySQL/MySQL Server 8.0/bin/mysql.exe';
if(!process.env.MYSQL_PWD)throw Error('Configurar MYSQL_PWD temporalmente para root');
function sql(input){return cp.execFileSync(mysql,['-h','127.0.0.1','-P','40666','-u','root','--default-character-set=utf8mb4','--batch','db_test'],{input,encoding:'utf8',env:process.env,maxBuffer:32*1024*1024,stdio:['pipe','pipe','pipe']});}
const snapshot="SELECT User,Host,SHA2(authentication_string,256) AS huella FROM mysql.user WHERE User NOT IN ('buyer','common') ORDER BY User,Host; SELECT 'products',COUNT(*) FROM tb_products UNION ALL SELECT 'users',COUNT(*) FROM tb_users UNION ALL SELECT 'categories',COUNT(*) FROM tb_categories UNION ALL SELECT 'links',COUNT(*) FROM tb_product_categories UNION ALL SELECT 'logs',COUNT(*) FROM tb_logs;";
const before=sql(snapshot);
const files=['Scripts/00_base.sql','Scripts/01_migracion.sql','Scripts/02_categorias.sql','Scripts/03_auditoria.sql','Scripts/04_autoria_bitacora.sql','Scripts/Orders_Purchases/00_precheck.sql','Scripts/Orders_Purchases/01_create_orders.sql','Scripts/Orders_Purchases/02_create_order_details.sql','Scripts/Orders_Purchases/03_create_purchases.sql','Scripts/Orders_Purchases/04_create_payments.sql','Scripts/Orders_Purchases/06_create_audit_triggers.sql','Scripts/Orders_Purchases/07_create_views.sql','Scripts/Soft_Delete/01_add_deleted_at.sql','Scripts/Soft_Delete/03_create_soft_delete_procedure.sql','Scripts/Soft_Delete/04_create_active_users_view.sql',...fs.readdirSync(path.join(root,'Scripts/Views')).filter(n=>n.endsWith('.sql')).map(n=>'Scripts/Views/'+n),'Scripts/remote_users_privileges_creation.sql','Scripts/Soft_Delete/06_productos.sql','Scripts/Orders_Purchases/05_verify.sql','Scripts/Orders_Purchases/08_verify_audit_views.sql','Scripts/Soft_Delete/05_verify.sql','Querys/consulta_de_verificacion.sql','Querys/probar_operaciones_rollback.sql'];
const report=[];
files.push('../Practica02/scripts/remote_users_privileges_creation_7A.sql','../Practica02/scripts/remote_users_privileges_creation_7B.sql','../Practica03/scripts/remote_users_privileges_creation_7A.sql','../Practica03/scripts/remote_users_privileges_creation_7B.sql','../Practica02/queries/consultas_verificacion.sql','../Practica03/queries/consultas_verificacion.sql');
for(const file of files){
 const input=fs.readFileSync(path.join(root,file),'utf8').replace(/^\uFEFF/,'');
 const output=sql('USE db_test;\n'+input);
 fs.writeFileSync(path.join(root,'evidencias',file.replace(/[/\\]/g,'__').replace('.sql','_ejecucion.txt')),output,'utf8');
 report.push('OK '+file);console.log(report.at(-1));
}
assert.equal(sql(snapshot),before,'Conservar cuentas, contrasenas y cantidades de datos');
const test=cp.execFileSync(process.execPath,[path.join(__dirname,'verificar_datos.cjs')],{encoding:'utf8',env:process.env,stdio:['pipe','pipe','pipe']});
report.push(test.trim(),'Cuentas, contrasenas y contadores persistentes conservados.');
fs.writeFileSync(path.join(root,'evidencias/ejecucion_completa_20261007.txt'),report.join('\n')+'\n','utf8');
console.log(test);
