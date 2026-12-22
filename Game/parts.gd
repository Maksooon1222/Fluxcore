extends RefCounted
# Small library of machined parts. Dimensions are in metres, Y is up.
var materials={}
var geometry={}
var wood=ShaderMaterial.new()
var brass
var bronze
var iron
var black
var rubber
var steel
var ivory
var mint
var amber
var violet
var english=false
var font=SystemFont.new()
var mono=SystemFont.new()
var ao
var noise=NoiseTexture2D.new()

func _init():
	font.font_names=PackedStringArray(["Segoe UI","Arial"])
	font.font_weight=650
	mono.font_names=PackedStringArray(["Consolas","Courier New"])
	wood.shader=preload("res://walnut.gdshader")
	var n=FastNoiseLite.new()
	n.frequency=.21
	noise.generate_mipmaps=true
	noise.noise=n
	noise.seamless=true
	noise.as_normal_map=true
	noise.bump_strength=.55
	brass=mat("cf9757",.72,.29)
	bronze=mat("895032",.65,.36)
	iron=mat("38343a",.66,.35)
	black=mat("1e1e25",.44,.37)
	steel=mat("a8a4a0",.82,.29)
	ivory=mat("c7b89a",.23,.39)
	rubber=mat("13131a",.07,.59)
	mint=lit("44ffce",2.0)
	amber=lit("ff9c43",2.2)
	violet=lit("bc95ff",2.0)
	var grad=Gradient.new()
	grad.offsets=PackedFloat32Array([0.,.65,1.])
	grad.colors=PackedColorArray([Color(0,0,0,.98),Color(0,0,0,.58),Color(0,0,0,0)])
	var tex=GradientTexture2D.new()
	tex.gradient=grad
	tex.fill=GradientTexture2D.FILL_RADIAL
	tex.fill_from=Vector2(.5,.5)
	tex.fill_to=Vector2(.5,0)
	ao=StandardMaterial3D.new()
	ao.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	ao.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	ao.albedo_texture=tex
	ao.render_priority=-2

func mat(hex:String, metal=0.0, rough=.54):
	var key=hex+str(metal)+str(rough)
	if materials.has(key):return materials[key]
	if metal>.30:
		var alloy=ShaderMaterial.new()
		alloy.shader=preload("res://alloy.gdshader")
		alloy.set_shader_parameter("pigment",Color(hex))
		alloy.set_shader_parameter("metal",metal)
		alloy.set_shader_parameter("finish",rough)
		materials[key]=alloy
		return alloy
	var m=StandardMaterial3D.new()
	m.albedo_color=Color(hex)
	m.metallic=metal
	m.roughness=rough
	if metal>.05:
		m.normal_enabled=true
		m.normal_texture=noise
		m.uv1_triplanar=true
		m.uv1_world_triplanar=true
		m.uv1_scale=Vector3.ONE*2.7
		m.normal_scale=.58 if metal>.22 else .21
	materials[key]=m
	return m

func lit(hex:String,power=1.0):
	var m=StandardMaterial3D.new()
	m.albedo_color=Color(hex)*.3
	m.emission_enabled=true
	m.emission=Color(hex)
	m.emission_energy_multiplier=power
	return m

func glass(hex:String,opacity):
	var m=StandardMaterial3D.new()
	m.albedo_color=Color(Color(hex),opacity)
	m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness=.12
	m.metallic=.18
	m.cull_mode=BaseMaterial3D.CULL_DISABLED
	return m

func group(p,pos=Vector3.ZERO):
	var o=Node3D.new()
	p.add_child(o)
	o.position=pos
	return o

func put(p,m,pos,material,shadow=true):
	var o=MeshInstance3D.new()
	o.mesh=m
	o.material_override=material
	if not shadow:o.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.add_child(o)
	o.position=pos
	return o

func box(p,pos,d,material,r=0.0):
	var key=str(d)+str(r)
	if not geometry.has(key):
		if r<=0.0:
			var m=BoxMesh.new()
			m.size=d
			geometry[key]=m
		else:
			geometry[key]=bevel(d,minf(d[d.min_axis_index()]*.489,r))
	return put(p,geometry[key],pos,material)

