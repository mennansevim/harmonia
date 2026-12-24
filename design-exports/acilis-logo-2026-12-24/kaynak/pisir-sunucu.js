// Pişen dokuları alır: node pisir-sunucu.js <klasör>. Yalnız bu bilgisayarı dinler.
const http=require('http'),fs=require('fs'),K=process.argv[2],AD=new Set(['surface','normals','material','glyphs']);let n=0;
http.createServer((q,r)=>{r.setHeader('Access-Control-Allow-Origin','http://localhost:8766');const a=q.url.slice(1);if(q.method!=='POST'||!AD.has(a)){r.end();return}const b=[];q.on('data',d=>b.push(d)).on('end',()=>{fs.writeFileSync(`${K}/${a}.png`,Buffer.concat(b));r.end('ok');if(++n===4)setTimeout(()=>process.exit(),200)})}).listen(8799,'127.0.0.1');
