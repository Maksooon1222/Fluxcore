shader_type spatial;
render_mode unshaded, cull_back, fog_disabled;
uniform sampler2D image : source_color, filter_linear, repeat_disable;
// Physical displays move through several octaves of minification. Integrate the footprint in UV space.
void fragment() {
 vec2 x=dFdx(UV)*.32;
 vec2 y=dFdy(UV)*.32;
 vec3 c=texture(image,UV).rgb;
 float level=smoothstep(1.7,3.8,length(x)*3.125*float(textureSize(image,0).x));
 if (level>.001) {
  vec3 taps=texture(image,UV-x).rgb+texture(image,UV+x).rgb+
       texture(image,UV-y).rgb+texture(image,UV+y).rgb+
       texture(image,UV-x-y).rgb+texture(image,UV+x+y).rgb+
       texture(image,UV-x+y).rgb+texture(image,UV+x-y).rgb;
  c=mix(c,(c*2.+taps)*.1,level);
 }
 float rim=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
 ALBEDO=c+rim*vec3(.032,.045,.086);
}
