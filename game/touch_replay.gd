# SPDX-License-Identifier: MPL-2.0
extends RefCounted
## Feed real touchscreen events through the game's input handlers at song time.
## This recorder owns no score, placement or judgment logic.
var live:={}
var recent:=[]
var cursor:=0
var down:=0
var drag:=0
var up:=0
var pairs:=0
var min_edge:=INF
var launches:=0

func feed(game,t:float):
	var chart:Array=game.notes
	# Place the camera before sampling the projected input on this frame.
	game.table.camera_at(t,game.reduced,false,false)
	while cursor<chart.size() and chart[cursor].start<=t:
		var n=chart[cursor]
		var p:Vector2=game.contact_point(cursor)
		var finger:=cursor%2
		if live.has(finger):
			push_error("Overlapping contacts at move %d"%n.n)
			return
		if not live.is_empty() and n.kind=="chord":pairs+=1
		var contact:={"finger":finger,"index":cursor,"start":t,"end":maxf(n.time,t+.10),"points":[p]}
		if n.kind=="flick":
			contact.end=t+.10
			contact.direction=p.direction_to(game.table.point(cursor))
			launches+=1
		live[finger]=contact
		recent.append(contact)
		var e:=InputEventScreenTouch.new()
		e.index=finger
		e.pressed=true
		e.position=game.to_screen(p)
		game.dispatch_touch(e)
		down+=1
		if game.pointers.get(100+finger,-1)!=cursor:push_error("Touch missed move %d"%n.n)
		cursor+=1
	for id in live.keys():
		var c=live[id]
		var i:int=c.index
		var n=chart[i]
		var points:Array=c.points
		if n.kind in ["slide","hold","flick"] and t>c.start:
			var p:Vector2=game.table.point(i)
			if n.kind=="slide":
				var amount:=clampf((t-n.start)/(n.time-n.start),0.,1.)
				p=game.table.sliding_point(i,amount)
			if n.kind=="flick":
				var u:=clampf((t-c.start)/.1,0.,1.)
				p=points[0]+c.direction*78.*u*u
			points.append(p)
			var motion:=InputEventScreenDrag.new()
			motion.index=id
			motion.position=game.to_screen(p)
			motion.relative=game.to_screen(p)-game.to_screen(points[-2])
			game.dispatch_touch(motion)
			drag+=1
		var at:Vector2=game.to_screen(points[-1])
		min_edge=minf(min_edge,minf(minf(at.x,at.y),minf(game.canvas.x-at.x,game.canvas.y-at.y)))
		if t+.00001>=c.end:
			var e:=InputEventScreenTouch.new()
			e.position=at
			e.index=id
			e.pressed=false
			game.dispatch_touch(e)
			live.erase(id)
			up+=1
	while not recent.is_empty() and t>recent[0].end+.27:recent.pop_front()

func report(game):
	print("TOUCH REPLAY down=",down," up=",up," drag=",drag," pairs=",pairs," min_edge_px=",min_edge)
	print("FLICKS ",launches)
	if down!=game.total or up!=game.total or pairs*2!=game.notes.filter(func(n):return n.kind=="chord").size() or not live.is_empty() or min_edge<42. or game.stats!=[game.total,0,0,0]:
		push_error("Incomplete or unsafe touchscreen demonstration")
