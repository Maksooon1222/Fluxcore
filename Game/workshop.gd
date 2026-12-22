extends Node3D
const Instrument=preload("res://instrument.gd")
const Lead=preload("res://lead.gd")
const Room=preload("res://room.gd")
const Terminal=preload("res://terminal.gd")
const Lab=preload("res://lab.gd")
const DIST=4.15
const SIZES=[Vector2i(1440,810),Vector2i(1280,720),Vector2i(1600,900),Vector2i(1920,1080),Vector2i(2560,1440)]
var b=preload("res://parts.gd").new()
var lab=Lab.new()
var hud=preload("res://hud.gd").new()
var sound=preload("res://sound.gd").new()
var camera=Camera3D.new()
var lens=CameraAttributesPractical.new()
var rooms=[]
var screens=[]
var units=[[],[]]
var cables=[[],[]]
var previews=[]
var room:
	get:return rooms[lab.index]
var ui:
	get:return screens[lab.index]
var devices:
	get:return units[lab.index]
var leads:
	get:return cables[lab.index]
var held=-1
var origin=Vector3.ZERO
var offset=Vector3.ZERO
var target=Vector3.ZERO
var wire_id=-1
var end_id=-1
var before={}
var pressed=Vector2.ZERO
var using_pc=false
var blend=.0
var vignette=ColorRect.new()
var zoom=.0
var angle=Vector2.ZERO
var look=Vector2.ZERO
var over_port=-1
var over_body=-1
var over_wire=-1
var over_end=-1
var over_pc=false
var right_pan=false
var save_elapsed=.0
var quiet=.0
var went_live=false
var test_mode=false
var closing=false
var travel=0.
var destination=0
var walking=false
var has_legacy=false

var mode="intro"
var intro_time=.0
var menu_mix=1.
var stage_time=.0
var has_save=false
var profile="user://flux3.cfg"
var paths=[Lab.FILE,Lab.IMPORT]
var sources=[[Lab.PRIOR],[Lab.PRIOR_IMPORTED,Lab.LEGACY]]
var qa_dir=""
var reset_slots=[false,false]
var persist=true
var modal=""
var slider=""
var stride=.0

func open_slot(index):
	var fresh=Lab.new()
	fresh.slot=paths[index]
	for path in [paths[index]]+([] if reset_slots[index] else sources[index]):
		if fresh.restore(path):return fresh
	return null

func load_profile():
	persist=not test_mode or qa_dir!=""
	if not persist:return
	var previous=false
	if test_mode:
		profile=qa_dir+"/flux3.cfg"
		paths=[qa_dir+"/workshop3.json",qa_dir+"/continuation3.json"]
		sources=[[qa_dir+"/workshop2.json"],[qa_dir+"/continuation2.json",qa_dir+"/workshop.json"]]
	elif FileAccess.file_exists("user://slot2.txt"):
		previous=FileAccess.get_file_as_string("user://slot2.txt")=="old"
	lab.slot=paths[0]
	var cfg=ConfigFile.new()
	cfg.load(profile)
	for i in 2:reset_slots[i]=cfg.get_value("game","reset"+str(i),false)
	var current=int(cfg.get_value("game","import",previous))
	var a=open_slot(current)
	var other=open_slot(1-current)
	has_legacy=a!=null and other!=null
	if a or other:
		lab=a if a else other
		has_save=true
	for k in lab.settings.keys():lab.settings[k]=cfg.get_value("settings",k,lab.settings[k])
	lab.calculate()

func keep_prefs():
	if not persist:return
	var cfg=ConfigFile.new()
	for k in lab.settings:cfg.set_value("settings",k,lab.settings[k])
	cfg.set_value("game","import",lab.slot==paths[1])
	for i in 2:cfg.set_value("game","reset"+str(i),reset_slots[i])
	if cfg.save(profile)!=OK:hud.msg(lab.tr2("Не удалось сохранить настройки","Could not save settings"))

