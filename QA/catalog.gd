extends SceneTree
# Offline studio for the baked catalog. Run in Godot with the project open and -- --qa.
const Parts=preload("res://parts.gd")
const Instrument=preload("res://instrument.gd")
const Lead=preload("res://lead.gd")
const Lab=preload("res://lab.gd")
const Room=preload("res://room.gd")
var b=Parts.new()
var demo=Lab.new()
var view=SubViewport.new()
var camera=Camera3D.new()
var stage
var lights=[]
var target_dir="res://catalog/"
var errors=0

func _initialize():
	call_deferred("run")

func studio():
	view.size=Vector2i(1680,1680)
	view.transparent_bg=true
	view.world_3d=World3D.new()
	view.msaa_3d=Viewport.MSAA_8X
	view.positional_shadow_atlas_size=4096
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	RenderingServer.positional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_ULTRA)
	view.add_child(camera)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.near=.01
	camera.far=45.
	var env=Environment.new()
	camera.environment=env
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color(0,0,0,0)
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("f6eadb")
	env.ambient_light_energy=.155
	env.reflected_light_source=Environment.REFLECTION_SOURCE_SKY
	env.sky=Sky.new()
	env.sky.process_mode=Sky.PROCESS_MODE_QUALITY
	var sky=ShaderMaterial.new()
	sky.shader=Shader.new()
	sky.shader.code="""
shader_type sky;
void sky(){
	vec3 d=EYEDIR;
	vec3 sky=mix(vec3(.026,.014,.009),vec3(.14,.11,.08),smoothstep(-.2,.7,d.y));
	float softbox=pow(max(0.,dot(d,normalize(vec3(-.84,.72,.36)))),14.);
	float rim=pow(max(0.,dot(d,normalize(vec3(.62,.54,-.54)))),19.);
	float strip=exp(-abs(d.x+.29*d.y+.26)*29.)*smoothstep(.0,.4,d.z);
	sky+=softbox*vec3(3.9,3.2,2.52)+rim*vec3(2.2,3.25,3.7)+strip*vec3(1.7,1.3,1.);
	COLOR=sky;
}"""
	env.sky.sky_material=sky
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure=.81
	env.tonemap_white=4.4
	env.ssao_enabled=true
	env.ssao_radius=.049
	env.ssao_intensity=3.
	env.ssao_detail=.84
	env.adjustment_enabled=true
	env.adjustment_contrast=1.18
	env.adjustment_saturation=1.06

func fixture(parent,id):
	var model=Instrument.new()
	parent.add_child(model)
	model.make(b,id,demo)
	model.position=Vector3.ZERO
	model.set_active(true)
	model.animate(.13,.74)
	if id==0:model.moving.rotation.y=.238
	model.shadow.hide()
	# The catalog represents the chassis. The installed grade is shown by the UI.
	for tag in model.find_children("*","Label3D",true,false):
		if "  /  " in tag.text:tag.text=tag.text.get_slice("  /  ",0)
	return model

func coil():
	var lead=Lead.new()
	stage.add_child(lead)
	lead.setup(b,demo.cord(0),0,[])
	# Actual game lead with its machined plugs, formed on a 32 cm mandrel.
	var path=[]
	for j in 441:
		var t=float(j)/440.
		var a=t*3.5*TAU
		path.append(Vector3(.164*cos(a),.018+.098*t,-.164*sin(a)))
	for j in 2:
		var anchor=path[0 if j==0 else -1]
		var tip=Vector3(.073 if j==0 else -.064,.034,.256 if j==0 else .25)
		var dir=Vector3(-.22 if j==0 else .47,.04,-1.).normalized()
		var plug=lead.plugs[j]
		plug.position=tip
		plug.basis=Basis.looking_at(-dir)
		var end=tip+.076*dir
		var knee=anchor+Vector3(0,0,.19)
		# Use the tangent on the outside of the coil to lay each free end onto the bench.
		for k in range(1,63):
			var q=anchor.bezier_interpolate(knee,end+dir*.083,end,k/62.)
			if j==0:path.push_front(q)
			else:path.append(q)
	tube(lead,path,.0118,lead.material)

