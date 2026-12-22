shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
float h(vec2 p){return fract(sin(dot(mod(p,vec2(197.)),vec2(86.1,278.7)))*4375.5);}
float layer(vec2 uv,vec2 scale,float speed) {
 vec2 p=uv*scale;
 float k=h(vec2(floor(p.x),9.));
 p.y-=TIME*speed*(.27+k)+7.*k;
 vec2 id=floor(p);
 float seed=h(id);
 vec2 f=fract(p)-vec2(.1+.8*seed,.5);
 f.x+=sin(f.y*6.+seed*21.)*.027;
 float tail=smoothstep(.047,.003,abs(f.x))*smoothstep(-.4,.0,f.y)*step(f.y,0.)*.26;
 float drop=smoothstep(.102,.0,length(f*vec2(1.,4.)));
 return (tail+drop)*smoothstep(.24,.92,seed);
}
void fragment(){
 vec2 uv=UV;
 float rain=layer(uv,vec2(81.,19.),.32)+layer(uv,vec2(68.,5.),1.8)+layer(uv,vec2(145.,82.),.02);
 ALBEDO=vec3(.46,.69,.97);
 ALPHA=.026+clamp(rain*.84,.0,.9);
}
