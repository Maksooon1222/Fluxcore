shader_type spatial;
render_mode unshaded;
varying vec3 point;
void vertex(){point=VERTEX;}
void fragment(){
 float d=length(point.xz)/.218;
 float rings=.038*cos(d*125.)*(1.-smoothstep(.007,.03,fwidth(d)));
 ALBEDO=mix(vec3(5.8,2.4,.74),vec3(1.54,.48,.11),smoothstep(.31,1.,d))*(1.+rings);
}
