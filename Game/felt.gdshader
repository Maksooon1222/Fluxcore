shader_type spatial;
varying vec2 p;
void vertex(){p=VERTEX.xz;}
float h(vec2 v){vec3 a=fract(v.xyx*.1031);a+=dot(a,a.yzx+33.3);return fract((a.x+a.y)*a.z);}
void fragment(){
 vec2 mm=p*1000.;
 vec2 f=max(fwidth(mm),vec2(.01));
 float weave=(h(floor(mm*.52))-.5)*(1.-smoothstep(1.5,4.,f.y));
 vec2 arc=abs(fract(mm/100.+.5)-.5)*100./f;
 float grid=1.-smoothstep(.0,.92,min(arc.x,arc.y));
 float fade=1.-smoothstep(3.,10.,max(f.x,f.y));
 float grain=sin(9.*p.x+sin(28.*p.y))*.017+weave*.13;
 ALBEDO=mix(vec3(.009,.032,.029)*(1.+grain),vec3(.11,.205,.157),grid*.17*fade);
 ROUGHNESS=.72+weave*.18;
 SPECULAR=.31;
}
