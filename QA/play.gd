extends SceneTree
var game
func _initialize():
	call_deferred("run")
func shot(s):
	for i in 5:await process_frame
	await RenderingServer.frame_post_draw
	var dir=ProjectSettings.globalize_path("res://../QA") if OS.has_feature("editor") else OS.get_executable_path().get_base_dir().get_base_dir().path_join("QA")
	root.get_texture().get_image().save_png(dir.path_join(s+("_en" if "--en" in OS.get_cmdline_user_args() else "")+".png"))

func click(pos,down=true,button=1):
	var e=InputEventMouseButton.new()
	e.position=pos
	e.button_index=button
	e.pressed=down
	root.push_input(e,true)
func point(k):
	return game.camera.unproject_position(game.socket(k))
func drag(a,c):
	click(point(a))
	click(point(c),false)
func hit(s):
	for v in game.ui.hits:
		if v[1]==s:
			var p=v[0].get_center()
			var world=game.room.monitor.to_global(Vector3((p.x/1600.-.5)*game.room.W,(.5-p.y/900.)*game.room.H,0))
			var cursor=game.camera.unproject_position(world)
			click(cursor)
			click(cursor,false)
			return
	errors+=1
	push_error("Missing action "+s)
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

func plug(i,e):
	return game.camera.unproject_position(game.leads[i].plugs[e].global_position)
func gesture(p,q):
	click(p)
	click(q,false)

