shader_type spatial;
uniform vec3 pigment : source_color;
uniform float metal=0.56;
uniform float finish=0.35;
varying vec3 local;
varying vec3 wall;
float hash(vec2 p) {
 vec3 q=fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
 q+=dot(q,q.yzx+33.33);
 return fract((q.x+q.y)*q.z);
}
float noise(vec2 p){
 vec2 i=floor(p),f=fract(p);
 f=f*f*(3.-2.*f);
 return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),mix(hash(i+vec2(0.,1.)),hash(i+1.),f.x),f.y);
}
void vertex(){
 local=VERTEX;
 wall=NORMAL;
}
void fragment(){
 vec2 uv=vec2(local.x+.73*local.z,local.y+.53*local.z-.05*local.x);
 float oil=noise(uv*30.)*.45+noise(uv*68.)*.27+noise(uv*120.)*.28;
 float footprint=max(length(dFdx(uv)),length(dFdy(uv)));
 float brush=mix(noise(uv*vec2(65.,840.)),.5,smoothstep(.35,1.3,840.*footprint));
 float flecks=mix(noise(uv*387.),.5,smoothstep(.4,1.2,387.*footprint));
 oil=mix(oil,.5,smoothstep(.004,.012,footprint));
 float polish=noise(uv*vec2(16.,32.));
 float patina=smoothstep(.57,.86,oil);
 float wear=smoothstep(.64,.83,1.-max(max(abs(wall.x),abs(wall.z)),abs(wall.y))+.6*flecks);
 float fine=smoothstep(.82,.98,brush)*.48;
 ALBEDO=mix(pigment*(.72+.40*oil+.14*brush+.12*flecks+.16*polish),vec3(.25,.135,.066),wear*.47+fine*.22)*(1.-.4*patina);
 ROUGHNESS=clamp(finish+.105*(flecks-.5)+.15*patina+.06*(brush-.5)-.11*wear+.09*(polish-.55),.17,.72);
 METALLIC=metal*(1.-.32*patina);
 SPECULAR=.49;
 CLEARCOAT=.14;
 CLEARCOAT_ROUGHNESS=.39;
 NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*mat3(MODEL_MATRIX)*vec3((flecks-.5)*.04,(brush-.5)*.056,(oil-.5)*.04));
}
