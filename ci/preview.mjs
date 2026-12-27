// Package full, unmodified Godot frames as animated PNGs. No interpolation.
import fs from "node:fs";
import zlib from "node:zlib";
process.chdir(process.env.PROOF);
function word(value) {
  const result=Buffer.alloc(4);
  result.writeUInt32BE(value);
  return result;
}
function chunk(type,data) {
  const block=Buffer.concat([Buffer.from(type),data]);
  return Buffer.concat([word(data.length),block,word(zlib.crc32(block))]);
}
for (const tag of ["jack","dodge","pursuit"]) {
  const names=fs.readdirSync(".").filter(f=>f.startsWith(tag+"-") && f.endsWith(".png")).sort();
  if (!names.length) continue;
  let seq=0;
  const output=[];
  const speed=tag==="dodge"?85:50;
  for (let i=0;i<names.length;i++){
    const src=fs.readFileSync(names[i]);
    if(!i) output.push(src.subarray(0,8));
    let at=8;
    while(at<src.length) {
      const count=src.readUInt32BE(at);
      const type=src.toString("ascii",at+4,at+8);
      const bytes=src.subarray(at+8,at+8+count);
      if(type==="IHDR") {
        if(!i) output.push(chunk(type,bytes),chunk("acTL",Buffer.concat([word(names.length),word(0)])));
        const ctl=Buffer.alloc(26);
        ctl.writeUInt32BE(seq++,0);
        bytes.copy(ctl,4,0,8);
        ctl.writeUInt16BE(i===names.length-1?440:speed,20);
        ctl.writeUInt16BE(1000,22);
        output.push(chunk("fcTL",ctl));
      }
      if(type==="IDAT") output.push(i?chunk("fdAT",Buffer.concat([word(seq++),bytes])):chunk(type,bytes));
      at+=count+12;
    }
  }
  output.push(chunk("IEND",Buffer.alloc(0)));
  fs.writeFileSync(tag+".png",Buffer.concat(output));
  console.log("V2_CLIP",tag,names.length);
  for(const name of names) fs.unlinkSync(name);
}
