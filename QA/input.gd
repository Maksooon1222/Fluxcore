extends SceneTree
var game
var failures=0
func _initialize():
	call_deferred("run")
func check(test,s):
	if not test:
		failures+=1
		push_error(s)
	else:print("OK ",s)
func click(p,down=true,index=1):
	var e=InputEventMouseButton.new()
	e.position=p
	e.pressed=down
	e.button_index=index
	root.push_input(e,true)
func key(code):
	var e=InputEventKey.new()
	e.keycode=code
	e.pressed=true
	root.push_input(e,true)
func port(i):
	return game.camera.unproject_position(game.socket(i))
func drag(a,c):
	click(a)
	click(c,false)
func run():
	if not "--qa" in OS.get_cmdline_user_args():
		quit(2)
		return
	game=load("res://workshop.tscn").instantiate()
	root.add_child(game)
	for k in 6:await process_frame
	key(KEY_SPACE)
	key(KEY_ENTER)
	for k in 85:game._process(1./60)
	var lab=game.lab
	lab.tutorial=lab.DONE
	lab.total=600
	lab.cash=12000
	for k in [2,3,4,5,6,7,-1,-1,-1,-1,-1]:lab.buy(k)
	lab.tidy()
	game.refresh()
	var wire=game.leads[0]
	var start=wire.wire.duplicate(true)
	var below=0
	var invalid=0
	var clipped=0
	var pairs=0
	var worst=.0
	var biggest=.0
	game.take(0,0)
	for j in 540:
		var dt=[.008333,.016667,.03333][int(j/180)]
		var p=Vector2(720+634*sin(j*.092),567+142*cos(j*.157))
		game.detect(p)
		game.aim_plug(p)
		var prev=wire.pts.duplicate()
		wire.update_wire(dt)
		for i in wire.pts.size():
			var q=wire.pts[i]
			if not q.is_finite():invalid+=1
			if q.y<.00889:below+=1
			biggest=maxf(biggest,prev[i].distance_to(q))
			if i>0:
				worst=maxf(worst,q.distance_to(wire.pts[i-1]))
				for k in 4:
					var v=q.lerp(wire.pts[i-1],k*.25)
					for body in game.devices:
						if not body:continue
						pairs+=1
						if absf(v.x-body.position.x)<.143 and absf(v.z-body.position.z)<.11 and v.y<.132:clipped+=1
	print("cable contacts ",clipped," / ",pairs," max hop ",biggest," max segment ",worst)
	check(invalid+below==0,"finite curve above surface")
	check(clipped==0,"case clearance")
	game.cancel()
	var displaced=0
	var buried=0
	var contexts=0
	for j in 18:
		var inst=game.devices[j%8]
		inst.position.z=[-.29,.268,.0,.18][j%4]
		var first=(j%8)*2+1
		var second=((j+3)%8)*2
		if first==3 or second==0:continue
		wire.wire.ends=[first,second]
		wire.quick_settle()
		for n in 68:wire.update_wire(1./60)
		for a in range(1,wire.N):
			var before=wire.pts[a-1]
			var after=wire.pts[a]
			if before.distance_to(after)>.155:displaced+=1
			for i in 12:
				var p=before.lerp(after,i/12.)
				for unit in game.devices:
					contexts+=1
					if absf(p.x-unit.position.x)<.143 and absf(p.z-unit.position.z)<.11 and p.y<.132:
						buried+=1
						if buried<6:print(j," ",unit.position," ",p," ",before," ",after)
	print("offset contacts ",buried," / ",contexts," overlong bends ",displaced)
	check(buried==0 and displaced==0,"offset stations")
	wire.wire.ends=[-1,-1]
	lab.tidy()
	game.refresh()
	wire=game.leads[0]
	check(wire.wire==start,"revert endpoints")
	drag(port(1),port(2))
	check(lab.stats[0].on,"direct wiring")
	for k in 90:game._process(1./60)
	var last=wire.pts.duplicate()
	for k in 10:game._process(1./60)
	check(last==wire.pts,"sleep stability")
	for i in 3:
		game.settings_click("quality")
		await process_frame
		check(game.lab.settings.quality==i,"quality "+str(i))

	key(KEY_ESCAPE)
	var progress=game.lab.desk().progress
	for k in 5:await process_frame
	check(game.hud.paused and progress==game.lab.desk().progress,"pause")
	click(Vector2(846.5,207))
	click(Vector2(846.5,207),false)
	check(is_equal_approx(game.lab.settings.volume,.5),"slider")
	click(Vector2(1030,104))
	check(not game.hud.paused,"close cross")
	key(KEY_M)
	check(not game.using_pc,"M ignored")
	key(KEY_TAB)
	for i in 58:game._process(1./60)
	var pos=game.monitor_point(Vector2(720,405))
	check(game.using_pc and pos.distance_to(Vector2(800,450))<3.,"monitor raycast")
	key(KEY_2)
	check(game.ui.tab==0,"number keys ignored")
	key(KEY_ESCAPE)
	check(game.hud.paused and game.using_pc,"Esc pauses terminal")
	key(KEY_ESCAPE)
	click(Vector2(640,350),true,2)
	for i in 58:game._process(1./60)
	check(not game.using_pc and game.blend==0.,"back to table")
	var dir=ProjectSettings.globalize_path("res://../QA") if OS.has_feature("editor") else OS.get_executable_path().get_base_dir().get_base_dir().path_join("QA")
	var path=dir.path_join("check.json")
	var backup=load("res://lab.gd").new()
	check(game.lab.save(path) and backup.restore(path) and game.lab.desk().links==backup.desk().links and game.lab.settings==backup.settings,"round trip")
	if game.has_legacy:
		var src=FileAccess.get_file_as_string(game.Lab.LEGACY)
		game.pause_game()
		game.switch_profile()
		for j in 4:await process_frame
		check(game.lab.slot==game.Lab.IMPORT and game.lab.desks.size()<=2 and game.lab.desks.size()==game.lab.stats.size(),"legacy profile")
		check(FileAccess.get_file_as_string(game.Lab.LEGACY)==src,"unchanged old save")
	print("FAILED ",failures)
	game.closing=true
	game.sound.stop_all()
	await create_timer(.14).timeout
	game.queue_free()
	await process_frame
	quit(failures)
