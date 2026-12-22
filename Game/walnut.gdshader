shader_type spatial;
varying vec3 wp;
uniform float tint = 1.0;
uniform bool worktop=false;
float hash(vec2 p){
 vec3 q=fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
 q+=dot(q,q.yzx+33.33);
 return fract((q.x+q.y)*q.z);
}
float noise(vec2 p){
 vec2 i=floor(p),f=fract(p);
 f=f*f*(3.-2.*f);
 return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),mix(hash(i+vec2(0.,1.)),hash(i+1.),f.x),f.y);
}
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec2 p=vec2(wp.x+0.07*wp.y,wp.z+wp.y)*vec2(1.0,1.0);
 // Take derivatives before any integer board offsets to avoid artificial LOD jumps.
 vec2 footprint=fwidth(p);
 float width=max(length(dFdx(p)),length(dFdy(p)));
 float board=(p.y+1.06)/.265;
 float plank=floor(board);
 float gap=abs(fract(board+.5)-.5)*.265;
 float seam=(1.-smoothstep(.0,.00048+footprint.y,gap))*min(1.,.00135/max(.0001,footprint.y));
 p.x+=hash(vec2(plank,17.))*2.;
 vec2 grain_space=fract(p*vec2(.48,3.7736))-.5;
 float knot=length(grain_space*vec2(3.2,1.4));
 float warp=exp(-knot*6.8);
 float whorl=.012*warp*sin(knot*54.);
 float bias=noise(p*vec2(1.8,5.))*.038+noise(p*vec2(5.,19.))*.004;
 p.y+=whorl+bias+.003*sin(p.x*8.+p.y*23.);
 float streaks=noise(p*vec2(49.,102.));
 p.y+=.0016*(streaks-.5);
 float rings=noise(p*vec2(2.5,46.));
 float grain=noise(p*vec2(8.,155.));
 float hairs=mix(noise(p*vec2(56.,305.)),.5,smoothstep(.46,1.94,width*305.));
 float pores=mix(noise(p*vec2(148.,243.)),.5,smoothstep(.42,1.63,width*243.));
 float band=sin(367.*p.y+5.*rings+2.7*grain);
 float scratches=smoothstep(.76,.97,hairs);
 float a=.1+.39*rings+.21*grain+.18*hairs+.11*pores+.022*band-.14*warp+.092*(streaks-.5);
 vec3 c=mix(vec3(.016,.004,.002),vec3(.193,.071,.032),(.072+a*a*.96));
 ALBEDO=(c+.018*scratches)*tint*(.68+.37*noise(p*vec2(1.4,8.))+.18*hash(vec2(7.,plank)));
 float surface_mix=worktop?1.:0.;
 float coat=mix(1.,1.-smoothstep(.00045,.0032,footprint.y)*.86,surface_mix);
 if (worktop) ALBEDO*=1.-.39*seam;
 ROUGHNESS=.369+.04*grain+coat*(.126*(pores-.5)+.115*(rings-.4)+.013*band)+surface_mix*.023;
 // Single polished finish on the desk. A second narrow clear-coat lobe
 // resolves the light disk sharply enough to alias the wood normal.
 SPECULAR=worktop?.46:.32;
 CLEARCOAT=worktop?0.:.048;
 CLEARCOAT_ROUGHNESS=.4;
 vec3 n=vec3((pores-.5)*.018,0.,(hairs-.5)*.077+(grain-.5)*.04+.005*band+.032*(streaks-.5));
 // Keep visible fibres in the diffuse lobe. Filter subpixel slopes under clear lacquer.
 n*=coat;
 n.z+=surface_mix*.004*(noise(p*vec2(4.,38.))-.5);
 NORMAL=normalize(NORMAL + (VIEW_MATRIX*vec4(n,0.)).xyz);
}
