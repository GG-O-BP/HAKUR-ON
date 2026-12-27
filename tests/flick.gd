# SPDX-License-Identifier: MPL-2.0
extends SceneTree
var kernel=RhythmKernel.new()
var failures:=0
var trials:=0
func check(ok:bool,context:String):
	trials+=1
	if ok:return
	if failures<8:push_error(context)
	failures+=1

func _initialize():
	var count:=0
	for k in [1,2,3,4,5]:
		var chart:Array=JSON.parse_string(FileAccess.get_file_as_string("res://assets/stage/chart%s.json"%("" if k==4 else str(k))))
		var src:=FileAccess.get_file_as_string("res://assets/stage/game%d.sgf"%k)
		check(kernel.load_record(src,chart)=="","Cannot load stage %d"%k)
		for i in chart.size():
			var n=chart[i]
			if n.kind!="flick":continue
			count+=1
			for strict in [false,true]:
				for signum in [-1.,1.]:
					for spec in [[0.,78.,.1,0],[6.,78.,.1,0],[6.1,78.,.1,1],[12.,78.,.1,1],[12.1,78.,.1,2],[22.,78.,.1,2],[22.1,78.,.1,3],[180.,78.,.1,3],[0.,5.,.09,3],[0.,145.,.12,3],[0.,44.,.16,3],[0.,90.,.181,3],[0.,78.,.18,0]]:
						var degrees:float=spec[0]*signum/(1.5 if strict else 1.)
						var motion:=Vector2.from_angle(deg_to_rad(degrees))*float(spec[1])
						kernel.restart(i,false,strict)
						check(kernel.press(i,7,n.start),"arm")
						check(kernel.flick(8,80.,0.,n.start+.1)==-1,"wrong pointer")
						var grade:int=kernel.flick(7,motion.x,motion.y,n.start+spec[2])
						check(grade==spec[3],"game %d move %d strict %s %s got %d"%[k,i,strict,spec,grade])
						check(kernel.advance(n.time-.001).is_empty(),"No early landing")
						var events:Array=kernel.advance(n.time)
						check(events.size()==1 and events[0].index==i and events[0].grade==spec[3],"landing")
				kernel.restart(i,false,strict)
				kernel.press(i,4,n.start)
				kernel.release(4,n.start+.13)
				check(kernel.advance(n.time)[0].grade==3,"wrong gesture")
				kernel.restart(i,false,strict)
				kernel.press(i,1,n.start+.079)
				check(kernel.flick(1,76.,0.,n.start+.153)==(2 if strict else 1),"angle cannot mask timing")
		kernel.restart(0,true,false)
		check(kernel.advance(170).size()==chart.size(),"all notes")
	print("Flick count ",count," checks ",trials," failures ",failures)
	quit(int(failures>0 or count==0))
