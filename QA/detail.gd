extends SceneTree
var game
var out
func _initialize():
	call_deferred("run")

func capture(label0,eye,aim,fov):
	var camera=game.camera
	camera.fov=fov
	camera.position=eye
	camera.look_at(aim)
	for i in 12:await process_frame
	await RenderingServer.frame_post_draw
	var pic=root.get_texture().get_image()
	print(label0," ",pic.get_size())
	pic.save_png(out+label0+".png")

func run():
	if not "--qa" in OS.get_cmdline_user_args():
		quit(2)
		return
	out=(ProjectSettings.globalize_path("res://../QA") if OS.has_feature("editor") else OS.get_executable_path().get_base_dir().get_base_dir().path_join("QA"))+"/"
	out+=("old_" if "--old" in OS.get_cmdline_user_args() else "new_")
	game=load("res://workshop.tscn").instantiate()
	root.add_child(game)
	for i in 9:await process_frame
	game.set_process(false)
	game.hud.hide()
	game.vignette.hide()
	await capture("shade",Vector3(-.86,.75,.91),Vector3(-1.14,.86,-.29),23.)
	await capture("lamp",Vector3(-.84,1.53,.81),Vector3(-1.21,.86,-.302),24.)
	await capture("arm",Vector3(-1.13,.53,.78),Vector3(-1.53,.426,-.35),37.)
	await capture("loupe",Vector3(2.97,.61,1.13),Vector3(2.681,.373,-.388),33.)
	await capture("joint",Vector3(2.193,.685,.084),Vector3(2.703,.568,-.371),39.)
	game.closing=true
	game.sound.stop_all()
	await create_timer(.13).timeout
	game.queue_free()
	await process_frame
	quit()
