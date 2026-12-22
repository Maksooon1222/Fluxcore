extends SceneTree
# Layout sweep for the exported build, with an isolated, reproducible workshop.
var game
var out
var failures=0
var checks=0
func _initialize():
	call_deferred("run")

func verify(ok,label):
	checks+=1
	if not ok:
		failures+=1
		push_error(label)

func capture(label):
	for frame in 4:await process_frame
	await RenderingServer.frame_post_draw
	var pic=root.get_texture().get_image()
	print(label," ",pic.get_size())
	verify(pic.save_png(out+label+".png")==OK,label)

func step(n):
	for k in n:game._process(1./60)

func run():
	if not "--qa" in OS.get_cmdline_user_args():
		quit(2)
		return
	await process_frame
	print("Window ",root.size," screen ",DisplayServer.screen_get_size()," scale ",root.content_scale_factor)
	out=(ProjectSettings.globalize_path("res://../QA") if OS.has_feature("editor") else OS.get_executable_path().get_base_dir().get_base_dir().path_join("QA"))+"/"
	out+="gallery_"+str(root.size.x)+"_"
	game=load("res://workshop.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.set_process(false)
	step(113)
	await capture("intro")
	step(130)
	await capture("menu")
	game.enter_game(true)
	step(95)
	var lab=game.lab
	lab.tutorial=lab.DONE
	lab.items=[136,28,12,8,2]
	lab.cash=6808
	lab.rng.seed=1804
	var d=lab.desk()
	d.levels[0]=2
	d.levels[2]=1
	d.cords.append(lab.cord(1))
	lab.calculate()
	for edge in [[1,4],[5,2]]:verify(lab.connect_ports(edge[0],edge[1]),"wire")
	lab.tidy()
	game.refresh()
	game.pc(true)
	step(92)
	game.ui.motion(Vector2(-1,-1))
	await capture("stats")
	for lang in ["ru","en"]:
		game.settings_click(lang)
		verify(game.previews.size()==15,"catalog size")
		for i in 15:
			var tex=game.previews[i]
			verify(tex and maxi(tex.get_width(),tex.get_height())>=704,"resolution "+str(i))
			if i<8 or i==9:verify(tex.resource_path.ends_with("_"+lang+".png"),"localized plate")
		game.ui.switch(1)
		step(45)
		await capture(lang+"_inventory")
		verify(game.ui.hits.size()==9,"all sale actions")
		game.ui.switch(2)
		for id in game.ui.CATALOG:
			game.ui.select(id)
			step(30)
			var line=""
			var rows=1
			for word in lab.description(id).split(" "):
				if game.b.font.get_string_size(line+" "+word,0,-1,22).x>573:
					rows+=1
					line=""
				line+=(" " if line!="" else "")+word
			verify(rows<=3,lang+" description rows "+str(id)+" "+str(rows))
			if id in [0,2,3,-2] and lang=="ru":await capture(lang+"_item"+str(id))
			else:
				await process_frame
				await RenderingServer.frame_post_draw
			var actions=[]
			for hit in game.ui.hits:
				verify(Rect2(0,0,1600,900).encloses(hit[0]),"bounds "+hit[1])
				verify(game.ui.over(hit[0].get_center())==hit[1],"hit "+hit[1])
				actions.append(hit[1])
			verify("buy"+str(id) in actions,lang+" purchase "+str(id))
	game.settings_click("ru")
	game.ui.switch(0)
	d.levels.fill(4)
	d.cords.clear()
	for i in 7:d.cords.append(lab.cord(i))
	lab.calculate()
	for edge in [[1,12],[13,8],[9,4],[5,6],[7,10],[11,14],[15,2]]:
		verify(lab.connect_ports(edge[0],edge[1]),"full route")
	lab.tidy()
	game.refresh()
	step(60)
	await capture("full")
	print("CHECKS ",checks," FAILED ",failures)
	game.closing=true
	game.sound.stop_all()
	await create_timer(.14).timeout
	game.queue_free()
	await process_frame
	quit(failures)
