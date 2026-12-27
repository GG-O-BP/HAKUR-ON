# SPDX-License-Identifier: MPL-2.0
extends "res://game/ink.gd"
## Landscape touch HUD. Leave the middle of the screen free for both hands.

func _draw():
	super._draw()
	if game.replay and game.mode==game.PLAY:contacts(game.t)

func contacts(t:float):
	for touch in game.replay.recent:
		var life:=1.-smoothstep(touch.end,touch.end+.25,t)
		var attack:=smoothstep(touch.start,touch.start+.083,t)
		var lift:=smoothstep(touch.end,touch.end+.23,t)
		var points:Array=touch.points
		var p:Vector2=points[-1]
		var c:=side_color(touch.index)
		var kind:String=game.notes[touch.index].kind
		if kind in ["slide","flick"]:
			for i in range(maxi(1,points.size()-15),points.size()):
				var w:float=1.-(points.size()-1-i)/15.
				if points[i].distance_to(points[i-1])<.15:continue
				rule(points[i-1],points[i],Color(BLACK,.65*w*life),16.*w)
				rule(points[i-1],points[i],Color(c,.91*w*life),11.*w)
				rule(points[i-1],points[i],Color(Color.WHITE,.94*w*life),5.*w)
		# Show the point of contact, then a single expanding release ring.
		var size:=26.+(1.-attack)*7.+lift*17.
		var alpha:=life*(1.-lift*.7)
		draw_circle(p,size,Color(Color.WHITE,.28*alpha),true,-1.,true)
		arc(p,size,Color(BLACK,.8*alpha),7.)
		arc(p,size,Color(Color.WHITE,.97*alpha),3.6)
		draw_circle(p,8.,Color(BLACK,.8*alpha),true,-1.,true)
		draw_circle(p,5.,Color(Color.WHITE,alpha),true,-1.,true)
		arc(p,39.+lift*39.,Color(c,.87*life),3.7)
		if kind=="hold":
			var u:=clampf((t-touch.start)/(touch.end-touch.start),0.,1.)
			arc(p,48.,Color(GOLD,life),5.,-PI*.5,u*TAU)