func _ready():
	test_mode="--qa" in OS.get_cmdline_user_args()
	load_profile()
	b.english=lab.settings.language=="en"
	for i in 2:
		var monitor=SubViewport.new()
		monitor.size=Vector2i(3200,1800)
		monitor.disable_3d=true
		monitor.render_target_update_mode=SubViewport.UPDATE_ONCE
		add_child(monitor)
		monitor.canvas_transform=Transform2D().scaled(Vector2.ONE*2.)
		var screen=Terminal.new()
		screen.setup(lab,b,i,previews)
		monitor.add_child(screen)
		screens.append(screen)
		var world=Room.new()
		rooms.append(world)
		add_child(world)
		if i==0:world.setup(b,monitor.get_texture())
		else:
			world.side_lab(b,monitor.get_texture())
			world.position.x=DIST
		var probe=ReflectionProbe.new()
		probe.size=Vector3(3.96,2.4,3.8)
		probe.position=Vector3(0,.71,0)
		probe.intensity=.58
		probe.interior=true
		probe.box_projection=true
		probe.max_distance=5.
		world.add_child(probe)
		world.set_meta("probe",probe)
	add_child(camera)
	camera.near=.023
	camera.far=16.
	camera.fov=34.5
	camera.current=true
	camera.attributes=lens
	lens.dof_blur_far_distance=4.015
	lens.dof_blur_far_transition=2.1
	lens.dof_blur_amount=.034
	add_child(sound)
	sound.setup()
	vignette.mouse_filter=Control.MOUSE_FILTER_IGNORE
	vignette.size=Vector2(1440,810)
	vignette.material=ShaderMaterial.new()
	vignette.material.shader=preload("res://lens.gdshader")
	add_child(vignette)
	hud.setup(self)
	add_child(hud)
	refresh_all()
	adjust(true)
	move_camera(0.)
	get_window().min_size=Vector2i(960,540)
	get_tree().auto_accept_quit=false
	if DisplayServer.get_name()!="headless":build_catalog()
	sound.fx("intro")

func build_catalog():
	# Share the baked, mipmapped studio plates across both terminals.
	previews.clear()
	for i in 15:
		var suffix="_"+lab.settings.language if i<8 or i==9 else ""
		previews.append(load("res://catalog/"+str(i)+suffix+".png"))
	for s in screens:s.repaint()

func adjust(window=false):
	var s=lab.settings
	sound.apply(s)
	rooms[0].env.ssao_enabled=s.quality>0
	rooms[0].env.glow_enabled=s.quality>0
	rooms[0].env.volumetric_fog_enabled=s.quality==2
	for world in rooms:
		world.fill.shadow_enabled=s.quality>1
		world.get_meta("probe").visible=s.quality>0
	lens.dof_blur_far_enabled=s.quality>1
	RenderingServer.positional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_ULTRA if s.quality==2 else RenderingServer.SHADOW_QUALITY_SOFT_LOW)
	get_viewport().positional_shadow_atlas_size=[2048,4096,8192][s.quality]
	get_viewport().msaa_3d=[Viewport.MSAA_2X,Viewport.MSAA_4X,Viewport.MSAA_4X][s.quality]
	get_viewport().scaling_3d_scale=[.88,1.,1.22 if get_window().size.x<=2050 else 1.05][s.quality]
	Engine.max_fps=120 if s.quality>0 else 60
	if not window or test_mode:return
	if s.full:
		get_window().mode=Window.MODE_FULLSCREEN
	else:
		get_window().mode=Window.MODE_WINDOWED
		var area=DisplayServer.screen_get_usable_rect()
		var res=SIZES[s.resolution]
		var w=mini(res.x,mini(area.size.x,int((area.size.y-50)*16./9.)))
		get_window().size=Vector2i(w,roundi(w*9./16))
		get_window().position=area.position+(area.size-get_window().size)/2


func refresh_all():
	destination=lab.index
	travel=float(lab.index)
	for i in 2:refresh(i)

func refresh(which=-1):
	if which<0:which=lab.index
	var previous=lab.index
	for item in units[which]+cables[which]:
		if item:
			item.visible=false
			item.queue_free()
	units[which]=[]
	cables[which]=[]
	if which<lab.desks.size():
		lab.index=which
		for i in lab.NAMES.size():
			if lab.desk().levels[i]==0:
				devices.append(null)
				continue
			var unit=Instrument.new()
			room.add_child(unit)
			unit.make(b,i,lab)
			unit.scale=Vector3.ONE*.824
			devices.append(unit)
		for i in lab.desk().cords.size():
			var cable=Lead.new()
			room.add_child(cable)
			cable.setup(b,lab.desk().cords[i],i,devices)
			leads.append(cable)
			cable.under=leads
			for e in 2:
				if cable.wire.ends[e]<0 and not free_place(cable.rest(e),i,e):put_down(i,e,cable.rest(e))
			cable.update_wire(.016)
	lab.index=previous
	update_power()

func update_power():
	for j in lab.desks.size():
		var s=lab.stats[j]
		for inst in units[j]:
			if inst:inst.set_active(s.on and inst.id in s.path)
		for w in cables[j]:
			var e=w.wire.ends
			w.speed=0.
			if not -1 in e and s.on and e[0]>>1 in s.path:
				w.speed=clampf(s.rate*.6,.53,1.4)
				w.flow=1. if e[0]%2 else -1.
	sound.active=mode=="game" and lab.stats[lab.index].on
	if sound.active and not went_live and lab.tutorial>=Lab.FREE:
		hud.msg(lab.tr2("Цепь замкнута","Circuit connected"))
	went_live=sound.active
	for s in screens:s.repaint()

