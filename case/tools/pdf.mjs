import fs from 'fs';
import * as C from '@napi-rs/canvas';
Object.assign(globalThis,{Path2D:C.Path2D,DOMMatrix:C.DOMMatrix,ImageData:C.ImageData});
const {getDocument}=await import('pdfjs-dist/legacy/build/pdf.mjs');
import {createCanvas} from '@napi-rs/canvas';
const [,,src,out,...pages]=process.argv;
const d=await getDocument({data:new Uint8Array(fs.readFileSync(src)),isEvalSupported:false}).promise;
for(let i=1;i<=d.numPages;i++){
  const p=await d.getPage(i);
  const t=(await p.getTextContent()).items.map(x=>x.str).join(' ');
  if(!pages.length){ if(/mechanical|M3|optical|scan plane|XH2/i.test(t)) console.log(i,t.slice(0,900)); continue; }
  if(!pages.includes(String(i)))continue;
  const v=p.getViewport({scale:2}); const c=createCanvas(v.width,v.height);
  await p.render({canvasContext:c.getContext('2d'),viewport:v}).promise;
  fs.writeFileSync(`${out}/p${i}.png`,c.toBuffer('image/png'));
}
