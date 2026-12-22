shader_type spatial;
render_mode unshaded, cull_disabled;
uniform vec3 tint : source_color;
uniform float phase;
varying vec3 local;
void vertex(){local=VERTEX;}
void fragment(){
 vec3 n=normalize(NORMAL);
 vec3 r=reflect(-VIEW,n);
 float edge=pow(1.-abs(dot(n,VIEW)),2.3);
 vec3 sun=normalize(vec3(-.52+.42*sin(phase*.95),.71,.7));
 float top=pow(max(0.,dot(r,sun)),8.);
 float bounce=pow(max(0.,dot(r,normalize(vec3(.67,-.39,.51)))),11.);
 float strip=exp(-19.*abs(r.x+.28*r.y-.37*sin(phase*1.14)));
 float vein=pow(.5+.5*cos(17.*local.y-6.*local.x+.92*phase+2.*r.y),4.);
 float frost=.06*vein+(.35+.24*r.y+.28*r.x+.1*sin(phase+local.y*4.))*UV.x;
 vec3 body=mix(tint*tint*.13,tint,clamp(frost*1.74,0.,1.));
 body+=tint*(edge*.8+strip*.51)+vec3(1.,.96,.81)*(top*.8+strip*.28+bounce*.38);
 if(UV.x>.75) body=mix(body,vec3(.99,.91,.57),.59+top*.3);
 if(UV.x<.19) body*=.47;
 ALBEDO=body;
}
