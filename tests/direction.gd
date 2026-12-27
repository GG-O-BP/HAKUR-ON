# SPDX-License-Identifier: MPL-2.0
extends SceneTree
# Swipe at a measured angle while the camera moves between press and release.
const Stage=preload("res://game/Main.tscn")
func _initialize():call_deferred("run")
func run():
	var g=Stage.instantiate()
	root.add_child(g)
	g.set_process(false)
	g.diagnostic=true
	g.start(false)
	var count:=0
	var failures:=0
	for i in g.notes.size():
		var n=g.notes[i]
		if n.kind!="flick":continue
		for mode in [false,true]:
			g.reduced=mode
			g.live_strict=mode
			for spec in [[-3.,0],[7.,1],[-11.,1],[17.,2],[-24.,3]]:
				g.kernel.restart(i,false,mode)
				g.table.launched.clear()
				g.t=n.start
				g.table.camera_at(g.t,g.reduced,false,false)
				var from:Vector2=g.contact_point(i)
				var axis:Vector2=from.direction_to(g.table.point(i))
				var theta:float=spec[0]/(1.5 if mode else 1.)
				var to:Vector2=from+axis.rotated(deg_to_rad(theta))*78.
				var touch:=InputEventScreenTouch.new()
				touch.index=1
				touch.pressed=true
				touch.position=g.to_screen(from)
				g.dispatch_touch(touch)
				for frame in range(1,7):
					g.t=n.start+frame/60.
					g.table.camera_at(g.t,g.reduced,false,false)
					var drag:=InputEventScreenDrag.new()
					drag.index=1
					drag.position=g.to_screen(from.lerp(to,frame/6.))
					g.dispatch_touch(drag)
				touch.pressed=false
				touch.position=g.to_screen(to)
				g.dispatch_touch(touch)
				var result:Array=g.kernel.advance(n.time)
				count+=1
				if result.size()!=1 or result[0].grade!=spec[1] or absf(result[0].angle-theta)>.001 or g.table.launched.has(i)!=(spec[1]<3):
					failures+=1
					if failures<3:push_error("Game %d move %d error %.2f"%[g.number,i,theta])
				if g.table.launched.has(i) and not g.table.projectile(i,n.time).is_equal_approx(g.table.location(i,.195)):
					failures+=1
	print("Game ",g.number," projected swipes ",count," failures ",failures)
	quit(int(failures!=0 or count==0))