func hud(t:float):
	var count:int=game.kernel.next()
	var pad:float=game.margin
	var left:=161.-pad*.51
	var right:=1440.+pad*.51
	var edge:=maxf(-pad+72.,left-157.)
	var score_at:=minf(right+82.,1600.+pad-162.)
	var dim:=.67+.25*smoothstep(1.1,2.6,game.table.scale_now)
	var width:=355.+pad*.72
	draw_texture_rect(streak,Rect2(-pad,0,width,900),false,Color(BLACK,dim))
	draw_set_transform(Vector2(1600.+pad,0),0.,Vector2(-1,1))
	draw_texture_rect(streak,Rect2(0,0,width,900),false,Color(BLACK,dim))
	draw_set_transform(Vector2.ZERO)
	brand(edge+19.,65.,1.12)
	var status:String="터치 시연" if game.replay else "자동 연주" if game.auto else "구간 연습" if game.training>=0 else "정밀" if game.live_strict else "일반"
	label("제 %d 국    /    "%game.number+status,edge,123,27,SERIF,GOLD,0,.72)
	label("%07d"%game.score(),score_at,86,69,NUM,LITE,1,.76)
	label("%.2f%%"%[game.accuracy()*100.],score_at,128,33,EN,GOLD,1,.66)
	var pause_at:=Vector2(score_at+65.,70.)
	buttons.pause=Rect2(pause_at-Vector2.ONE*49.,Vector2.ONE*98.)
	draw_circle(pause_at,35.,Color(BLACK,.64),true,-1.,true)
	arc(pause_at,34.,Color(LITE,.84),2.)
	for dx in [-6.,6.]:rule(pause_at+Vector2(dx,-12),pause_at+Vector2(dx,12),LITE,6.)
	var punch:=0. if game.reduced else exp(-game.table.age*10.)
	glow(Vector2(left,436),190.,Color(BLACK,.81),1.2)
	label("C O M B O",left,355,28,EN,GOLD,-1,.88)
	label(str(game.combo),left-5.,487,roundi(155.+punch*11.),NUM,LITE,-1,.73)
	rule(Vector2(left-103.,520),Vector2(left+103.,520),Color(GOLD,.65),1.5)
	for j in int(game.details.meter):
		rhombus(Vector2(left-(game.details.meter-1)*18.+j*36.,520),6.,Color(GOLD,1. if j==floori(t*game.details.bpm/60.)%int(game.details.meter) else .46))
	if count>0 and not game.recent.is_empty():
		var ev=game.recent[-1]
		var color:Color=GRADES[ev.grade]
		glow(Vector2(right,443),170.,Color(BLACK,.88),1.33)
		label(MARKS[ev.grade],right,459+punch*9.,roundi(79.+punch*7.),NUM,color,-1,.84)
		var diff:String="ON BEAT" if abs(ev.ms)<18 else ("EARLY" if ev.ms<0 else "LATE")+"  %d ms"%abs(ev.ms)
		if ev.grade==3:diff="BREAK"
		if ev.has("angle") and not game.auto:
			diff="%.1f°   /   %d px/s"%[absf(ev.angle),roundi(ev.speed)]
			if ev.grade==3:diff="ANGLE   %.1f°"%absf(ev.angle) if absf(ev.angle)>(44./3. if game.live_strict else 22.) else "FLICK MISS"
		label(diff,right,503,24,EN,LITE,-1,.8)
	if not game.reduced:locator(t,count)
	var act:int=game.act
	label("CHAPTER   %02d   /   09"%(act+1),edge,689,26,EN,GOLD,0,.68)
	label(game.NAMES[act],edge-6.,780,91 if act!=4 else 76,BRUSH,LITE,0,.75)
	if count<game.total:
		var n=game.notes[count]
		var paired:bool=n.kind=="chord"
		var code:String=n.gtp
		if paired and count<game.total-1 and game.notes[count+1].time==n.time:code+=" + "+game.notes[count+1].gtp
		var x:=minf(right+129.,1600.+pad-72.)
		var action:String="두 점 동시" if paired else ("흑" if count%2==0 else "백")+"   "+ACTIONS[n.kind]
		label("다음    %03d수"%(count+1),x,660,26,KR,GOLD,1,.77)
		label(code,x,731,68,NUM,LITE,1,.89)
		label(action,x,782,31,KR,GOLD if paired else side_color(count),1,.88)
	if t>=game.end_at+.14:
		draw_set_transform(Vector2(-pad*.51,0))
		if game.combo==game.total:label("FULL COMBO",161,255,38,NUM,GOLD,-1,.7)
		draw_set_transform(Vector2.ZERO)
		label("이세돌 9단" if game.number==4 else "알파고",right,682,32,SERIF,GOLD,-1,.73)
		label(game.details.winner+" 불계승",right,774,84,BRUSH,LITE,-1,.82)
		if t>game.end_at+.58:seal(Vector2(right+103.,771),"勝",42)
	else:
		draw_set_transform(Vector2(left-161.,0))
		banner(t,count)
		draw_set_transform(Vector2.ZERO)
	var end:=1600.-edge
	var length:=end-edge-352.
	draw_rect(Rect2(-pad,818,1600.+pad*2.,82),Color(BLACK,.84))
	label(clock(t),edge,872,30,EN,LITE)
	var start:=edge+99.
	rule(Vector2(start,861),Vector2(start+length,861),Color(LITE,.34),3.)
	rule(Vector2(start,861),Vector2(start+length*t/game.duration,861),GOLD,4.)
	for s in game.STARTS:
		rhombus(Vector2(start+length*s/game.duration,861),5.5,GOLD if s<=t else PALE,1.27)
	rhombus(Vector2(start+length*t/game.duration,861),9.,GOLD,1.18)
	label(clock(game.duration),start+length+23.,872,30,EN,PALE)
	label("%03d / %d"%[count,game.total],end,872,33,EN,LITE,1)