func run():
	if not "--qa" in OS.get_cmdline_user_args():
		quit(2)
		return
	game=load("res://workshop.tscn").instantiate()
	root.add_child(game)
	await process_frame
	advance(80)
	await shot("boot")
	advance(160)
	await shot("menu")
	if "--en" in OS.get_cmdline_user_args():game.settings_click("en")
	key(KEY_ENTER)
	advance(85)
	var lab=game.lab
	lab.rng.seed=160
	var translated=true
	var lang=int(lab.settings.language=="en")
	for sign0 in get_nodes_in_group("inscriptions"):
		if sign0.text!=sign0.get_meta("translations")[lang]:translated=false
	check(translated and get_nodes_in_group("inscriptions").size()>30,"physical inscriptions and catalog language")
	for id in game.ui.CATALOG:
		var words=lab.title(id)+lab.description(id)+game.ui.effects(id,1)+lab.blocked(id)
		for j in words.replace("FL","").replace(" D","").length():
			var n=words.replace("FL","").replace(" D","").unicode_at(j)
			if (lang==1 and n>=1024 and n<1280) or (lang==0 and ((n>=65 and n<=90) or (n>=97 and n<=122))):translated=false
	check(translated,"localized names and effects")
	check(game.mode=="game" and lab.cash==0,"new game")
	await shot("start")
	click(Vector2(718,312),true,4)
	advance(40)
	check(lab.tutorial==1,"camera")
	var center=game.camera.unproject_position(game.devices[0].to_global(Vector3.UP*.256))
	gesture(center,center-Vector2(45,0))
	advance(45)
	check(lab.tutorial==2,"device drag")
	await shot("training")
	gesture(plug(0,0),point(1))
	advance(32)
	check(lab.tutorial==3,"first contact")
	click(point(1),true,2)
	click(point(1),false,2)
	advance(32)
	check(lab.tutorial==4,"disconnect")
	gesture(plug(0,0),point(1))
	advance(32)
	check(lab.tutorial==5,"reattach")
	gesture(plug(0,1),point(2))
	check(lab.tutorial==6 and lab.stats[0].on,"complete")
	advance(320)
	check(lab.total>=1 and lab.tutorial==7,"production")
	await shot("active")
	click(Vector2(720,183))
	advance(60)
	check(lab.tutorial==8 and game.using_pc,"read monitor")
	await shot("overview")
	var keys=[]
	for h in game.ui.hits:keys.append(h[1])
	check(keys==["tab0","tab1","tab2"],"only three navigation controls")
	hit("tab1")
	advance(18)
	await shot("stock")
	hit("sellall")
	check(lab.tutorial==10 and lab.sold>0,"sale")
	for i in 42:
		if lab.value()+lab.cash>=lab.price(2):break
		advance(60)
	await RenderingServer.frame_post_draw
	hit("sellall")
	advance(40)
	check(lab.value()==0 and lab.cash>=14 and game.ui.funds==lab.cash,"earned purchase from zero")
	hit("tab2")
	await RenderingServer.frame_post_draw
	hit("select2")
	advance(18)
	await shot("store")
	hit("buy2")
	check(lab.tutorial==11 and game.devices[2]!=null,"purchase")
	advance(13)
	check(game.ui.funds>lab.cash and game.ui.funds<lab.cash+14,"animated debit")
	await shot("exit_tip")
	key(KEY_M)
	key(KEY_2)
	key(KEY_TAB)
	check(game.using_pc and game.ui.tab==2,"no keyboard terminal exit or tab switches")
	key(KEY_ESCAPE)
	check(game.using_pc and game.hud.paused,"pause in terminal")
	key(KEY_ESCAPE)
	click(Vector2(702,414),true,2)
	check(lab.tutorial==12 and not game.using_pc,"right click exit")
	advance(58)
	key(KEY_SPACE)
	advance(51)
	await shot("repatch")
	drag(2,4)
	check(lab.tutorial==13,"redirect collector lead")
	advance(36)
	gesture(plug(1,0),point(5))
	advance(35)
	gesture(plug(1,1),point(2))
	advance(43)
	check(lab.stats[0].path==[0,2,1] and lab.tutorial==15,"repatch")
	click(Vector2(720,184))
	advance(60)
	check(lab.tutorial==16 and game.using_pc,"inspect new circuit")
	await RenderingServer.frame_post_draw
	hit("tab1")
	for i in 38:
		if lab.value()+lab.cash>=lab.price(0):break
		advance(60)
	await RenderingServer.frame_post_draw
	hit("sellall")
	hit("tab2")
	await RenderingServer.frame_post_draw
	hit("select0")
	advance(30)
	await shot("upgrade")
	hit("buy0")
	check(lab.tutorial==17 and lab.desk().levels[0]==2,"first upgrade")
	click(Vector2(701,371),true,2)
	advance(60)
	check(lab.tutorial==lab.FREE,"tutorial released")
	game.detect(game.camera.unproject_position(game.devices[0].to_global(Vector3.UP*.256)))
	check(game.tip()==lab.title(0)+lab.tr2("    /    Ур. 2","    /    Lv. 2"),"name and level only")
	await shot("wired")
	click(point(5))
	key(KEY_ESCAPE)
	check(lab.stats[0].on,"cancel")
	gesture(point(5),Vector2(891,661))
	check(not lab.stats[0].on and lab.desk().cords[1].ends[0]==-1,"drop on desk")
	advance(36)
	gesture(plug(1,0),point(5))
	check(lab.stats[0].on,"pick up after drop")
	# Advance only the existing production simulation for the long saving period.
	for tick in 240:
		if lab.value()+lab.cash>=8300:break
		lab.tick(60.)
	click(Vector2(720,183))
	advance(65)
	await RenderingServer.frame_post_draw
	hit("tab1")
	await RenderingServer.frame_post_draw
	hit("sellall")
	check(lab.value()==0 and lab.cash>=8300,"all equipment financed from production")
	hit("tab2")
	advance(19)
	await shot("shop")
	for id in ["buy3","buy4","buy-1","buy-1","buy-1","buy-1","buy-1"]:
		if id.begins_with("buy"):
			hit(id.replace("buy","select"))
			await RenderingServer.frame_post_draw
		hit(id)
		await RenderingServer.frame_post_draw
	advance(19)
	await shot("advanced")
	for id in ["buy5","buy6","buy7","buy-2"]:
		if id.begins_with("buy"):
			hit(id.replace("buy","select"))
			await RenderingServer.frame_post_draw
		hit(id)
		await RenderingServer.frame_post_draw
	check(lab.tutorial==lab.WALK_OUT,"travel lesson on second bench purchase")
	check(lab.desks.size()==2 and game.units[1].size()==8,"physical workbench II")
	click(Vector2(700,350),true,2)
	advance(52)
	key(KEY_D)
	advance(49)
	check(game.walking and game.camera.position.x>1. and game.camera.position.x<3.,"movement")
	await shot("walk")
	advance(95)
	await shot("second")
	check(lab.index==1 and lab.tutorial==lab.WALK_BACK,"arrived and prompted to return")
	check(is_zero_approx(game.room.monitor.rotation.length()) and is_zero_approx(game.room.monitor.position.x) and is_equal_approx(game.room.stand.position.y,.0025),"level monitor centered on stand and mat")
	var stopped=game.camera.transform
	advance(40)
	check(stopped.is_equal_approx(game.camera.transform),"stable camera at rest")
	drag(1,12)
	advance(40)
	drag(13,2)
	advance(40)
	check(lab.stats[1].on and lab.stats[0].on,"parallel generation")
	var counts=[lab.desks[0].count,lab.desks[1].count]
	advance(420)
	check(lab.desks[0].count>counts[0] and lab.desks[1].count>counts[1],"simultaneous output")
	click(game.camera.unproject_position(game.room.monitor.global_position))
	advance(65)
	await shot("second_screen")
	click(Vector2(720,400),true,2)
	advance(58)
	key(KEY_LEFT)
	advance(39)
	var crossing=game.camera.position
	key(KEY_RIGHT)
	advance(1)
	check(crossing.distance_to(game.camera.position)<.09,"no camera jump on direction change")
	advance(140)
	check(lab.index==1 and not game.walking,"reverse course")
	key(KEY_LEFT)
	advance(155)
	check(lab.index==0 and lab.tutorial==lab.DONE,"both walk lessons complete")
	key(KEY_ESCAPE)
	await shot("options")
	game.settings_click("help")
	await shot("controls")
	key(KEY_ESCAPE)
	key(KEY_ESCAPE)
	var d=lab.desk()
	d.levels.fill(4)
	d.cords.clear()
	for i in 7:d.cords.append(lab.cord(i))
	lab.calculate()
	for edge in [[1,12],[13,8],[9,4],[5,6],[7,10],[11,14],[15,2]]:
		check(lab.connect_ports(edge[0],edge[1]),str(edge))
	lab.tidy()
	game.refresh()
	lab.settings.hints=false
	advance(146)
	game.hud.visible=false
	game.ui.switch(0)
	advance(40)
	await shot("preview")
	var target_look=game.look
	game.angle=Vector2(-.29,.024)
	advance(73)
	await shot("sill")
	game.angle=target_look
	advance(77)
	var t=Time.get_ticks_usec()
	var samples=[]
	for i in 180:
		await process_frame
		var now=Time.get_ticks_usec()
		samples.append((now-t)*.001)
		t=now
	samples.sort()
	print("FRAME TIME (ms) median ",samples[90]," p95 ",samples[171]," p99 ",samples[178])
	game.take(0,0)
	# Drive the actual plug with an explicit target, independent of OS cursor focus.
	game.wire_id=-1
	var cable=game.leads[0]
	var travelled=0.
	var old_position=cable.plugs[0].position
	samples.clear()
	t=Time.get_ticks_usec()
	for i in 120:
		cable.goal=Vector3(-1.06*cos(i*.048),.12,.595+.184*sin(i*.097))
		await process_frame
		travelled+=old_position.distance_to(cable.plugs[0].position)
		old_position=cable.plugs[0].position
		var now=Time.get_ticks_usec()
		samples.append((now-t)*.001)
		t=now
	samples.sort()
	game.wire_id=0
	check(travelled>2.,"plug motion during timing")
	print("DRAG (ms) median ",samples[60]," p95 ",samples[114]," p99 ",samples[118])
	game.cancel()
	print("FAILED ",errors)
	game.closing=true
	game.sound.stop_all()
	await create_timer(.13).timeout
	game.queue_free()
	await process_frame
	quit(errors)
