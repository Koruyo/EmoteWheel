// Bake the three material ramps into the catalog. Keep the drawn portraits intact.
// Run from the repository root with Node.js and ImageMagick 7.
import {execFileSync} from "node:child_process"
import {readFileSync,writeFileSync} from "node:fs"
import assert from "node:assert/strict"

const pixels = file => execFileSync("magick",[file,"-depth","8","BGRA:-"],{maxBuffer:5*1024*1024})
const ramps = pixels("tools/materials.png")
const base = pixels("Media/Emotes.png")
const speaker = pixels("Media/Speaker.png")
const faces = new Set([1,3,6,7,13,14,26,27,28,29,30,31,32,33,34,41,42,46,47,52,58,59,60,61,64,65,66,73,75,76,77,78,79,80,81,82,83,85,86,88,89,90,91,93,94,95,97,98,99,100,101,102,103,104,105,106,107,108,109,110,111,114,116,118,123,125,127,129,130,132,139,140,144,173,174,175,186,187,188,190,195,199,200,207,209,210,211,212,216,217,219])
const clamp = v=>Math.max(0,Math.min(255,Math.round(v)))
function emboss(src,dst,w,slot,theme){
    const origin=4*((slot%16)*64+Math.floor(slot/16)*64*w)
    const offset=(x,y)=>origin+4*(x+y*w)
    const height=(x,y)=>{
        if(x<0||x>=64||y<0||y>=64)return 0
        const i=offset(x,y)
        return src[i+3]/255*(72+.12*src[i]+.37*src[i+1]+.23*src[i+2])
    }
    for(let y=0;y<64;y++)for(let x=0;x<64;x++){
        const i=offset(x,y),alpha=src[i+3]
        if(!alpha)continue
        const b=src[i],g=src[i+1],r=src[i+2]
        const luma=.17*b+.5*g+.33*r
        // Bevel lit from the upper left, with a bright reflection across the top.
        const slope=height(x+1,y+1)-height(x-1,y-1)
        const light=38*(1-y/32)+32*Math.exp(-(((y+.26*x-23)/5)**2))
        const v=clamp(16+.68*luma+light+Math.min(100,Math.max(-94,slope*.85)))
        const ramp=4*(theme*256+v)
        for(let c=0;c<3;c++)dst[i+c]=clamp(ramps[ramp+c]*.91+src[i+c]*.09)
        dst[i+3]=alpha
    }
}
for(const [theme,file] of ["Onyxia/Emotes","Gold","Original/Emotes"].entries()){
    const path="Media/"+file+".tga"
    const atlas=readFileSync(path)
    assert.equal(atlas.length,18+1024*1024*4)
    assert.equal(atlas[17],0x28)
    for(let id=0;id<227;id++)if(!faces.has(id))emboss(base,atlas.subarray(18),1024,id,theme)
    writeFileSync(path,atlas)
    if(theme===0){
        const badge=Buffer.alloc(18+64*64*4)
        atlas.copy(badge,0,0,18)
        badge.writeUInt16LE(64,12)
        badge.writeUInt16LE(64,14)
        emboss(speaker,badge.subarray(18),64,0,theme)
        writeFileSync("Media/Onyxia/Speaker.tga",badge)
    }
}
execFileSync("magick",["montage","Media/Onyxia/Emotes.tga","Media/Gold.tga","Media/Original/Emotes.tga",
    "-tile","1x3","-crop","1024x128+0+0","-geometry","848x106+0+5","-background","#120d1b","IconPreview.png"])