func tube(node,path,r,mat):
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var x=Vector3.UP
	const SIDE=24
	for i in path.size():
		var d=(path[mini(i+1,path.size()-1)]-path[maxi(i-1,0)]).normalized()
		var z=x.cross(d).normalized()
		x=d.cross(z).normalized()
		for k in SIDE:
			var a=k*TAU/SIDE
			var n=x*cos(a)+z*sin(a)
			st.set_normal(n)
			st.add_vertex(path[i]+n*r)
			if i==0:continue
			var u=(i-1)*SIDE+k
			var v=(i-1)*SIDE+(k+1)%SIDE
			for j in [u,v,u+SIDE,v,v+SIDE,u+SIDE]:st.add_index(j)
	var m=mat.duplicate()
	m.cull_mode=BaseMaterial3D.CULL_DISABLED
	b.put(node,st.commit(),Vector3.ZERO,m)

func bench():
	var room=Room.new()
	stage.add_child(room)
	var tex=GradientTexture2D.new()
	tex.gradient=Gradient.new()
	tex.gradient.colors=PackedColorArray([Color("234842"),Color("081921")])
	tex.fill_to=Vector2(.6,1.)
	room.side_lab(b,tex)
	# Suppress the back wall, room lights and ceiling fixtures, retain actual bench assets.
	for o in room.get_children():
		if o is Light3D or o.position.z< -1.08 or o.position.y>.894 or o.position.y< -1.:o.hide()
	for id in [0,1,6]:
		var m=fixture(room,id)
		m.position.x=[.77,-.68,0.,0.,0.,0.,.01][id]
		m.position.z=.12
		m.scale=Vector3.ONE*.824
	mark_screen(room)
func mark_screen(room):
	for j in 3:
		b.ring(room.monitor,Vector3(-.337,0,.002),.155+.033*j,.008 if j==0 else .003,b.mint).rotation.x=PI/2
	for j in 4:
		b.box(room.monitor,Vector3(.23,.185-.12*j,.005),Vector3(.367 if j!=3 else .25,.019,.004),b.lit("6cc1b2",.8))


func facet(st,a,d,c):
	var normal=(d-a).cross(c-a)
	if normal.length_squared()<.0000001:return
	normal=normal.normalized()
	if normal.dot(a+d+c)<0.:normal=-normal
	for i in 3:
		st.set_normal(normal)
		st.set_uv([Vector2.ZERO,Vector2.RIGHT,Vector2.DOWN][i])
		st.add_vertex([a,d,c][i])

func jewel(profile,count,color):
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var prev=[]
	for row in profile:
		var ring=[]
		for j in count:
			var a=(j+row[2])*TAU/count
			ring.append(Vector3(cos(a)*row[1],row[0],sin(a)*row[1]))
		if not prev.is_empty():
			for j in count:
				var k=(j+1)%count
				facet(st,prev[j],prev[k],ring[j])
				facet(st,ring[j],prev[k],ring[k])
		prev=ring
	var mat=ShaderMaterial.new()
	mat.shader=Shader.new()
	mat.shader.code="""
shader_type spatial;
render_mode unshaded,cull_disabled;
uniform vec3 tint:source_color;
varying vec3 v;
void vertex(){ v=VERTEX; }
void fragment(){
	vec3 n=normalize(NORMAL);
	if(dot(n,VIEW)<0.)n=-n;
	vec3 ray=refract(-VIEW,n,.59);
	vec3 r=reflect(-VIEW,n);
	float rim=pow(1.-abs(n.z),2.3);
	vec3 q=v+ray*.43;
	float f=abs(fract(dot(q,vec3(3.,1.4,-1.1)))-.5);
	float g=abs(fract(dot(q,vec3(-2.,2.85,1.14)))-.5);
	float cut=step(f,g);
	float h=fract(.36+dot(r,vec3(.91,.42,.49)));
	float light=pow(h,2.)*.98+.037+cut*.21+pow(1.-2.*min(f,g),6.)*.42;
	float caustic=pow(abs(dot(r,normalize(vec3(-.43,.68,.59)))),6.);
	float flash=pow(abs(dot(r,normalize(vec3(.32,.54,-.48)))),9.);
	vec3 col=tint*light+sqrt(tint)*(caustic*.48+rim*.62)+vec3(1.,.92,.8)*flash*1.27;
	vec3 bary=vec3(UV,1.-UV.x-UV.y);
	vec3 edge=bary/max(fwidth(bary),vec3(.00001));
	float dist=min(min(edge.x,edge.y),edge.z);
	col+=(1.07+rim+.78*h)*sqrt(sqrt(tint))*(exp(-.51*dist)+.23*exp(-.072*dist));
	col+=pow(max(0.,1.-abs(n.z-.82)*3.),8.)*.22;
	ALBEDO=col;
}"""
	mat.set_shader_parameter("tint",Color(color))
	return b.put(stage,st.commit(),Vector3.ZERO,mat)

