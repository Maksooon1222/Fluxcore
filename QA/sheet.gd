extends SceneTree
func _initialize():
	var canvas=Image.create(1600,960,false,Image.FORMAT_RGBA8)
	canvas.fill(Color("1d1411"))
	for i in 15:
		var img=Image.load_from_file("res://catalog/"+str(i)+("_ru" if i<8 or i==9 else "")+".png")
		if not img:continue
		img.convert(Image.FORMAT_RGBA8)
		var s=img.get_size()
		var z=289./maxi(s.x,s.y)
		img.resize(roundi(s.x*z),roundi(s.y*z),Image.INTERPOLATE_LANCZOS)
		canvas.blend_rect(img,Rect2i(Vector2i.ZERO,img.get_size()),Vector2i(i%5*320+160,floori(i/5.)*320+160)-img.get_size()/2)
	canvas.save_png(ProjectSettings.globalize_path("res://../QA/catalog.png"))
	quit()
