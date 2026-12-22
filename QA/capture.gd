extends SceneTree
func _initialize():
	call_deferred("run")
func run():
	if not "--qa" in OS.get_cmdline_user_args():
		quit(2)
		return
	var game=load("res://workshop.tscn").instantiate()
	root.add_child(game)
	for i in 6:await process_frame
	for i in 238:game._process(1./60.)
	game.enter_game(true)
	for i in 90:game._process(1./60.)
	for i in 8:await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../QA/room.png"))
	quit()
