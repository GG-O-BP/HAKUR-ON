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
	var samples:={}
	var points_checked:=0
	var flight_checks:=0
	var closest_edge:=9999.
	DirAccess.make_dir_recursive_absolute("res://checks")
	var trace:=FileAccess.open("res://checks/phone-%d.csv"%game.number,FileAccess.WRITE)
	trace.store_line("frame,move,x,y")
	for f in range(roundi(game.duration*60.)+1):
		game.t=float(f)/60.
		game.replay.feed(game,game.t)
		for contact in game.replay.recent:
			if samples.get(contact.index,0)==contact.points.size():continue
			samples[contact.index]=contact.points.size()
			points_checked+=1
			var at:Vector2=game.to_screen(contact.points[-1])
			trace.store_line("%d,%d,%.3f,%.3f"%[f,contact.index+1,at.x,at.y])
		for ev in game.kernel.advance(game.t):
			if ev.grade!=0:failures+=1
			game.hit(ev)
		game.refresh()
		var i:int=game.kernel.next()
		if i<game.total and game.notes[i].kind=="flick" and game.table.launched.has(i):
			var p:Vector2=game.table.project(game.table.projectile(i,game.t))
			var edge:float=minf(minf(p.x+game.margin,1600.+game.margin-p.x),minf(p.y,900.-p.y))
			closest_edge=minf(closest_edge,edge)
			if edge<100.:failures+=1
			flight_checks+=1
			var at:float=game.notes[i].time
			var landing:Vector3=game.table.projectile(i,at)
			if not landing.is_equal_approx(game.table.location(i,.195)):failures+=1
		if f%600==0:print("Frame ",f," / ",game.kernel.next())
	trace.close()
	game.replay.report(game)
	if points_checked!=game.replay.down+game.replay.drag:failures+=1
	print("Trace ",points_checked," airborne ",flight_checks," nearest edge ",closest_edge," errors ",failures)
	print("Touch grades ",game.stats," score ",game.score())
	quit(int(failures>0 or game.score()!=1000000))
