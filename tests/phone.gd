# SPDX-License-Identifier: MPL-2.0
extends SceneTree
const Stage=preload("res://game/Main.tscn")
const Replay=preload("res://game/touch_replay.gd")
func _initialize():call_deferred("run")
func run():
	var game=Stage.instantiate()
	root.add_child(game)
	game.set_process(false)
	game.diagnostic=true
	game.replay=Replay.new()
	game.reduced=false
	game.start(false)
	if not game.mobile or game.canvas!=Vector2i(2400,1080):
		push_error("Use -- --phone")
		quit(1)
		return
	game._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	if game.mode!=game.PLAY:
		push_error("Capture must keep running when the preview is in the background.")
		quit(1)
		return
	var failures:=0
	DirAccess.make_dir_recursive_absolute("res://checks")
	var trace:=FileAccess.open("res://checks/phone-contacts.csv",FileAccess.WRITE)
	trace.store_line("frame,move,x,y")
	for f in 7681:
		game.t=float(f)/60.
		game.replay.feed(game,game.t)
		for contact in game.replay.recent:
			if contact.start!=game.t and (contact.points.size()==1 or game.t>contact.end):continue
			var at:Vector2=game.to_screen(contact.points[-1])
			trace.store_line("%d,%d,%.3f,%.3f"%[f,contact.index+1,at.x,at.y])
		for ev in game.kernel.advance(game.t):
			if ev.grade!=0:failures+=1
			game.hit(ev)
		game.refresh()
		if f%600==0:print("Frame ",f," / ",game.kernel.next())
	trace.close()
	game.replay.report(game)
	print("Touch grades ",game.stats," score ",game.score())
	quit(int(failures>0 or game.score()!=1000000))
