extends SceneTree
var game
var dir=""
var base=Image.new()
func _initialize():
	call_deferred("run")
func shot(s):
	for i in 12:await process_frame
	await RenderingServer.frame_post_draw
	var pic=root.get_texture().get_image()
	var box=Rect2i(105,542,370,240)
	var patch=pic.get_region(box)
	var total=0.
	var spike=0.
	var peak=0.
	var rows=0.
	for y in range(1,box.size.y-1):
		var variation=0.
		for x in range(1,box.size.x-1):
			var lum=patch.get_pixel(x,y).get_luminance()
			var dh=absf(lum-.5*(patch.get_pixel(x+1,y).get_luminance()+patch.get_pixel(x-1,y).get_luminance()))
			var dv=absf(lum-.5*(patch.get_pixel(x,y+1).get_luminance()+patch.get_pixel(x,y-1).get_luminance()))
			if lum>.7:
				variation+=dv
				spike+=dh+dv
				total+=1
				peak=maxf(peak,maxf(dv,dh))
		rows=maxf(rows,variation)
	print(s,": high pixels ",total," mean residual ",spike/maxf(total,1.)," peak ",peak," worst row ",rows)
	patch.save_png(dir+"/light_"+s+".png")
	if s=="base":pic.save_png(dir+"/light_scene.png")
func run():
	if not "--qa" in OS.get_cmdline_user_args():
		quit(2)
		return
	dir=ProjectSettings.globalize_path("res://../QA") if OS.has_feature("editor") else OS.get_executable_path().get_base_dir().get_base_dir().path_join("QA")
	game=load("res://workshop.tscn").instantiate()
	root.add_child(game)
	for i in 8:await process_frame
	game.mode="game"
	game.menu_mix=0.
	game.camera.fov=34.5
	game.move_camera(.0)
	for frame in 36:await process_frame
	game.hud.visible=false
	game.lab.tutorial=99
	for w in game.leads:w.hide()
	var key=game.room.key
	var wood=game.b.wood
	for o in game.room.get_children():
		if o is MeshInstance3D and is_equal_approx(o.position.y,-.024):wood=o.material_override
	var src=wood.shader.code
	var original=key.light_specular
	await shot("base")
	key.shadow_enabled=false
	await shot("shadows_off")
	key.shadow_enabled=true
	var env=game.room.env
	env.glow_enabled=false
	env.ssao_enabled=false
	env.volumetric_fog_enabled=false
	game.vignette.hide()
	await shot("post_off")
	game.vignette.show()
	game.adjust()
	key.light_specular=.0
	await shot("spec_off")
	key.light_specular=original
	var nominal=key.light_size
	key.light_size=.04
	await shot("source")
	key.light_size=nominal
	var planes=[]
	for o in game.room.get_children():
		if o is MeshInstance3D and is_equal_approx(o.position.y,-.024):
			planes.append(o)
			o.hide()
	var top=game.b.box(game.room,Vector3(0,-.024,0),Vector3(3.93,.048,2.12),game.b.wood)
	await shot("flat")
	top.hide()
	for o in planes:o.show()
	var testcoat=Shader.new()
	testcoat.code=src.replace("CLEARCOAT=worktop?0.:.048;","CLEARCOAT=.048;").replace("SPECULAR=worktop?.46:.32;","SPECULAR=.32;")
	wood.shader=testcoat
	wood.set_shader_parameter("worktop",true)
	await shot("double_coat")
	var mock=Shader.new()
	mock.code=src.left(src.find(" NORMAL=normalize("))+"\n}"
	if src.contains(" NORMAL=normalize("):
		wood.shader=mock
		wood.set_shader_parameter("worktop",true)
		await shot("normals_off")
	wood.shader=preload("res://walnut.gdshader")
	wood.set_shader_parameter("worktop",true)
	root.msaa_3d=Viewport.MSAA_DISABLED
	await shot("msaa_off")
	game.adjust()
	game.closing=true
	game.sound.stop_all()
	await create_timer(.11).timeout
	game.queue_free()
	await process_frame
	quit()
