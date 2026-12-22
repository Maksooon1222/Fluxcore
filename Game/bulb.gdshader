shader_type spatial;
render_mode unshaded, cull_back, depth_draw_never;
uniform float charge=0.;
void fragment() {
 float rim=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),2.);
 float glint=pow(max(dot(NORMAL,normalize(vec3(-.44,.59,.65))),0.),63.);
 float edge=pow(max(dot(NORMAL,normalize(vec3(.63,.45,.57))),0.),174.);
 vec3 refl=reflect(-VIEW,NORMAL);
 float window=pow(max(0., dot(refl,normalize(vec3(.71,.34,-.68)))),18.)*smoothstep(.02,.05,abs(fract(refl.x*3.)-.5))*smoothstep(.016,.061,abs(fract(refl.y*2.)-.5));
 ALBEDO=.55*window*vec3(.61,.85,1.)+mix(vec3(.23,.13,.06),vec3(1.,.275,.035),charge)+rim*vec3(.69,.41,.13)+glint*vec3(1.3,1.1,.94)+edge*vec3(.62,.67,.95);
 ALPHA=.096+rim*.46+glint*.42+edge*.41+.235*charge+.18*window;
}
