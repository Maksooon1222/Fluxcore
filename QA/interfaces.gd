extends SceneTree
# Exercise real UI controls and render both languages with a temporary save.
var game
var out
var failures=0
var checks=0
var column=0
var language="ru"
var proof
var prefix=""
const SAMPLE=Vector2i(528,297)

func _initialize():
	call_deferred("run")

func check(ok,label):
	checks+=1
	if not ok:
		failures+=1
		push_error(language+" "+label)

func advance(n):
	for k in n:game._process(1./60)

func settle(n=25):
	advance(n)
	await process_frame
	await RenderingServer.frame_post_draw

func point(key,ui=null):
	if ui==null:ui=game.hud
	for hit in ui.hits:
		if hit[1]==key:return hit[0].get_center()
	check(false,"Missing action "+key)
	return Vector2(-1,-1)

func event(p,down):
	var e=InputEventMouseButton.new()
	e.position=p
	e.pressed=down
	e.button_index=MOUSE_BUTTON_LEFT
	root.push_input(e,true)

func press(key,delay=24):
	var p=point(key)
	event(p,true)
	event(p,false)
	await settle(delay)

func key(code):
	var e=InputEventKey.new()
	e.pressed=true
	e.keycode=code
	root.push_input(e,true)

func capture(name,row=-1,monitor=false):
	var ui=game.ui if monitor else game.hud
	var bounds=Rect2(0,0,1600,900) if monitor else Rect2(0,0,1440,810)
	for hit in ui.hits:
		check(bounds.encloses(hit[0]),name+" bounds "+hit[1])
		check(ui.over(hit[0].get_center())==hit[1],name+" reach "+hit[1])
		for other in ui.hits:
			if hit[1]!=other[1]:check(not hit[0].intersects(other[0]),name+" overlap "+hit[1]+","+other[1])
	for i in 3:await process_frame
	await RenderingServer.frame_post_draw
	var pic=root.get_texture().get_image()
	check(pic.get_size()==root.size,"frame size "+str(pic.get_size()))
	if root.size.x==1440:check(pic.save_png(out+prefix+language+"_"+name+".png")==OK,"image "+name)
	if row>=0:
		pic.resize(SAMPLE.x,SAMPLE.y,Image.INTERPOLATE_LANCZOS)
		pic.convert(Image.FORMAT_RGBA8)
		proof.blit_rect(pic,Rect2i(Vector2i.ZERO,SAMPLE),Vector2i(column*SAMPLE.x,row*SAMPLE.y))

func snapshot(label,row,where):
	proof=Image.create(SAMPLE.x*2,SAMPLE.y*row,false,Image.FORMAT_RGBA8)
	prefix="ui34_"+label+"_"
	out=where+"/"

func focus_on(p):
	for j in 17:game.hud.tick(1./60,p)
	await process_frame
	await RenderingServer.frame_post_draw

func terminal(section,row):
	var q=point("tab"+str(section),game.ui)
	var world=game.room.monitor.to_global(Vector3((q.x/1600.-.5)*game.room.W,(.5-q.y/900.)*game.room.H,0))
	var p=game.camera.unproject_position(world)
	event(p,true)
	event(p,false)
	await settle(35)
	check(game.ui.tab==section,"tab "+str(section))
	await capture(["stats","inventory","store"][section],row,true)

func run():
	if not "--qa" in OS.get_cmdline_user_args():
		quit(2)
		return
	await process_frame
	var dir=ProjectSettings.globalize_path("res://../QA") if OS.has_feature("editor") else OS.get_executable_path().get_base_dir().get_base_dir().path_join("QA")
	var folder=dir.path_join("ui34-test-"+str(Time.get_ticks_usec())+"-"+str(OS.get_process_id()))
	if DirAccess.make_dir_recursive_absolute(folder)!=OK:
		quit(3)
		return
	game=load("res://workshop.tscn").instantiate()
	game.qa_dir=folder
	root.add_child(game)
	await process_frame
	if game.lab.slot.get_base_dir()!=folder:
		quit(4)
		return
	game.set_process(false)
	print("Frame ",root.size)
	snapshot(str(root.size.x),10,dir)
	key(KEY_SPACE)
	await settle()
	for lang in ["ru","en"]:
		language=lang
		column=int(lang=="en")
		await press(lang)
		check(game.lab.settings.language==lang,"language")
		await focus_on(Vector2.ZERO)
		await capture("new")
	await press("start",100)
	check(game.mode=="game" and game.lab.cash==0,"start")
	key(KEY_ESCAPE)
	await settle()
	await press("main",100)
	var order=["en","ru"] if "--ru-last" in OS.get_cmdline_user_args() else ["ru","en"]
	for lang in order:
		language=lang
		column=int(lang=="en")
		await press(lang)
		await focus_on(Vector2.ZERO)
		await capture("menu",0)
		var where=point("continue")
		await focus_on(where)
		check(game.hud.heat.get("continue",.0)>.98,"hover")
		await capture("hover")
		event(where,true)
		await focus_on(where)
		check(game.hud.pressure.get("continue",.0)>.98,"press")
		await capture("pressed")
		event(Vector2(30,40),false)
		await settle()
		check(game.mode=="main" and game.hud.held_key=="","cancel press")
		await press("settings")
		check(game.modal=="settings","settings")
		await focus_on(point("dismiss"))
		check(game.hud.heat.get("close",.0)==0.,"independent close buttons")
		await focus_on(Vector2.ZERO)
		await capture("settings",1)
		await press("help")
		await capture("help",2)
		await press("dismiss")
		check(game.modal=="" and not game.hud.tutorial,"close")
		await press("start")
		check(game.modal=="confirm","protected save")
		await capture("confirm",3)
		await press("close")
		check(game.modal=="","cancel confirm")
		await press("continue",95)
		check(game.mode=="game","continue")
		game.lab.tutorial=3
		key(KEY_ESCAPE)
		await settle()
		await capture("lesson_pause",4)
		await press("skip")
		check(not game.hud.paused and game.lab.tutorial==game.Lab.DONE,"training button")
		key(KEY_ESCAPE)
		await settle()
		await focus_on(Vector2.ZERO)
		await capture("pause",5)
		var left=point("main")
		var right=point("quit")
		check(left.y==right.y and left.x<right.x,"two pause actions")
		check(not game.hud.hits.any(func(h):return h[1] in ["slot","skip"]),"clean pause")
		await press("help")
		await capture("pause_help",6)
		await press("resume")
		check(not game.hud.paused,"resume")
		game.lab.items=[115,21,5,4,1]
		game.lab.cash=726
		if game.lab.desk().links.is_empty():game.lab.connect_ports(1,2)
		game.refresh()
		key(KEY_TAB)
		await settle(70)
		await terminal(0,7)
		await terminal(1,8)
		await terminal(2,9)
		key(KEY_ESCAPE)
		await settle()
		await capture("pc_pause")
		if lang==order[0]:await press("main",100)
	check(proof.save_png(out+prefix+"proof.png")==OK,"contact sheet")
	var pos=point("quit")
	var saved=game.lab.slot
	game.lab.cash=3456
	event(pos,true)
	event(pos,false)
	var restored=game.Lab.new()
	check(game.closing and restored.restore(saved) and restored.cash==3456,"autosave on exit")
	print("RU + EN / CHECKS ",checks," FAILED ",failures," / ",language," quit persisted ",restored.cash," FL")
	if failures>0 or not game.closing:quit(maxi(1,failures))
