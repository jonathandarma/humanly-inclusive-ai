import { createServer } from 'node:http';
import { readFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';
import { resolve, sep } from 'node:path';

const root=resolve(fileURLToPath(new URL('../',import.meta.url)));
const port=Number(process.env.PORT||4173);
createServer(async(req,res)=>{
 try{
  const pathname=decodeURIComponent(new URL(req.url||'/',`http://${req.headers.host||'localhost'}`).pathname);
  const target=resolve(root,`.${pathname==='/'?'/index.html':pathname}`);
  if(target!==root&&!target.startsWith(root+sep)){res.writeHead(403);res.end('Forbidden');return}
  const body=await readFile(target);res.writeHead(200,{'content-type':target.endsWith('.html')?'text/html; charset=utf-8':'application/octet-stream','cache-control':'no-store','x-content-type-options':'nosniff'});res.end(body);
 }catch{res.writeHead(404,{'content-type':'text/plain; charset=utf-8'});res.end('Not found')}
}).listen(port,'127.0.0.1',()=>console.log(`HUMANLY preview at http://127.0.0.1:${port}`));
