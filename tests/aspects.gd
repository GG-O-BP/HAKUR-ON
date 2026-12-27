# SPDX-License-Identifier: MPL-2.0
extends SceneTree
# Probe actual window transforms (no --phone override) at a slower input cadence.
const Stage=preload("res://game/Main.tscn")
const Replay=preload("res://game/touch_replay.gd")
func _initialize():call_deferred("run")
func run():
	var errors:=0
	for size in [Vector2i(1280,720),Vector2i(2340,1080),Vector2i(2520,1080)]:
		root.size=size
		var game=Stage.instantiate()
		root.add_child(game)
		game.set_process(false)
		game.diagnostic=true
		game.replay=Replay.new()
		game.reduced=size.x==2340
		game.start(false)
		if not game.mobile or game.canvas!=size:
			push_error("Use -- --touch-window, expected %s, got %s"%[size,game.canvas])
			quit(1)
			return
		for f in range(ceili(game.duration*30.)+1):
			game.t=f/30.
			game.replay.feed(game,game.t)
			for ev in game.kernel.advance(game.t):
				if ev.grade!=0:
					if errors<=3:push_error("Move %d, grade %d"%[ev.index+1,ev.grade])
					errors+=1
				game.hit(ev)
			var i:int=game.kernel.next()
			if i>=game.total:continue
			if game.t<game.notes[i].start-.12:continue
			var point:Vector2=game.contact_point(i)
			if not point.is_equal_approx(game.from_screen(game.to_screen(point))):errors+=1
		if game.score()!=1000000 or game.replay.down!=game.total or game.replay.up!=game.total or game.replay.min_edge<40.:errors+=1
		print("Game ",game.number," ",size," reduced ",game.reduced," 30 Hz ",game.stats," min_px ",snappedf(game.replay.min_edge,.01)," errors ",errors)
		root.remove_child(game)
		game.free()
		await process_frame
	quit(int(errors>0))
