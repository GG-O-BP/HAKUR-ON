# SPDX-License-Identifier: MPL-2.0
extends SceneTree
var chart:Array=JSON.parse_string(FileAccess.get_file_as_string("res://assets/stage/chart.json"))
var sgf:=FileAccess.get_file_as_string("res://assets/stage/game4.sgf")
var judge:=RhythmKernel.new()
var checked:=0
func check(ok:bool,msg:String):
	if not ok:
		push_error(msg)
		quit(1)
		return
	checked+=1

func _initialize():
	check(judge.load_record(sgf,chart)=="","Load")
	check(judge.captures(175).size()==8,"Eight stones at W176")
	check(judge.captures(177).size()==1,"Ko point reused by W178")
	for first in [0,20,45,69,77,100,126,152,178]:
		judge.restart(first,true,false)
		var all:=judge.advance(128.)
		check(all.size()==180-first,"Auto count")
		for ev in all:check(ev.grade==0 and ev.index>=first,"Auto grades")
	judge.restart(0,false,false)
	for i in 180:
		var n=chart[i]
		if i>0 and chart[i-1].time==n.time:continue
		if n.kind=="chord":
			check(judge.press(i+1,8,n.start),"Second of chord first")
			check(judge.advance(n.time).is_empty(),"Wait for first input")
		check(judge.press(i,2,n.start),"Down %d"%i)
		if n.kind=="flick":
			check(judge.flick(2,78.,0.,n.start+.10)==0,"Aim %d"%i)
		if n.kind=="slide":
			judge.drag(2,.55,.07,n.time-.19)
			judge.drag(2,.94,.05,n.time)
		var evs:=judge.advance(n.time)
		check(evs.size()==(2 if n.kind=="chord" else 1),"Commit %d"%i)
		for ev in evs:check(ev.grade==0 and ev.index==i+evs.find(ev),"Perfect in order")
		judge.release(2,n.time)
	check(judge.next()==180,"Complete")
	for strict in [false,true]:
		var window:=.105 if strict else .16
		for k in [-1.,1.]:
			for j in 4:
				judge.restart(0,false,strict)
				var at:float=4.+k*window*[.3,.6,.9,1.1][j]
				check(judge.press(0,1,at)==(j<3),"Window %d"%j)
				var evs:=judge.advance(4.21)
				check(evs[0].grade==j,"Grade %d"%j)
	judge.restart(9,false,false)
	judge.press(9,0,chart[9].start)
	judge.release(0,chart[9].start+.1)
	check(judge.advance(12.1)[0].grade==3,"Early released hold")
	judge.restart(4,false,false)
	judge.press(4,0,chart[4].start)
	judge.drag(0,1.,.93,chart[4].time)
	check(judge.advance(chart[4].time+.18)[0].grade==3,"Drag rejected outside")
	judge.restart(10,false,false)
	judge.press(11,4,chart[11].start)
	var duo:=judge.advance(13.18)
	check(duo[0].grade==3 and duo[1].grade==0,"Half chord")
	judge.restart(0,false,false)
	check(judge.advance(130.).size()==180,"No deadlock if all missed")
	check(judge.load_record(sgf.replace(";W[ki]",";W[kk]"),chart)!="","Wrong move")
	var edit:=chart.duplicate(true)
	edit[77].start=15
	check(judge.load_record(sgf,edit)!="","Timing order")
	print("Kernel checks passed: ",checked)
	quit()