func mineral(i):
	match i:
		0:jewel([[.44,0,0],[.008,.315,.21],[-.045,.314,.21],[-.43,0,0]],6,"e4c9a9").rotation=Vector3(-.12,.17,-.08)
		1:jewel([[.38,0,0],[.16,.33,.31],[-.095,.395,.81],[-.35,.17,1.31],[-.39,0,0]],5,"39e595").rotation=Vector3(.1,-.28,.14)
		2:
			for j in 7:
				var obj=jewel([[.23,0,0],[.044,.098,.15],[-.105,.075,.46],[-.19,0,0]],5,"5eafff")
				obj.rotation=Vector3(.17,-.22,j*TAU/7+.04)
				obj.position=obj.basis.y*.222
			b.ball(stage,Vector3(0,0,.052),Vector3.ONE*.133,b.brass)
			b.ball(stage,Vector3(0,0,.106),Vector3.ONE*.058,b.amber)
		3:jewel([[.36,0,0],[.303,.233,.0],[.089,.394,.5],[-.117,.381,1.],[-.32,.236,1.5],[-.396,0,0]],8,"ce72ff").rotation=Vector3(.19,.62,-.09)
		4:
			var shard=jewel([[.46,0,.1],[.123,.243,.34],[-.208,.197,.49],[-.426,0,0]],5,"ff9824")
			shard.rotation=Vector3(.013,.71,-.25)
			var spur=jewel([[.33,0,0],[.02,.105,.17],[-.31,0,0]],4,"ffb43c")
			spur.position=Vector3(.078,-.119,.047)
			spur.rotation.z=-.49

func sun(pos,hex,energy,shadow=false):
	var light=DirectionalLight3D.new()
	view.add_child(light)
	light.position=pos
	light.look_at(Vector3.ZERO)
	light.light_color=Color(hex)
	light.light_energy=energy
	light.shadow_enabled=shadow
	light.shadow_bias=.015
	light.shadow_normal_bias=.34
	light.directional_shadow_max_distance=12.
	light.light_angular_distance=2.5
	lights.append(light)

func render_id(i,english):
	b.english=english
	stage=b.group(view)
	var target=Vector3.ZERO
	var eye=Vector3(.41,.36,1.3)*2.5
	camera.environment.tonemap_exposure=1. if i>9 else .81
	if i<8:
		fixture(stage,i)
		target.y=.235 if i<2 else .174
		camera.size=.692
	elif i==8:
		coil()
		target.y=.066
		eye=Vector3(.51,1.14,1.62)*2.2
		camera.size=.59
	elif i==9:
		bench()
		eye=Vector3(1.95,2.1,5.6)
		camera.size=5.35
	else:
		mineral(i-10)
		eye=Vector3(0,.15,3.)
		camera.size=1.04
	camera.position=target+eye
	camera.look_at(target)
	for k in 6:await process_frame
	await RenderingServer.frame_post_draw
	var img=view.get_texture().get_image()
	var box=img.get_used_rect()
	var file=str(i)+(("_en" if english else "_ru") if i<8 or i==9 else "")+".png"
	print(file," ",box)
	if box.size.x<32 or box.size.y<32 or not Rect2i(Vector2i.ZERO,img.get_size()).encloses(box.grow(4)):
		errors+=1
		push_error("Clipped or blank frame "+file)
	else:
		img=img.get_region(box.grow(4))
		img.fix_alpha_edges()
		var scale=minf(1.,(704. if i>9 else 1152.)/maxf(img.get_width(),img.get_height()))
		img.resize(roundi(img.get_width()*scale),roundi(img.get_height()*scale),Image.INTERPOLATE_LANCZOS)
		if img.save_png(target_dir+file)!=OK:errors+=1
	stage.queue_free()

func run():
	if not OS.has_feature("editor") or not "--qa" in OS.get_cmdline_user_args():quit(2);return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(target_dir))
	demo.desk().levels.fill(1)
	studio()
	sun(Vector3(-2,3.8,2.3),"ffe5c0",1.55,true)
	sun(Vector3(2.4,1.8,-1.),"d6f1ff",1.34)
	sun(Vector3(-1.,1.,-2.),"ffc77e",1.56)
	sun(Vector3(.5,.2,3.),"ffebd4",.24)
	for i in 15:
		await render_id(i,false)
		if i<8 or i==9:await render_id(i,true)
	view.queue_free()
	await process_frame
	quit(errors)
