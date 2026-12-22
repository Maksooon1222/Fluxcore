extends SceneTree
var game
func _initialize():
	call_deferred("run")
func shot(s):
	for i in 5:await process_frame
	await RenderingServer.frame_post_draw
	var dir=ProjectSettings.globalize_path("res://../QA") if OS.has_feature("editor") else OS.get_executable_path().get_base_dir().get_base_dir().path_join("QA")
	root.get_texture().get_image().save_png(dir.path_join(s+".png"))

func click(pos,down=true,button=1):
	var e=InputEventMouseButton.new()
	e.position=pos
	e.button_index=button
	e.pressed=down
	root.push_input(e,true)
var errors=0
func check(cond,label):
	if not cond:
		push_error(label)
		errors+=1
	else:print("OK ",label)

func key(k):
	var e=InputEventKey.new()
	e.pressed=true
	e.keycode=k
	root.push_input(e,true)

func advance(n):
	for i in n:game._process(1./60)

var folder=""
func load_scene():
	game=load("res://workshop.tscn").instantiate()
	game.qa_dir=folder
	root.add_child(game)
	await process_frame
	key(KEY_SPACE)
	advance(26)
	await RenderingServer.frame_post_draw

func shutdown():
	game.closing=true
	game.sound.stop_all()
	await create_timer(.11).timeout
	game.queue_free()
	await process_frame
	await process_frame

func action(id):
	await RenderingServer.frame_post_draw
	for h in game.hud.hits:
		if h[1]==id:
			var p=h[0].get_center()
			click(p)
			click(p,false)
			advance(17)
			return
	check(false,"missing button "+id)

func slide(id,f):
	await RenderingServer.frame_post_draw
	var y=207 if id=="volume" else 266
	var p=Vector2(726+241*f,y)
	click(Vector2(747,y))
	var e=InputEventMouseMotion.new()
	e.position=p
	root.push_input(e,true)
	click(p,false)
	advance(25)
	check(is_equal_approx(game.lab.settings[id],f),"drag "+id)