func socket(port):
	return devices[port>>1].sockets[port].global_position

func project(pos,y):
	var ray=camera.project_ray_normal(pos)
	return room.to_local(camera.global_position+ray*((y-camera.position.y)/minf(ray.y,-.025)))

func monitor_point(pos):
	var t=room.monitor.global_transform.affine_inverse()
	var o=t*camera.global_position
	var ray=t.basis*camera.project_ray_normal(pos)
	var v=o-ray*(o.z/ray.z)
	return Vector2((v.x/room.W+.5)*1600,(.5-v.y/room.H)*900)

func compatible(k):
	if wire_id<0:return false
	var guide=lab.guided_port()
	if guide and k!=guide[2]:return false
	return lab.valid(leads[wire_id].wire.ends[1-end_id],k)

func detect(pos):
	over_port=-1
	over_body=-1
	over_wire=-1
	over_end=-1
	over_pc=false
	var best=38. if wire_id>=0 else 21.
	var dir=camera.project_ray_normal(pos)
	var dist=100.
	for inst in devices:
		if not inst:continue
		for k in inst.sockets.keys():
			var d=camera.unproject_position(socket(k)).distance_to(pos)
			if d<best and (wire_id<0 or compatible(k)):
				best=d
				over_port=k
		var bottom=inst.global_position+Vector3(-.145,0,-.111)
		var hit=AABB(bottom,Vector3(.29,.145,.226)).intersects_ray(camera.position,dir)
		if hit==null:
			var width=.208 if inst.id!=1 else .166
			hit=AABB(inst.global_position+Vector3(-width/2.,.125,-width/2.),Vector3(width,[.28,.28,.112,.197,.18,.224,.165,.161][inst.id],width)).intersects_ray(camera.position,dir)
		if hit!=null and hit.distance_to(camera.position)<dist:
			dist=hit.distance_to(camera.position)
			over_body=inst.id
	if wire_id<0:
		best=23.
		for w in leads:
			for e in 2:
				var p=w.plugs[e]
				for dz in [-.023,.023,.057]:
					var d=pos.distance_to(camera.unproject_position(p.to_global(Vector3.BACK*dz)))
					if d<best:
						best=d
						over_wire=w.idx
						over_end=e
		if over_wire<0 and over_port>=0:
			var ref=lab.attached(over_port)
			if ref:
				over_wire=ref[0]
				over_end=ref[1]
		if over_wire<0 and over_port<0:
			best=11.
			for w in leads:
				for j in w.pts.size():
					var d=pos.distance_to(camera.unproject_position(room.to_global(w.pts[j])))
					if d<best:
						best=d
						over_wire=w.idx
						over_end=int(j>=w.N/2)
	over_pc=Rect2(-27,-28,1654,967).has_point(monitor_point(pos)) and over_body==-1

func walk(to):
	if lab.desks.size()<2 or lab.tutorial<Lab.FREE or using_pc or blend>.04 or hud.paused:return
	if destination==to:return
	cancel()
	destination=to
	walking=true
	angle=Vector2.ZERO
	zoom=0.
	sound.fx("zoom")

