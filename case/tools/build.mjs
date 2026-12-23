import fs from 'fs';
import {createOpenSCAD} from 'openscad-wasm-prebuilt';
const src=fs.readFileSync(new URL('../case.scad',import.meta.url),'utf8');
fs.mkdirSync(new URL('../out',import.meta.url),{recursive:true});
for(const part of process.argv.slice(2)){
  const log=[];
  const s=(await createOpenSCAD({print:t=>log.push(t),printErr:t=>log.push(t)})).getInstance();
  s.FS.writeFile('/c.scad',src);
  let code; try{code=s.callMain(['/c.scad','--backend=manifold','-D',`part="${part}"`,'--export-format','asciistl','-o','/o.stl']);}catch(e){code=e}
  let stl=null; try{stl=s.FS.readFile('/o.stl')}catch{}
  if(stl) fs.writeFileSync(new URL(`../out/${part}.stl`,import.meta.url),stl);
  console.log(part,'exit',code,stl?stl.length+' bytes':'no output');
  console.log(log.filter(l=>/WARN|ERROR|empty|Volumes|Simple|Status/i.test(l)).join('\n'));
}
