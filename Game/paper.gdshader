shader_type spatial;
varying vec3 local;
void vertex(){local=VERTEX;}
void fragment(){
 vec2 uv=vec2(local.x+.21*local.z,local.y);
 float thickness=max(.00001,fwidth(uv.y));
 float lines=sin(uv.y*2017.+.7*sin(uv.x*13.)+.37*sin(uv.y*517.));
 float foxing=.06*sin(uv.y*528.+sin(uv.x*26.)*.47)+.046*sin(uv.x*59.);
 ALBEDO=vec3(.59,.397,.206)*(.92+foxing+.115*lines*(1.-smoothstep(.0008,.0032,thickness)));
 ROUGHNESS=.816;
}
