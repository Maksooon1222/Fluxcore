shader_type spatial;
render_mode cull_disabled;
uniform vec3 green : source_color=vec3(.21,.45,.22);
uniform float seed=0.;
float h(vec2 p){
 vec3 a=fract(vec3(p.xyx)*vec3(.107,.103,.097)); a+=dot(a,a.yzx+32.78);return fract((a.x+a.y)*a.z);
}
float speckle(vec2 p) {
 vec2 cell=floor(p),f=fract(p); f=f*f*(3.-2.*f);
 return mix(mix(h(cell),h(cell+vec2(1.,0.)),f.x),mix(h(cell+vec2(0.,1.)),h(cell+1.),f.x),f.y);
}
void fragment(){
 vec2 uv=UV;
 float x=abs(uv.x*2.-1.);
 float y=uv.y;
 float swirls=speckle(uv*vec2(5.,8.)+seed);
 float chlorophyll=.65*swirls+.35*speckle(uv*18.+seed);
 float mottled=smoothstep(.57,.84,chlorophyll);
 float main_vein=1.-smoothstep(.006,.026+fwidth(x),x);
 float ridges=(y-x*(.074+.15*y)-.052*x*x)*7.;
 float branch=abs(fract(ridges+.5)-.5);
 float side=(1.-smoothstep(.007,.036+fwidth(ridges)*.47,branch))*(1.-x)*.52;
 float vein=min(1.,main_vein*.73+side)*(1.-y*.65);
 vec3 leaf=mix(green*vec3(.68,.77,.56),green*vec3(1.7,1.52,1.19),chlorophyll);
 leaf=mix(leaf,vec3(.23,.31,.069),mottled*.56);
 leaf=mix(leaf,vec3(.43,.58,.21),vein*.57);
 float rim=smoothstep(.87,1.,x);
 ALBEDO=leaf*(.84+.16*rim);
 ROUGHNESS=.39+.18*chlorophyll-.13*vein;
 SPECULAR=.34;
 BACKLIGHT=leaf*1.22;
 EMISSION=leaf*.076;
}
