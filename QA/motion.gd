extends SceneTree
# Render the real transitions and inspect a cropped view of the 3D logo.
var game
var out
var failures=0
var strip=Image.create(1440,1080,false,Image.FORMAT_RGBA8)

func _initialize():
	call_deferred("run")

func check(ok,label):
	if not ok:
		failures+=1
		push_error(label)
	else:print("OK ",label)

func advance(n):
	for k in n:game._process(1./60)

func frame():
	for i in 3:await process_frame
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()

func sample(index,steps):
	advance(steps)
	var img=await frame()
	img.resize(480,270,Image.INTERPOLATE_LANCZOS)
	img.convert(Image.FORMAT_RGBA8)
	strip.blit_rect(img,Rect2i(0,0,480,270),Vector2i((index%3)*480,floori(index/3.)*270))

func logo():
	var img=await frame()
	var scale=img.get_width()/1600.
	return img.get_region(Rect2i(roundi(44*scale),roundi(26*scale),roundi(36*scale),roundi(42*scale)))

func key(code):
	var e=InputEventKey.new()
	e.pressed=true
	e.keycode=code
	root.push_input(e,true)

func run():
	if not "--qa" in OS.get_cmdline_user_args():quit(2);return
	out=(ProjectSettings.globalize_path("res://../QA") if OS.has_feature("editor") else OS.get_executable_path().get_base_dir().get_base_dir().path_join("QA"))+"/"
	game=load("res://workshop.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.set_process(false)
	key(KEY_SPACE)
	advance(22)
	game.settings_click("settings")
	await sample(0,2)
	await sample(1,5)
	check(game.hud.sheet.opacity>.4 and game.hud.sheet.opacity<.65,"settings halfway")
	await sample(2,7)
	game.settings_click("close")
	await sample(3,2)
	await sample(4,3)
	check(game.hud.sheet.opacity>.3 and game.hud.sheet.opacity<.65,"closing midpoint")
	await sample(5,6)
	check(game.hud.sheet.opacity==0.,"fully closed")
	game.enter_game(true)
	advance(95)
	var lab=game.lab
	lab.tutorial=lab.FREE
	lab.cash=50014
	lab.connect_ports(1,2)
	game.refresh()
	key(KEY_TAB)
	advance(80)
	var a=await logo()
	advance(84)
	var z=await logo()
	var diff=0
	for x in a.get_width():
		for y in a.get_height():
			var c=a.get_pixel(x,y)
			var d=z.get_pixel(x,y)
			if absf(c.g-d.g)+absf(c.r-d.r)+absf(c.b-d.b)>.10:diff+=1
	check(diff>40,"animated crystal pixels "+str(diff))
	check(game.screens[0].badge==game.screens[1].badge and game.hud.badge.rig.rotation.length()>.02,"shared 3D render")
	key(KEY_ESCAPE)
	await sample(6,2)
	await sample(7,5)
	await sample(8,7)
	key(KEY_ESCAPE)
	await sample(9,2)
	await sample(10,3)
	await sample(11,6)
	check(game.hud.sheet.opacity==0. and game.using_pc,"return to monitor")
	check(strip.save_png(out+"motion34.png")==OK,"keyframes")
	game.command("tab2")
	game.ui.select(-2)
	advance(33)
	game.command("buy-2")
	check(lab.tutorial==lab.WALK_OUT and lab.desks.size()==2,"guide after purchase")
	game.pc(false)
	advance(80)
	check(game.ui.tab==0 and game.hud.instructions(lab.tutorial)[1].contains("D"),"outbound guide")
	var shot=await frame()
	shot.save_png(out+"guide34_out.png")
	key(KEY_D)
	advance(145)
	check(lab.index==1 and lab.tutorial==lab.WALK_BACK and game.hud.instructions(lab.tutorial)[1].contains("A"),"return guide")
	shot=await frame()
	shot.save_png(out+"guide34_back.png")
	key(KEY_A)
	advance(145)
	check(lab.index==0 and lab.tutorial==lab.DONE,"both directions")
	print("FAILED ",failures)
	game.closing=true
	game.sound.stop_all()
	await create_timer(.14).timeout
	game.queue_free()
	await process_frame
	quit(failures)