func move_camera(dt):
	if walking:
		# Brake before changing direction. The envelope vanishes at both desks.
		var old=travel
		stride=move_toward(stride,.64 if destination else -.64,dt*4.8)
		travel=clampf(travel+stride*dt,.0,1.)
		if int(travel*5.+.5)!=int(old*5.+.5):sound.fx("step")
		if is_equal_approx(travel,float(destination)):
			stride=.0
			lab.index=destination
			walking=false
			update_power()
			save_game()
			hud.msg(lab.bench(destination))
			if destination==1:step(Lab.WALK_OUT)
			else:step(Lab.WALK_BACK)
	var fraction=smoothstep(.0,1.,travel)
	var gait=sin(fraction*PI)
	blend=move_toward(blend,1. if using_pc else 0.,dt*1.38)
	var k=smoothstep(.0,1.,blend)
	look=look.lerp(angle,1.-exp(-dt*11.))
	var home=Vector3(0,1.35,2.94)
	var center=Vector3(0,.34,.0)
	var rot=Basis(Vector3.UP,look.x)*Basis(Vector3.RIGHT,look.y)
	var pos=center+rot*(home-center)+Vector3(DIST*fraction,gait*(.072+.007*sin(fraction*TAU*4.)),gait*.42)
	var rest=Basis(Vector3.UP,-.128*sin(fraction*TAU))*rot*Basis(Vector3.RIGHT,deg_to_rad(-19.)-.019*gait)
	var goal=room.monitor.global_transform
	var z=room.H*.499/tan(deg_to_rad(34.5/2.))
	var end=goal.origin+goal.basis.z*z
	camera.position=pos.lerp(end,k)+Vector3.UP*sin(PI*k)*.047
	camera.basis=rest.slerp(goal.basis,k)
	camera.fov=lerpf(lerpf(camera.fov,34.5-zoom+gait*1.6,1.-exp(-dt*9.)),34.5,k)
	ui.zoomed=blend>.95
	ui.set_approach(blend,using_pc)
	var m=smoothstep(.0,1.,menu_mix)
	if m>0.:
		var focus=Vector3(DIST*fraction,.43,.04)
		var eye=focus+Vector3(-.69+.135*sin(stage_time*.18),.71+.035*sin(stage_time*.22),2.56+.07*cos(stage_time*.23))
		camera.position=camera.position.lerp(eye,m)
		camera.basis=camera.basis.slerp(Basis.looking_at(focus-eye),m)
		camera.fov=lerpf(camera.fov,40.,m)
	vignette.material.set_shader_parameter("strength",1.-k)
	vignette.material.set_shader_parameter("defocus",m)

func stage(dt,pos):
	var d=minf(dt,.06)
	stage_time+=d
	room.key.light_energy=[1.94,2.3][lab.index]*(1.+menu_mix*(.034*sin(stage_time*2.13)+.021*sin(stage_time*4.77)))
	if mode=="intro":
		intro_time+=d
		if intro_time>=3.65:mode="main"
	elif mode=="enter" or mode=="return":
		menu_mix=move_toward(menu_mix,.0 if mode=="enter" else 1.,d*.89)
		if menu_mix==0.:
			mode="game"
			sound.active=lab.stats[lab.index].on
			went_live=sound.active
		elif menu_mix==1.:mode="main"
	for inst in devices:
		if inst:inst.animate(d,lab.desk().progress)
	ui.animate(d)
	move_camera(d)
	hud.tick(d,pos)
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if mode=="main" and hud.hover!="" else Input.CURSOR_ARROW)

func pc(on):
	if walking:return
	if on and (lab.tutorial<7 or lab.tutorial in [12,13,14]):
		hud.msg(lab.tr2("Завершите шаг или пропустите обучение в меню паузы","Finish this step or skip the tutorial in the pause menu"))
		return
	cancel()
	using_pc=on
	ui.hover=""
	if on and lab.tutorial in [7,8]:ui.tab=0
	if on and lab.tutorial==9:ui.tab=1
	if on and lab.tutorial in [10,16]:ui.switch(1 if lab.value()>0 and lab.cash<lab.price(2 if lab.tutorial==10 else 0) else 0)
	if on and lab.tutorial in [11,17]:ui.switch(2)
	ui.repaint()
	sound.fx("zoom")
	if not on:
		if lab.tutorial in [11,17]:step(lab.tutorial)
		ui.switch(0)
		save_game()

func step(n):
	if lab.tutorial!=n:return
	lab.tutorial+=1
	hud.queue_redraw()
	ui.repaint()
	sound.fx("sale" if n in [17,20] else "ui")
	if n==17:hud.msg(lab.tr2("Контур настроен","Circuit ready"))
	if n==20:hud.msg(lab.tr2("Обучение пройдено","Tutorial complete"))
	if wire_id<0 and held<0:save_game()

