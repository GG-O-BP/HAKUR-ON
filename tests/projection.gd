# SPDX-License-Identifier: MPL-2.0
extends SceneTree
# Check the camera between keyframes throughout every input window.
const Board=preload("res://game/board.gd")
var chart:Array=JSON.parse_string(FileAccess.get_file_as_string("res://assets/stage/chart.json"))
var kernel:=RhythmKernel.new()
func _initialize():
	call_deferred("sample")
func sample():
	root.size=Vector2i(1600,900)
	var vp:=SubViewport.new()
	vp.size=Vector2i(1600,900)
	root.add_child(vp)
	var table:=Board.new()
	vp.add_child(table)
	kernel.load_record(FileAccess.get_file_as_string("res://assets/stage/game4.sgf"),chart)
	table.path=FileAccess.get_file_as_bytes("res://assets/stage/camera.dat").to_float32_array()
	table.setup(chart,kernel)
	var unsafe:={}
	var near:={}
	var pts:=0
	var file:=FileAccess.open("res://checks/points.csv",FileAccess.WRITE)
	file.store_line("n,t,x,y,risk")
	for f in range(0,128*60):
		var t:=float(f)/60.
		kernel.advance(t)
		var last:=maxi(0,kernel.next()-1)
		var age:float=maxf(0.,t-chart[last].time)
		table.shock=exp(-age*9.)*(.9 if chart[last].cue!="" else .13+.23*chart[last].weight) if kernel.next()>0 else 0.
		table.camera_at(t,false,false,false)
		for i in range(maxi(0,kernel.next()-3),mini(180,kernel.next()+6)):
			var n=chart[i]
			if t>n.time+.16 or t<n.start-.8:continue
			var p:Vector2=table.point(i)
			var points:=table.route(i) if n.kind=="slide" else PackedVector2Array([p,table.launch_pad(i) if n.kind=="flick" else p])
			for q in points:
				var risk:=not Rect2(305,66,990,712).has_point(q)
				if risk:near[i+1]=q.round()
				if not Rect2(75,42,1450,747).has_point(q):unsafe[i+1]=q.round()
				pts+=1
				file.store_line("%d,%.3f,%.2f,%.2f,%d"%[i+1,t,q.x,q.y,int(risk)])
	print("Sampled ",pts," endpoints. Outside: ",unsafe," margins: ",near)
	quit(int(not unsafe.is_empty() or not near.is_empty()))