func run():
	if not "--qa" in OS.get_cmdline_user_args():
		quit(2)
		return
	var dir=ProjectSettings.globalize_path("res://../QA") if OS.has_feature("editor") else OS.get_executable_path().get_base_dir().get_base_dir().path_join("QA")
	folder=dir.path_join("profile-"+str(Time.get_ticks_usec())+"-"+str(OS.get_process_id()))
	DirAccess.make_dir_recursive_absolute(folder)
	await load_scene()
	check(game.mode=="main" and not game.has_save and game.hud.over(Vector2(700,390))=="start","no progress")
	await action("en")
	await action("settings")
	await slide("volume",.34)
	await slide("rain",.84)
	await action("quality")
	await action("hints")
	await action("resolution")
	await action("full")
	await shot("settings_en")
	await action("close")
	check(not FileAccess.file_exists(game.paths[0]),"no implicit new save")
	if game.lab.slot.get_base_dir()!=folder:
		quit(3)
		return
	await action("start")
	advance(83)
	check(game.mode=="game" and game.lab.cash==0,"first start")
	await shot("english")
	key(KEY_ESCAPE)
	await action("skip")
	var lab=game.lab
	lab.total=0
	lab.cash=11943
	lab.buy(2)
	lab.buy(-2)
	lab.buy(-1)
	lab.connect_ports(1,2)
	game.refresh()
	var money=lab.cash
	check(game.save_game(),"save profile")
	var copy=game.Lab.new()
	lab.cash+=1
	money+=1
	advance(751)
	check(copy.restore(lab.slot) and copy.cash==money and copy.desks.size()==2,"autosave independent of terminal")
	key(KEY_TAB)
	advance(61)
	game.command("tab2")
	var valid=true
	for i in game.ui.CATALOG:
		game.ui.select(i)
		advance(19)
		await RenderingServer.frame_post_draw
		var strings=lab.title(i)+lab.description(i)+game.ui.effects(i,1)+lab.blocked(i)
		for j in strings.length():
			var n=strings.unicode_at(j)
			if n>=1024 and n<1280:valid=false
	check(valid,"all ten EN descriptions, effects, purchase conditions")
	await shot("catalog_en")
	click(Vector2(650,418),true,2)
	advance(58)
	key(KEY_ESCAPE)
	await action("main")
	advance(85)
	await shot("menu_en")
	var saved=FileAccess.get_file_as_string(game.paths[0])
	await action("start")
	check(game.modal=="confirm","protected new game")
	await shot("confirm_en")
	key(KEY_ENTER)
	key(KEY_ESCAPE)
	check(game.mode=="main" and game.modal=="" and FileAccess.get_file_as_string(game.paths[0])==saved,"cancel preserves data")
	await shutdown()
	await load_scene()
	var s=game.lab.settings
	check(s.language=="en" and is_equal_approx(s.volume,.34) and is_equal_approx(s.rain,.84) and s.full and s.resolution==1 and s.quality==0 and not s.hints,"all preferences after restart")
	check(game.has_save and game.lab.cash==money and game.lab.stats[0].on and game.lab.desk().levels[2]==1,"restored circuit and account")
	var count=game.lab.total
	advance(480)
	check(game.lab.total==count,"menu freezes production")
	await action("continue")
	advance(94)
	check(game.mode=="game" and game.lab.cash==money,"continue")
	key(KEY_ESCAPE)
	await action("main")
	advance(83)
	await action("ru")
	var prior=game.Lab.new()
	check(prior.restore(game.lab.slot) and prior.cash==money,"previous data loaded for fixture")
	prior.save(game.lab.slot+".previous")
	prior.save(game.lab.slot+".previous")
	await action("start")
	await action("confirm")
	advance(90)
	check(game.lab.settings.language=="ru" and game.lab.cash==0 and game.lab.tutorial==0 and game.lab.total==0,"reset only after confirmation")
	check(not FileAccess.file_exists(game.lab.slot+".previous") and not FileAccess.file_exists(game.lab.slot+".bak") and not FileAccess.file_exists(game.lab.slot+".previous.bak"),"no old backup or previous progress")
	check(copy.restore(game.lab.slot) and copy.cash==0 and copy.value()==0 and copy.desks.size()==1 and copy.desk().cords.size()==2 and copy.desk().levels==[1,1,0,0,0,0,0,0] and copy.desk().links.is_empty() and copy.total==0 and copy.sold==0 and copy.tutorial==0,"fresh inventory, equipment, connections and account")
	for setting in game.lab.settings:
		var value=game.lab.settings[setting]
		var same=is_equal_approx(copy.settings[setting],value) if value is float else copy.settings[setting]==value
		check(same,"preserved "+setting)
	await shutdown()
	await load_scene()
	check(game.has_save and game.lab.cash==0 and game.lab.desks.size()==1 and game.lab.settings.language=="ru" and is_equal_approx(game.lab.settings.volume,.34),"confirmed reset survives restart")
	await shutdown()
	folder+="/migration"
	DirAccess.make_dir_recursive_absolute(folder)
	var data=prior.snapshot()
	data.format=2
	data.desks[0].order=3
	data.settings.erase("language")
	var old_path=folder+"/workshop2.json"
	var file=FileAccess.open(old_path,FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	var raw=FileAccess.get_file_as_string(old_path)
	data.cash=341
	file=FileAccess.open(folder+"/continuation2.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	await load_scene()
	check(game.has_save and game.has_legacy and game.lab.cash==money and not game.lab.desk().has("order"),"v2 migration with two profiles")
	await action("ru")
	await action("settings")
	await shot("files_ru")
	await action("close")
	await action("en")
	await action("settings")
	await shot("files_en")
	check(game.lab.settings.language=="en","two-slot settings in both languages")
	await action("slot")
	check(game.lab.cash==341 and game.mode=="main" and game.modal=="settings" and game.lab.slot==game.paths[1] and game.lab.stats[0].on,"profile switch")
	await action("slot")
	check(game.lab.cash==money and game.lab.slot==game.paths[0],"return to first save")
	await action("slot")
	await action("close")
	await action("continue")
	advance(82)
	key(KEY_ESCAPE)
	await RenderingServer.frame_post_draw
	check(game.lab.cash==341 and game.hud.paused and not game.hud.hits.any(func(h):return h[1]=="slot"),"selected save opens without extra pause actions")
	check(raw==FileAccess.get_file_as_string(old_path),"old file unchanged")
	await shutdown()
	print("FAILED ",errors)
	quit(errors)