func _process(dt):
	if closing:return
	var pos=get_viewport().get_mouse_position()
	if mode!="game":
		stage(dt,pos)
		return
	if hud.paused:
		hud.tick(dt,pos)
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if hud.hover!="" else Input.CURSOR_ARROW)
		return
	move_camera(dt)
	if using_pc:
		ui.motion(monitor_point(pos) if blend>.975 else Vector2(-1,-1))
		if blend>=.999:
			step(7)
			step(15)
	elif blend<.1 and not walking:detect(pos)
	if held>=0:
		aim_device(pos)
		devices[held].position=devices[held].position.lerp(target,1.-exp(-dt*28.))
		for w in leads:w.quick_settle()
	if wire_id>=0:aim_plug(pos)
	var hit=lab.tick(dt)
	if hit>=0:
		devices[1].pulse=1.
		sound.fx("rare" if hit>=2 else "item")
		if hit>=2 or lab.total==1:hud.msg("+1    "+lab.resource(hit)+"    •    "+lab.rarity(hit))
		step(6)
	for i in lab.desks.size():
		if not walking and i!=lab.index:continue
		for inst in units[i]:
			if not inst:continue
			inst.animate(dt,lab.desks[i].progress)
			for k in inst.rims.keys():
				var power=1.
				if wire_id>=0:power=(2.0+.71*sin(Time.get_ticks_msec()*.008) if compatible(k) else .075)
				if k==over_port and not using_pc:power=3.
				inst.rims[k].emission_energy_multiplier=power
		for w in cables[i]:w.update_wire(dt)
	quiet+=dt
	for s in screens:
		s.animate(dt)
		if lab.changed and quiet>.1:s.repaint()
	if lab.changed and quiet>.1:
		lab.changed=false
		quiet=0.
	hud.tick(dt,pos)
	var cursor=Input.CURSOR_ARROW
	if using_pc:
		if ui.hover!="":cursor=Input.CURSOR_POINTING_HAND
	elif walking:cursor=Input.CURSOR_ARROW
	elif held>=0:cursor=Input.CURSOR_DRAG
	elif over_port>=0 or over_wire>=0 or over_body>=0 or over_pc or hud.hover!="":cursor=Input.CURSOR_POINTING_HAND
	elif wire_id>=0:cursor=Input.CURSOR_CROSS
	Input.set_default_cursor_shape(cursor)
	save_elapsed+=dt
	if save_elapsed>=12. and wire_id<0 and held<0:save_game()

func aim_device(pos):
	var q=project(pos,.094)+offset
	q.x=clampf(q.x,-1.15,1.15)
	q.z=clampf(q.z,-.32,.36)
	q.y=0.
	if clear_at(q,held):
		target=q
	else:
		var slide=Vector3(target.x,0,q.z)
		if clear_at(slide,held):target=slide
		slide=Vector3(q.x,0,target.z)
		if clear_at(slide,held):target=slide

func clear_at(pos,skip):
	for inst in devices:
		if not inst or inst.id==skip:continue
		var v=pos-inst.position
		if absf(v.x)<.305 and absf(v.z)<.423:return false
	return true


func tip():
	if walking or lab.tutorial<Lab.FREE or not lab.settings.hints:return ""
	if held>=0 or wire_id>=0:return ""
	if over_wire>=0:return lab.title(-1)
	var unit=(over_port>>1) if over_port>=0 else over_body
	if unit>=0:return lab.title(unit)+lab.tr2("    /    Ур. %d","    /    Lv. %d")%lab.desk().levels[unit]
	if over_pc:return lab.tr2("Монитор","Terminal")
	return ""

func release_body(undo=false):
	if held<0:return
	var o=devices[held]
	o.position=origin if undo else target
	lab.desk().pos[held]=[o.position.x,o.position.z]
	var tween=o.create_tween()
	tween.tween_property(o.root,"position:y",.0,.22).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	sound.fx("drop")
	for w in leads:
		for e in 2:
			if w.wire.ends[e]<0 and not free_place(w.rest(e),w.idx,e):put_down(w.idx,e,w.rest(e))
		w.quick_settle()
	held=-1
	if o.id==0 and o.position.distance_to(origin)>.046:step(1)

func free_place(p,id,e):
	if absf(p.x)>1.24 or p.z<-.305 or p.z>.936:return false
	for o in devices:
		if not o:continue
		var d=p-o.position
		if absf(d.x)<.24 and d.z<.171:return false
	for w in leads:
		for k in 2:
			if w.wire.ends[k]!=-1 or (id==w.idx and k==e):continue
			var d=p-w.rest(k)
			if absf(d.x)<.175 and absf(d.z)<.068:return false
	return true

func put_down(id,e,pos):
	var v=Vector3(clampf(pos.x,-1.23,1.23),.023,clampf(pos.z,-.29,.92))
	if not free_place(v,id,e):
		var cost=100.
		for j in 17:
			for i in 14:
				var p=Vector3(-1.205+.185*i,.023,-.28+.075*j)
				var d=p.distance_squared_to(v)
				if d<cost and free_place(p,id,e):
					cost=d
					pos=p
		v=pos
	leads[id].wire.feet[e]=[v.x,v.z]
	leads[id].quick_settle()

func drop_wire():
	if wire_id>=0:
		var w=leads[wire_id]
		w.lift=-1
		w.magnet=-1
		w.quick_settle()
	wire_id=-1
	end_id=-1
	before={}

func cancel():
	release_body(true)
	if wire_id>=0:
		var w=leads[wire_id]
		w.wire.ends=before.ends
		w.wire.feet=before.feet
		drop_wire()
		lab.calculate()
		update_power()
	right_pan=false

