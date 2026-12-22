shader_type canvas_item;
render_mode unshaded;
uniform sampler2D screen : hint_screen_texture, filter_linear_mipmap;
uniform float strength=1.;
uniform float defocus=0.;
void fragment() {
 vec2 uv=UV-.5;
 float v=smoothstep(.096,.55,dot(uv,uv));
 vec3 base=textureLod(screen,SCREEN_UV,defocus*1.14).rgb;
 float shade=mix(.56*v*strength,.11+v*.5,defocus);
 COLOR=vec4(mix(base,vec3(.012,.012,.046),shade),1.);
}
