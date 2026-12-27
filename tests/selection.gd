# SPDX-License-Identifier: MPL-2.0
extends SceneTree
const Stage=preload("res://game/Main.tscn")
func _initialize():call_deferred("run")
func run():
	var first=Stage.instantiate()
	root.add_child(first)
	current_scene=first
	var expected=[186,211,176,180,280]
	for k in [1,2,3,4,5,1]:
		var old=current_scene
		old.action("select%d"%k)
		for wait in 4:await process_frame
		var g=current_scene
		if not g or g.number!=k or not g.mobile or g.total!=expected[k-1] or g.music.stream==null or absf(g.music.stream.get_length()-g.duration)>.02:
			push_error("Failed to load game %d"%k)
			quit(1)
			return
		g.set_process(false)
		g.diagnostic=true
		for j in 9:
			g.action("practice")
			g.action("act%d"%j)
			if g.training!=j or int(g.notes[g.begin].act)!=j+1 or g.kernel.next()!=g.begin:
				push_error("Failed to enter game %d practice %d"%[k,j+1])
				quit(1)
				return
			g.go_menu()
		print("Selected ",k," ",g.details.name," with 9 practice points")
	quit()