func take(i,e):
	wire_id=i
	end_id=e
	var w=leads[i]
	before=w.wire.duplicate(true)
	w.lift=e
	w.goal=w.plugs[e].position
	w.quick_settle()
	if w.wire.ends[e]>=0:
		lab.unplug(i,e)
		update_power()
		sound.fx("pull")
	else:sound.fx("lift")

func aim_plug(pos):
	var w=leads[wire_id]
	var v=project(pos,.115)
	v.x=clampf(v.x,-1.31,1.31)
	v.z=clampf(v.z,-.37,.98)
	w.magnet=over_port
	if over_port>=0:
		var near=room.to_local(socket(over_port))
		var d=pos.distance_to(camera.unproject_position(socket(over_port)))
		v=v.lerp(near+Vector3.BACK*.015,1.-smoothstep(14.,42.,d))
	else:
		for inst in devices:
			if inst:
				var xdiff=absf(v.x-inst.position.x)
				v.z=maxf(v.z,inst.position.z+.174-.94*smoothstep(.22,.62,xdiff))
	w.goal=v

func patch_to(pos):
	var w=leads[wire_id]
	var k=-1 if lab.tutorial==3 else over_port
	var was=before.ends[end_id]
	if k>=0 and lab.insert(wire_id,end_id,k):
		w.flash[end_id]=1.
		sound.fx("plug")
	else:
		put_down(wire_id,end_id,project(pos,.023))
		sound.fx("drop")
	drop_wire()
	update_power()
	if was==1 and k!=1:step(3)
	elif k==1 and lab.tutorial==2:step(2)
	elif k==1 and lab.tutorial==4:step(4)
	elif lab.tutorial in [12,13,14] and k==lab.guided_port()[2]:step(lab.tutorial)
	elif lab.stats[lab.index].on:step(5)
	save_game()

func press(pos):
	detect(pos)
	pressed=pos
	if wire_id>=0:
		if lab.guided_port() and over_port!=lab.guided_port()[2]:
			cancel()
			return
		patch_to(pos)
		return
	var t=lab.tutorial
	if t==0:return
	if t==1 and (over_body!=0 or over_wire>=0):return
	var guide=lab.guided_port()
	if guide and (over_wire!=guide[0] or over_end!=guide[1]):return
	if t==3 and (over_wire!=0 or over_end!=0):return
	if t in [6,7,8,9,10,11,15,16,17]:
		if over_pc:pc(true)
		return
	if over_wire>=0:take(over_wire,over_end)
	elif over_port>=0 and t>=Lab.FREE:
		for w in leads:
			if w.wire.ends==[-1,-1]:
				take(w.idx,1)
				lab.insert(w.idx,0,over_port)
				w.goal=room.to_local(socket(over_port))
				return
		hud.msg(lab.tr2("Выберите свободный конец кабеля на столе","Pick up a free plug on the desk"))
	elif over_body>=0:
		held=over_body
		var o=devices[held]
		origin=o.position
		target=origin
		offset=origin-project(pos,.094)
		o.create_tween().tween_property(o.root,"position:y",.059,.11).set_trans(Tween.TRANS_SINE)
		sound.fx("lift")
	elif over_pc:pc(true)

func release(pos):
	if held>=0:
		aim_device(pos)
		release_body()
		save_game()
	elif wire_id>=0 and pos.distance_to(pressed)>6.:
		detect(pos)
		if lab.guided_port() and over_port!=lab.guided_port()[2]:
			cancel()
			return
		patch_to(pos)

func command(action):
	if action=="":return
	var t=lab.tutorial
	if t<Lab.FREE:
		var allowed=t in [8,9,10,16] and action.begins_with("tab")
		allowed=allowed or (t in [9,10,16] and action.begins_with("sell"))
		allowed=allowed or (t in [10,16] and action.begins_with("select"))
		allowed=allowed or (t==10 and action=="buy2") or (t==16 and action=="buy0")
		if not allowed:return
	ui.touch(action)
	sound.fx("ui")
	if action.begins_with("tab"):
		ui.switch(int(action.right(1)))
		if ui.tab==1:step(8)
	elif action.begins_with("sell"):
		var amount=lab.sell(-1 if action=="sellall" else int(action.right(1)))
		if amount>0:
			ui.message(lab.tr2("Продано    +","Sold    +")+lab.money(amount))
			sound.fx("sale")
			step(9)
			save_game()
		else:ui.message(lab.tr2("Склад пуст","Storage empty"))
	elif action.begins_with("select"):
		ui.select(int(action.trim_prefix("select")))
	elif action.begins_with("buy"):
		var i=int(action.trim_prefix("buy"))
		var cost=lab.price(i)
		var msg=lab.blocked(i)
		if lab.buy(i):
			refresh(1 if i==-2 else lab.index)
			ui.message(lab.tr2("Готово   −","Purchased   −")+lab.money(cost))
			sound.fx("sale")
			if i==2:step(10)
			elif i==0:step(16)
			elif i==-2:step(Lab.FREE)
			save_game()
		elif msg!="":ui.message(msg)
	ui.repaint()

