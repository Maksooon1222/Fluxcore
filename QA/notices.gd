extends SceneTree
func _initialize():
	var path=ProjectSettings.globalize_path("res://../Release/Godot - Licenses.txt")
	var f=FileAccess.open(path,FileAccess.WRITE)
	f.store_line("Godot Engine "+Engine.get_version_info().string)
	f.store_line(Engine.get_license_text())
	for c in Engine.get_copyright_info():
		f.store_line("\n"+c.name)
		for p in c.parts:
			for s in p.copyright:f.store_line("Copyright "+s)
			f.store_line(p.license)
	var notices=Engine.get_license_info()
	for key in notices:
		f.store_line("\n"+key+"\n"+notices[key])
	f.close()
	quit()

