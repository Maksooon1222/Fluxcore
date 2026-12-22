extends SubViewport
# Two asymmetric, bevelled pieces of optical glass, viewed through an orthographic lens.
var halves=[]
var rig=Node3D.new()
var panels=[]
var light_phase=0.

func setup(pixels=640):
	size=Vector2i(pixels,pixels)
	transparent_bg=true
	own_world_3d=true
	msaa_3d=Viewport.MSAA_4X
	render_target_update_mode=SubViewport.UPDATE_ONCE
	add_child(rig)
	var cam=Camera3D.new()
	add_child(cam)
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.size=2.82
	cam.position=Vector3(0,0,4)
	for j in 2:
		var half=Node3D.new()
		rig.add_child(half)
		halves.append(half)
		var surface=SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		var outline=[Vector3(-.72,.38,0),Vector3(.14,1.06,0),Vector3(-.17,.145,0),Vector3(.035,.145,0),Vector3(-.38,-.742,0),Vector3(-.49,-.19,0),Vector3(-.64,-.46,0)]
		var center=Vector3(-.398,.134,.355)
		var inset=[]
		for v in outline:
			var q=v.lerp(center,.094)
			q.z=.058
			inset.append(q)
		for i in outline.size():
			var n=(i+1)%outline.size()
			var a=outline[i]
			var d=outline[n]
			var c=inset[i]
			var b=inset[n]
			var base=a-Vector3.BACK*.194
			var other=d-Vector3.BACK*.194
			face(surface,a,d,b,.84)
			face(surface,a,b,c,.84)
			face(surface,a,base,other,.13)
			face(surface,a,other,d,.13)
			face(surface,base,center-Vector3.BACK*.78,other,.21)
			if i in [3,4,0]:
				var ridge=(c+b)*.5+Vector3.BACK*.058
				face(surface,c,ridge,center,.49)
				face(surface,ridge,b,center,.66)
			else:face(surface,c,b,center,.55)
		var o=MeshInstance3D.new()
		o.mesh=surface.commit()
		var mat=ShaderMaterial.new()
		mat.shader=preload("res://opal.gdshader")
		mat.set_shader_parameter("tint",Color("58ffcd") if j==0 else Color("22d68c"))
		o.material_override=mat
		half.add_child(o)
		o.rotation.z=PI*j
		panels.append(mat)

func face(st,a,b,c,factor):
	var normal=(b-a).cross(c-a).normalized()
	if normal.z<0:normal=-normal
	for v in [a,b,c]:
		st.set_normal(normal)
		st.set_uv(Vector2(factor,0))
		st.add_vertex(v)

func animate(t,clock):
	var q=1.-smoothstep(.0,1.28,t)
	rig.rotation=Vector3(-.11+.074*sin(clock*.92),.22*sin(clock*.73)+q*2.7,.04*sin(.5*clock)+q*1.35)
	for j in 2:
		var sign0=1.-2.*j
		halves[j].position=Vector3(-.66*q*sign0,.39*q*sign0,.14*q)
		halves[j].rotation.y=sign0*.83*q
		panels[j].set_shader_parameter("phase",clock)
	render_target_update_mode=SubViewport.UPDATE_ONCE