func bind_lab(next):
	using_pc=false
	blend=.0
	went_live=false
	save_elapsed=.0
	next.settings=lab.settings.duplicate()
	lab=next
	over_body=-1
	over_port=-1
	over_wire=-1
	over_end=-1
	over_pc=false
	lab.calculate()
	hud.lab=lab
	for s in screens:
		s.lab=lab
		s.reset_balance()
		s.select(0)
		s.switch(0)
	walking=false
	stride=.0
	zoom=.0
	angle=Vector2.ZERO
	look=angle
	refresh_all()
	move_camera(.0)

func enter_game(fresh):
	if test_mode and persist and lab.slot.get_base_dir()!=qa_dir:return
	if fresh:
		var next=Lab.new()
		next.slot=lab.slot
		next.settings=lab.settings.duplicate()
		if persist and not next.replace_progress():
			hud.msg(lab.tr2("Не удалось записать игру","Could not save game"))
			return
		if persist:reset_slots[paths.find(next.slot)]=true
		bind_lab(next)
		has_save=true
	modal=""
	hud.ttl=.0
	hud.reset()
	mode="enter"
	sound.fx("zoom")
	keep_prefs()

func switch_profile():
	if not save_game():return
	var fresh=open_slot(1-paths.find(lab.slot))
	if not fresh:return
	bind_lab(fresh)
	keep_prefs()
	if hud.paused:pause_game()
	else:hud.reset()

func pause_game():
	cancel()
	hud.paused=not hud.paused
	hud.tutorial=false
	hud.reset()
	sound.active=not hud.paused and lab.stats[lab.index].on
	ui.hover=""
	save_game()

func slide_volume(x):
	if slider=="":return
	lab.settings[slider]=clampf((x-hud.TRACK_X)/hud.TRACK_W,0.,1.)
	sound.apply(lab.settings)
	hud.queue_redraw()

func finish_slider():
	if slider!="":
		slider=""
		keep_prefs()

func settings_click(action):
	if action=="":return
	var s=lab.settings
	sound.fx("ui")
	match action:
		"pause","resume":pause_game()
		"slot":switch_profile()
		"start":
			if has_save:
				hud.reset()
				modal="confirm"
			else:enter_game(true)
		"confirm":enter_game(true)
		"continue":
			if has_save:enter_game(false)
		"settings":
			hud.reset()
			modal="settings"
		"close","dismiss":
			modal=""
			hud.tutorial=false
			hud.reset()
		"main":
			if not save_game():return
			hud.paused=false
			hud.tutorial=false
			hud.ttl=.0
			hud.reset()
			mode="return"
			using_pc=false
			walking=false
			stride=.0
			travel=float(lab.index)
			destination=lab.index
			angle=Vector2.ZERO
			zoom=.0
			for s0 in screens:s0.switch(0)
		"skip":
			lab.tutorial=Lab.DONE
			pause_game()
		"help":
			hud.tutorial=not hud.tutorial
			hud.reset()
		"quit":exit_game()
		"ru","en":
			s.language=action
			b.localize(get_tree(),action=="en")
			if DisplayServer.get_name()!="headless":build_catalog()
			lab.calculate()
			hud.ttl=.0
			for screen in screens:
				screen.ttl=.0
				screen.repaint()
		"quality":s.quality=(s.quality+1)%3
		"full":s.full=not s.full
		"hints":s.hints=not s.hints
		"resolution":
			s.resolution=(s.resolution+1)%SIZES.size()
			s.full=false
		_:return
	if action in ["ru","en","quality","full","hints","resolution"]:
		if action in ["quality","full","resolution"]:adjust(action!="quality")
		keep_prefs()
	hud.queue_redraw()

