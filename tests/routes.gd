# SPDX-License-Identifier: MPL-2.0
extends SceneTree
# Send a moving fingertip through the same event path as the phone build.
const Stage=preload("res://game/Main.tscn")
var g
var errors:=0
var trials:=0
var curves:=0
var min_edge:=INF
func _initialize():call_deferred("run")
func sample(t:float):
	g.t=t
	g.table.camera_at(t,g.reduced,false,false)
func check(valid:bool,i:int,name:String):
	if not valid:
		errors+=1
		if errors<=5:push_error("Game %d move %d %s"%[g.number,i+1,name])
func test(i:int,method:String):
	var n=g.notes[i]
	g.kernel.restart(i,false,false)
	sample(n.start)
	var path:PackedVector2Array=g.table.route(i)
	var contact:=InputEventScreenTouch.new()
	contact.index=0
	contact.pressed=true
	contact.position=g.to_screen(path[0])
	g.dispatch_touch(contact)
	check(g.kernel.status(i)>0,i,"press")
	var frames:=maxi(6,roundi(30.*(n.time-n.start)))
	for j in range(1,frames+1):
		var u:=float(j)/frames
		sample(lerpf(n.start,n.time,u))
		var live:PackedVector2Array=g.table.route(i)
		var p:Vector2=g.Routes.sample(live,u)
		match method:
			"frozen":p=g.Routes.sample(path,u)
			"skip":p=live[-1]
			"line":p=live[0].lerp(live[-1],u)
			"line_frozen":p=path[0].lerp(path[-1],u)
		if method=="live":
			check(live[-1].is_equal_approx(g.table.point(i)),i,"landing")
			# Inner 16:9 area shared by the wide Android canvas.
			for a in live:min_edge=minf(min_edge,minf(minf(a.x,1600.-a.x),minf(a.y,900.-a.y)))
		var drag:=InputEventScreenDrag.new()
		drag.index=0
		drag.position=g.to_screen(p)
		g.dispatch_touch(drag)
	contact.pressed=false
	contact.position=g.to_screen(g.table.point(i))
	g.dispatch_touch(contact)
	var result:Array=g.kernel.advance(n.time+.21)
	var bad:=method in ["line","line_frozen","skip"]
	check(result.size()==1 and result[0].grade==(3 if bad else 0),i,method+" "+str(g.reduced))
	trials+=1
func run():
	g=Stage.instantiate()
	root.add_child(g)
	g.set_process(false)
	g.diagnostic=true
	g.start(false)
	for i in g.notes.size():
		var n=g.notes[i]
		if n.kind!="slide":continue
		if n.route!="line":curves+=1
		for reduced in [true,false]:
			g.reduced=reduced
			for method in ["live","frozen"]:test(i,method)
			if n.route!="line":
				test(i,"skip")
				test(i,"line")
				test(i,"line_frozen")
	print("Game ",g.number," curves ",curves," path trials ",trials," closest edge ",min_edge," failures ",errors)
	quit(int(errors!=0 or min_edge<48. or curves==0))