func bevel(d,r):
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var index=-1
	var core=d*.5-Vector3.ONE*r
	for n in [Vector3.RIGHT,Vector3.LEFT,Vector3.UP,Vector3.DOWN,Vector3.BACK,Vector3.FORWARD]:
		var u=Vector3.RIGHT if n.x==0 else Vector3.UP
		var v=n.cross(u)
		var a=absf(u.dot(d))*.5
		var b=absf(v.dot(d))*.5
		var xs=[-a,-a+.57*r,-a+r,a-r,a-.57*r,a]
		var ys=[-b,-b+.57*r,-b+r,b-r,b-.57*r,b]
		for y in range(6):
			for x in range(6):
				var t=n*d*.5+u*xs[x]+v*ys[y]
				var q=t.clamp(-core,core)
				var norm=(t-q).normalized()
				st.set_normal(norm)
				st.set_uv(Vector2(xs[x],ys[y]))
				st.add_vertex(q+norm*r)
				index+=1
				if x>0 and y>0:
					var i=index
					for j in [i-7,i-1,i,i-7,i,i-6]:st.add_index(j)
	return st.commit()

func cyl(p,pos,r,h,material,rt=-1.,sides=60):
	var key="c%s %s %s %s"%[r,h,rt,sides]
	if not geometry.has(key):
		var m=CylinderMesh.new()
		m.radial_segments=sides
		m.rings=1
		m.top_radius=rt if rt>=0.0 else r
		m.bottom_radius=r
		m.height=h
		geometry[key]=m
	return put(p,geometry[key],pos,material)

func ball(p,pos,d,material):
	if not geometry.has("s"):
		var m=SphereMesh.new()
		m.radial_segments=48
		m.rings=25
		geometry.s=m
	var o=put(p,geometry.s,pos,material)
	o.scale=d
	return o

func ring(p,pos,r,w,material):
	var k="t%s %s"%[r,w]
	if not geometry.has(k):
		var m=TorusMesh.new()
		m.inner_radius=r-w
		m.outer_radius=r+w
		m.rings=64
		m.ring_segments=14
		geometry[k]=m
	return put(p,geometry[k],pos,material)

func along(o,dir):
	var y=dir.normalized()
	var x=(Vector3.RIGHT if absf(y.x)<.95 else Vector3.UP).cross(y).normalized()
	o.basis=Basis(x,y,x.cross(y))
	return o

func bar(p,a,b,r,m,sides=16):
	return along(cyl(p,(a+b)*.5,r,a.distance_to(b),m,-1.,sides),b-a)

func face(p,pos,r,h,m,sides=32):
	var o=cyl(p,pos,r,h,m,-1.,sides)
	o.rotation.x=PI/2
	return o

func sign_text(p,pos,ru,en,size,m,top=false):
	var sign=print3(p,pos,en if english else ru,size,m,top)
	sign.set_meta("translations",[ru,en])
	sign.add_to_group("inscriptions")
	return sign

func localize(tree,en):
	english=en
	for sign in tree.get_nodes_in_group("inscriptions"):
		sign.text=sign.get_meta("translations")[int(en)]
		var v=sign.get_viewport()
		if v is SubViewport:v.render_target_update_mode=SubViewport.UPDATE_ONCE

func print3(p,pos,s,size,m,top=false):
	var o=Label3D.new()
	o.text=s
	o.font=mono
	o.font_size=48
	o.outline_size=0
	o.pixel_size=size/35.
	o.modulate=Color(m)
	o.shaded=false
	o.double_sided=false
	p.add_child(o)
	o.position=pos
	if top:o.rotation.x=-PI*.5
	return o

func shade(p,pos,w,h):
	var m=PlaneMesh.new()
	m.size=Vector2(w,h)
	return put(p,m,pos,ao,false)

func light(p,pos,hex,en,r,sh=false):
	var o=OmniLight3D.new()
	p.add_child(o)
	o.position=pos
	o.light_color=Color(hex)
	o.light_energy=en
	o.omni_range=r
	o.omni_attenuation=1.35
	o.shadow_enabled=sh
	o.shadow_bias=.046
	o.shadow_normal_bias=.40
	o.light_size=.045 if sh else .0
	return o

func spot(p,pos,target,hex,en,r,angle,sh=true):
	var o=SpotLight3D.new()
	p.add_child(o)
	o.position=pos
	o.look_at(target)
	o.light_color=Color(hex)
	o.light_energy=en
	o.spot_range=r
	o.spot_angle=angle
	o.spot_angle_attenuation=.7
	o.spot_attenuation=1.24
	o.light_size=.135
	o.shadow_enabled=sh
	o.shadow_bias=.034
	o.shadow_normal_bias=.40
	return o
