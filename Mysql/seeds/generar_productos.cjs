// Convierte el CSV original en SQL portable: no requiere LOCAL INFILE.
const fs=require('fs'),path=require('path');
const source=fs.readFileSync(path.join(__dirname,'5000_productos.csv'),'utf8').replace(/^\uFEFF/,'');
const rows=[];let row=[],field='',quoted=false;
for(let i=0;i<source.length;i++){
 const c=source[i];
 if(c==='"'){if(quoted&&source[i+1]==='"'){field+='"';i++;}else quoted=!quoted;}
 else if(c===','&&!quoted){row.push(field);field='';}
 else if((c==='\r'||c==='\n')&&!quoted){if(c==='\r'&&source[i+1]==='\n')i++;row.push(field);if(row.some(Boolean))rows.push(row);row=[];field='';}
 else field+=c;
}
if(field||row.length){row.push(field);rows.push(row);}
const header=rows.shift();
if(header.join(',')!=='id,sku,name,description,current_price,current_stock,status,creation_date,last_update')throw Error('Columnas inesperadas');
if(rows.length!==5000)throw Error('Se esperaban 5000 productos');
const ids=new Set(),skus=new Set();
function sql(s){return "'"+s.replace(/\\/g,'\\\\').replace(/'/g,"''")+"'";}
function date(s){const m=/^(\d{2})\/(\d{2})\/(\d{4}) (\d{2}):(\d{2})$/.exec(s);if(!m)throw Error('Fecha no valida');return `${m[3]}-${m[2]}-${m[1]} ${m[4]}:${m[5]}:00`;}
const values=rows.map(r=>{
 if(r.length!==9||ids.has(r[0])||skus.has(r[1]))throw Error('Fila duplicada o incompleta');
 ids.add(r[0]);skus.add(r[1]);
 for(const i of [0,4,5,6])if(!/^\d+(\.\d+)?$/.test(r[i]))throw Error('Numero no valido');
 if(r[1].length>50||r[2].length>250||!['0','1'].includes(r[6]))throw Error('Limite excedido');
 return `(${r[0]},${sql(r[1])},${sql(r[2])},${sql(r[3])},${r[4]},${r[5]},b'${r[6]}',${sql(date(r[7]))},${sql(date(r[8]))})`;
});
let text='-- 5000 productos del CSV 240666, fechas DD/MM/YYYY. Ejecutar una vez.\nUSE db_test;\nSET NAMES utf8mb4;\nSTART TRANSACTION;\n';
for(let i=0;i<values.length;i+=100)text+='INSERT INTO tb_products(ID,SKU,name,description,current_price,current_stock,status,creation_date,last_update) VALUES\n'+values.slice(i,i+100).join(',\n')+';\n';
text+='COMMIT;\nSELECT COUNT(*) AS productos FROM tb_products;\n';
fs.writeFileSync(path.join(__dirname,'02_productos_portable.sql'),text,'utf8');
fs.writeFileSync(path.join(__dirname,'productos_esperados.json'),JSON.stringify(rows.map(r=>[Number(r[0]),r[1],r[2],r[3],Number(r[4]),Number(r[5]),Number(r[6]),date(r[7]),date(r[8])])),'utf8');
console.log('5000 filas verificadas y SQL generado.');