func _input(e):
	if not is_node_ready() or closing:return
	var key=e is InputEventKey and e.pressed and not e.echo
	var mouse=e is InputEventMouseButton
	if mode=="intro":
		if (key and e.keycode in [KEY_ESCAPE,KEY_ENTER,KEY_SPACE]) or (mouse and e.pressed and e.button_index==1):
			intro_time=3.65
			mode="main"
			hud.reset()
		return
	if mode in ["enter","return"]:return
	if key and e.keycode==KEY_F11:
		settings_click("full")
		return
	if hud.paused or mode=="main":
		if key:hud.held_key=""
		if key and e.keycode==KEY_ESCAPE:
			finish_slider()
			if hud.tutorial:settings_click("help")
			elif hud.paused:settings_click("resume")
			elif modal!="":settings_click("close")
		elif key and e.keycode==KEY_ENTER and mode=="main" and modal=="":
			settings_click("continue" if has_save else "start")
		elif e is InputEventMouseMotion and slider!="":slide_volume(e.position.x)
		elif mouse and e.button_index==1:
			var a=hud.over(e.position)
			if e.pressed:
				if a in ["volume","rain"]:
					slider=a
					slide_volume(e.position.x)
				elif a in ["continue","start","settings","quit","confirm","main","help","skip","close"]:
					hud.held_key=a
					hud.pressure[a]=.42
				else:
					hud.touch(a)
					settings_click(a)
			else:
				finish_slider()
				var captured=hud.held_key
				hud.held_key=""
				if captured!="" and a==captured:
					hud.touch(a)
					settings_click(a)
		return
	if key:
		if e.keycode==KEY_ESCAPE:
			if wire_id>=0 or held>=0:cancel()
			else:pause_game()
			return
		var code=e.physical_keycode if e.physical_keycode else e.keycode
		if code in [KEY_A,KEY_S,KEY_LEFT,KEY_DOWN]:walk(0)
		if code in [KEY_D,KEY_W,KEY_RIGHT,KEY_UP]:walk(1)
		if code==KEY_TAB and not using_pc:pc(true)
		if code==KEY_SPACE and not using_pc:
			angle=Vector2.ZERO
			zoom=0.
	if walking and not hud.paused:return
	if e is InputEventMouseMotion and right_pan and not hud.paused and not using_pc:
		angle.x=clampf(angle.x-e.relative.x*.002,-.31,.31)
		angle.y=clampf(angle.y-e.relative.y*.002,-.31,.06)
		if angle.length()>.026:step(0)
	if not e is InputEventMouseButton:return
	var pos=e.position
	if using_pc:
		if e.pressed and e.button_index==2:pc(false)
		elif e.pressed and e.button_index==1 and blend>.975:command(ui.over(monitor_point(pos)))
		elif e.pressed and e.button_index in [4,5] and ui.tab==2 and (lab.tutorial>=Lab.FREE or lab.tutorial in [10,16]):
			var j=ui.CATALOG.find(ui.selected)
			ui.select(ui.CATALOG[clampi(j+(-1 if e.button_index==4 else 1),0,9)])
		return
	if blend>.09:return
	match e.button_index:
		MOUSE_BUTTON_LEFT:
			if e.pressed:
				if hud.over(pos)=="pause":pause_game()
				else:press(pos)
			else:release(pos)
		MOUSE_BUTTON_RIGHT:
			if e.pressed:
				if held>=0 or wire_id>=0:
					cancel()
					return
				detect(pos)
				if over_wire>=0 and leads[over_wire].wire.ends[over_end]>=0 and (lab.tutorial==3 or lab.tutorial>=Lab.FREE):
					var k=leads[over_wire].wire.ends[over_end]
					lab.unplug(over_wire,over_end)
					var preferred=lab.cord(over_wire).feet[over_end]
					put_down(over_wire,over_end,Vector3(preferred[0],.023,preferred[1]))
					update_power()
					sound.fx("pull")
					if k==1:step(3)
					save_game()
					return
			right_pan=e.pressed
		MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN:
			if e.pressed:
				zoom=clampf(zoom+(1.6 if e.button_index==4 else -1.6),-3.,3. if lab.tutorial<Lab.FREE else 10.)
				step(0)
		MOUSE_BUTTON_MIDDLE:
			angle=Vector2.ZERO
			zoom=.0

func save_game():
	save_elapsed=0.
	if mode!="game":return true
	if not persist:return true
	if wire_id>=0 or held>=0:return false
	if test_mode and lab.slot.get_base_dir()!=qa_dir:return false
	var ok=lab.save()
	if not ok:
		hud.msg(lab.tr2("Ошибка записи сохранения","Could not save the game"))
		ui.message(lab.tr2("Ошибка записи сохранения","Could not save the game"))
	return ok

func exit_game():
	if closing:return
	finish_slider()
	cancel()
	save_game()
	closing=true
	sound.stop_all()
	await get_tree().create_timer(.12).timeout
	get_tree().quit()

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST:exit_game()
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready() and not test_mode:
		hud.held_key=""
		finish_slider()
		cancel()
		save_game()
