# SPDX-License-Identifier: MPL-2.0
extends "res://game/effects.gd"

func _draw():
	buttons.clear()
	var t:float=game.t
	paper(game.wall if game.mode!=game.PLAY else t,game.act)
	match game.mode:
		game.MENU:menu()
		game.PAUSE:pause()
		game.GUIDE:help()
		game.PRACTICE:practice()
		game.SETTINGS:settings()
		game.RESULT:result()
		game.PLAY:
			sky(t)
			sound_lines(t)
			trails(t)
			variations(t,game.kernel.next())
			prelude(t)
			notes(t)
			if t>2.6 or game.reduced:
				if t>=57.93 and t<60. and not game.reduced:stillness(t)
				elif t>=60. and t<61.85 and not game.reduced:wedge(t-60.)
				else:hud(t)
			if game.training>0:
				var until:float=game.notes[game.begin].start-t
				if until>.42:
					var p:=Vector2(800,194)
					glow(p,126.,Color(BLACK,.89))
					var beat:=int(ceil(until*2.))
					label(str(beat),p.x,p.y+30,101,NUM,GOLD,-1,.55)
					arc(p,65.,Color(GOLD,.72),3.,-PI_2,fposmod(until*2.,1.)*TAU)

func notes(t:float):
	var first:int=game.kernel.next()
	if first>=180:return
	var n=game.notes[first]
	var next:=first+1
	var point:Vector2=game.table.point(first)
	if n.kind=="chord" and next<180 and game.notes[next].time==n.time:
		var dest:Vector2=game.table.point(next)
		var a:=smoothstep(n.time-1.32,n.time-.74,t)
		if a>0.:
			rule(point,dest,Color(BLACK,.8*a),8.)
			rule(point,dest,Color(GOLD,.96*a),2.)
			for i in 9:
				var u:=fposmod(float(i)*.1111+t*.53,1.)
				rhombus(point.lerp(dest,u),3.,Color(LITE,a))
			var mid:=point.lerp(dest,.5)
			draw_circle(mid,13.,Color(BLACK,a),true,-1.,true)
			label("+",mid.x,mid.y+8,25,EN,Color(GOLD,a),-1)
		next+=1
	if next<180 and game.notes[next].start-t<1.22 and not game.reduced:
		var p2:Vector2=game.table.tail(next) if game.notes[next].kind=="slide" else game.table.point(next)
		var b:=smoothstep(game.notes[next].start-1.22,game.notes[next].start-.5,t)
		if p2.distance_to(point)>90. and b>.1:
			var u:Vector2=(p2-point).orthogonal().normalized()*minf(76.,point.distance_to(p2)*.17)
			for j in 23:
				var k:=fposmod(float(j)/23.+t*.42,1.)
				var pos:=point.lerp(p2,k)+u*4.*k*(1.-k)
				draw_circle(pos,2.3,Color(LITE,.71*b*sin(k*PI)),true,-1.,true)
	for i in range(mini(179,first+4),first-1,-1):
		if game.notes[i].start-t>1.31:continue
		var main:bool=game.notes[i].time==n.time
		if not main and game.notes[i].time!=game.notes[mini(next,179)].time:continue
		target(i,t,main)

func target(i:int,t:float,active:bool):
	var n=game.notes[i]
	var c:=side_color(i)
	var p:Vector2=game.table.point(i)
	var rem:float=n.start-t
	var u:float=clampf(1.-rem/1.22,.0,1.)
	var advance:float=clampf((t-n.start)/maxf(.001,n.time-n.start),0.,1.)
	var pressed:bool=game.kernel.status(i)>0
	var alpha:=smoothstep(.0,.23,u)*(.97 if active else .40)
	if alpha<=.01:return
	var scale_factor:float=(1. if active else .72)*(1.+.38*smoothstep(1.6,4.8,game.table.scale_now))
	if game.mobile:scale_factor*=1.24
	if i==77 and active and not game.reduced:scale_factor*=1.42
	var radius:=scale_factor*24.
	var head:=p
	if n.kind=="slide":
		var from:Vector2=game.table.tail(i)
		var length:=p.distance_to(from)
		var dir:=from.direction_to(p)
		rule(from,p,Color(BLACK,.87*alpha),31.*scale_factor)
		rule(from,p,Color(c,.85*alpha),24.*scale_factor)
		rule(from,p,Color(BLACK,.8*alpha),18.*scale_factor)
		var v:=dir.orthogonal()*6.
		for j in range(1,4):
			var at:=from.lerp(p,j*.22+fposmod(t*1.85,.11))
			rule(at-dir*6.+v,at,Color(LITE,alpha),2.5)
			rule(at-dir*6.-v,at,Color(LITE,alpha),2.5)
		head=from.lerp(p,advance)
		if advance>.01:rule(from,head,Color(LITE,alpha),6.)
		if active:
			arc(p,23.,Color(c,alpha),2.,t*2.,4.3)
			for j in [-1.,1.]:
				rule(p-dir*24.,p-dir*35.+dir.orthogonal()*j*9.,Color(GOLD,alpha),4.)
		draw_circle(p,radius*.82,Color(BLACK,alpha),true,-1.,true)
		arc(p,radius*.72,Color(c,alpha),3.)
		star(p,radius*.5,Color(LITE,alpha),PI/4.)
		arc(from,10.,Color(c,alpha),2.)
	if active:
		glow(head,79.,Color(c,.55*alpha))
		var ring:=radius+3.+50.*(1.-u)
		if advance==0.:
			arc(head,ring,Color(BLACK,.74*alpha),6.)
			arc(head,ring,Color(c,alpha),3.6)
			for j in 4:
				var angle:=j*PI_2+PI*.25
				var tip:=head+Vector2.from_angle(angle)*ring
				rhombus(tip,4.,Color(LITE,alpha))
			if n.kind=="hold":
				arc(head,ring+7.,Color(GOLD,alpha),2.)
	draw_circle(head,radius+3.,Color(BLACK,alpha),true,-1.,true)
	draw_circle(head,radius,Color(c,alpha),true,-1.,true)
	draw_circle(head,radius-4.,Color(BLACK if i%2==0 else LITE,alpha),true,-1.,true)
	if game.mobile:
		var dot:=head+Vector2(-.23,-.31)*radius
		draw_circle(dot,radius*.27,Color(Color.WHITE,alpha*.17),true,-1.,true)
		arc(head,radius*.68,Color(LITE if i%2==0 else BLACK,.28*alpha),1.8,3.57,1.)
	else:
		label("D" if i%2==0 else "K",head.x,head.y+9.*scale_factor,int(26*scale_factor),EN,Color(LITE if i%2==0 else BLACK,alpha),-1)
	if n.kind=="hold":
		for signum in [-1.,1.]:
			var v:=Vector2(signum*radius,0)
			rule(head+v+Vector2(0,-7),head+v+Vector2(0,7),Color(GOLD,alpha),6.)
		arc(p,radius+9.,Color(BLACK,alpha),8.)
		arc(p,radius+9.,Color(GOLD,alpha),6.,-PI_2,advance*TAU)
	if pressed and active:arc(head,radius+4.,Color(LITE,alpha),3.)
	if active and n.kind!="tap":
		var title:String={"slide":"SLIDE","chord":"DUAL","hold":"HOLD"}[n.kind]
		if n.kind=="slide" and active and pressed and not game.auto and game.pointers.has(20+i%2):
			title="SPACE"
		if game.mobile:title=ACTIONS[n.kind]
		var anchor:=head+Vector2(0,(radius+23.)*(1. if head.y<134 else -1.))
		if game.mobile:
			var half_width:=46 if n.kind=="slide" else 28
			draw_rect(Rect2(anchor-Vector2(half_width,14),Vector2(half_width*2,28)),Color(BLACK,alpha))
			label(title,anchor.x,anchor.y+7,19,KR,Color(GOLD,alpha),-1)
			return
		draw_rect(Rect2(anchor-Vector2(31,13),Vector2(62,26)),Color(BLACK,alpha))
		label(title,anchor.x,anchor.y+7,20,EN,Color(GOLD,alpha),-1)

func hud(t:float):
	var count:int=game.kernel.next()
	var a:int=game.act
	var dim:=smoothstep(1.2,2.54,game.table.scale_now)
	if dim>.01:
		draw_texture_rect(streak,Rect2(0,0,342,826),false,Color(BLACK,.59*dim))
		draw_set_transform(Vector2(1600,0),0.,Vector2(-1,1))
		draw_texture_rect(streak,Rect2(0,0,342,826),false,Color(BLACK,.59*dim))
		draw_set_transform(Vector2.ZERO)
	var pct:=t/128.
	var seen:float=game.table.age
	var punch:=0. if game.reduced else exp(-seen*11.)
	var notes:Array=game.notes
	draw_texture_rect(streak,Rect2(0,0,360,149),false,Color(BLACK,.6))
	draw_set_transform(Vector2(1600,0),0.,Vector2(-1,1))
	draw_texture_rect(streak,Rect2(0,0,435,158),false,Color(BLACK,.66))
	draw_set_transform(Vector2.ZERO)
	brand(60,54,.95)
	label("제 4 국    /    이세돌  ×  알파고",48,108,21,SERIF,LITE,0,.53)
	var status:String="AUTO PLAY" if game.auto else "PRACTICE" if game.training>=0 else "EXPERT" if game.live_strict else "NORMAL"
	label(status,251,61,19,EN,GOLD,0,.67)
	label("%07d"%game.score(),1465,78,60,NUM,LITE,1,.45)
	label("%.2f%%"%[game.accuracy()*100.],1466,113,25,EN,GOLD,1,.7)
	label("ACCURACY",1360,112,16,EN,PALE,1,.74)
	buttons.pause=Rect2(1486,23,82,80)
	arc(Vector2(1528,63),26.,Color(LITE,.76),1.45)
	for x in [1523,1533]:rule(Vector2(x,54),Vector2(x,72),LITE,5.)
	# Streak on the left, judgement on the right: the centre is always playable.
	glow(Vector2(168,429),165.,Color(BLACK,.75),1.32)
	label("C O M B O",165,365,23,EN,GOLD,-1,.6)
	label(str(game.combo),160,480,roundi(136.+punch*9.),NUM,LITE,-1,.54)
	rule(Vector2(89,512),Vector2(235,512),Color(GOLD,.56))
	for j in 4:
		var intensity:=.9 if j==floori(t*2.)%4 else .37
		rhombus(Vector2(118+j*30,512),5.,Color(GOLD,intensity))
	if game.combo>0 and game.combo%25==0 and seen<.85:
		var f:float=1.-smoothstep(.25,.85,seen)
		glow(Vector2(160,410),132.,Color(GOLD,f*.16))
		for j in 12:
			var v:=Vector2.from_angle(j*TAU/12.+seen*.44)
			var pos:=Vector2(162,415)+v*(118.+seen*47.)
			star(pos,8.*f,Color(GOLD,.92*f),seen)
		label("× %d"%game.combo,162,318,25,NUM,Color(GOLD,f),-1,.55)
	if count>0 and not game.recent.is_empty():
		var ev=game.recent[-1]
		var color:Color=GRADES[ev.grade]
		var y:=450.+punch*7.
		glow(Vector2(1432,432),147.,Color(BLACK,.82),1.39)
		label("판   정",1434,378,18,SERIF,LITE,-1,.52)
		label(MARKS[ev.grade],1431,y,roundi(69.+punch*7.),NUM,color,-1,.66)
		var diff:String="ON BEAT" if abs(ev.ms)<18 else ("EARLY" if ev.ms<0 else "LATE")+"  %d ms"%abs(ev.ms)
		if ev.grade==3:diff="BREAK"
		label(diff,1433,495,20,EN,LITE,-1,.58)
		timing_bar(1431.,512.,ev)
	# Chapter and note compass
	draw_texture_rect(streak,Rect2(0,618,385,200),false,Color(BLACK,.63))
	label("CHAPTER   %02d    /   09"%(a+1),54,676,22,EN,GOLD,0,.54)
	label(game.NAMES[a],46,757,78 if a!=4 else 69,BRUSH,LITE,0,.6)
	if count<180:
		var m=notes[count]
		var both:bool=m.kind=="chord"
		var title:String="흑   D" if count%2==0 else "백   K"
		var col:=side_color(count)
		var code:String=m.gtp
		if both:
			title="흑백   D + K"
			col=GOLD
			if count<179 and notes[count+1].time==m.time:code+=" + "+notes[count+1].gtp
		draw_set_transform(Vector2(1600,614),0.,Vector2(-1,1))
		draw_texture_rect(streak,Rect2(0,0,363,194),false,Color(BLACK,.89))
		draw_set_transform(Vector2.ZERO)
		label("NEXT    /    %03d"%(count+1),1545,674,22,EN,GOLD,1,.7)
		label(code,1542,739,56,NUM,LITE,1,.6)
		label(title+"     "+ACTIONS[m.kind],1545,786,23,KR,col,1,.94)
	if t>=126.14:
		coda(t)
	else:banner(t,count)
	if not game.reduced:locator(t,count)
	# Fine progress line with nine inlaid chapter divisions.
	draw_rect(Rect2(0,826,1600,74),Color(BLACK,.76))
	label(clock(t),49,873,25,EN,LITE)
	rule(Vector2(126,864),Vector2(1280,864),Color(LITE,.36),2.)
	rule(Vector2(126,864),Vector2(126+1154*pct,864),GOLD,3.)
	for s in game.STARTS:
		rhombus(Vector2(126+1154*s/128.,864),4.,GOLD if s<=t else PALE,1.25)
	rhombus(Vector2(126+1154*pct,864),7.,GOLD,1.18)
	label("02:08",1304,873,25,EN,LITE)
	label("%03d  /  180"%count,1520,873,26,EN,LITE,1)
	label("수",1531,871,19,KR,GOLD)

func coda(t:float):
	var u:=smoothstep(126.14,126.77,t)
	var x:=1435.+(0. if game.reduced else (1.-u)*48.)
	glow(Vector2(x,710),162.,Color(BLACK,.92*u),1.37)
	label("이세돌 9단",x,667,25,SERIF,Color(GOLD,u),-1,.68)
	label("백 불계승",x-2.,747,72,BRUSH,Color(LITE,u),-1,.66)
	if u>.9:seal(Vector2(x+92,750),"勝",40)
	if game.combo==180:
		label("F U L L   C O M B O",162,242,26,EN,Color(GOLD,u),-1,.65)
		rule(Vector2(162.-u*100.,267.),Vector2(162.+u*100.,267.),Color(GOLD,u),1.5)
		rhombus(Vector2(162,267),6*u,GOLD)

func timing_bar(x:float,y:float,ev:Dictionary):
	rule(Vector2(x-78,y),Vector2(x+78,y),Color(PALE,.38),3.)
	rule(Vector2(x-32,y),Vector2(x+32,y),Color(GOLD,.8),3.)
	rule(Vector2(x,y-6),Vector2(x,y+6),LITE,1.)
	if ev.grade<3:
		rhombus(Vector2(x+clampf(ev.ms*.49,-78.,78.),y),5.,GRADES[ev.grade])

func banner(t:float,count:int):
	var cue:=""
	var elapsed:=10.
	var number:=0
	for j in range(count-1,maxi(-1,count-7),-1):
		var m=game.notes[j]
		if m.cue!="" and t-m.time<1.56:
			elapsed=t-m.time
			cue=m.cue
			number=m.n
			break
	if t>=58. and t<60.:
		cue="결정의 순간"
		number=78
		elapsed=(t-58.)*.75
	if cue=="":return
	var alpha:=smoothstep(.0,.12,elapsed)*(1.-smoothstep(1.08,1.56,elapsed))
	var major:=number in [78,176,180]
	var h:float=100. if major else 72.
	var x:=49.-(0. if game.reduced else 32.*exp(-elapsed*9.))
	var y:=217.
	brush(Vector2(0,y),290.,h,Color(BLACK,alpha*.89))
	label("%03d"%number,x,y+10,34,NUM,Color(GOLD,alpha))
	rule(Vector2(x+64,y-23),Vector2(x+64,y+20),Color(RED,alpha),2.)
	label(cue,x+83,y+12,42 if major else 36,BRUSH,Color(LITE,alpha))

# Small full-board context during dives. The four corners of the moving frame
# are ray-plane intersections, clipped to the outline of the goban.
func locator(t:float,count:int):
	var fade:=smoothstep(1.42,2.1,game.table.scale_now)*(1.-smoothstep(125.7,126.,t))
	if fade<.02 or t>126. or t<3.3:return
	var center:=Vector2(1440+game.margin*.51,249)
	var pitch:=8.1
	var r:=pitch*9.
	var edge:=Vector2.ONE*r
	var box:=Rect2(center-edge,edge*2)
	var rect:=box.grow(8.)
	draw_rect(rect,Color(BLACK,.89*fade))
	draw_rect(rect,Color(GOLD,.69*fade),false,1.4)
	for j in range(-9,10,3):
		var off:=j*pitch
		rule(center+Vector2(off,-r),center+Vector2(off,r),Color(GOLD,.34*fade))
		rule(center+Vector2(-r,off),center+Vector2(r,off),Color(GOLD,.34*fade))
	# Clip the four edges of the actual viewport against the board in world space.
	var visible:=PackedVector2Array()
	var eye:Camera3D=game.table.lens
	var bounds_px:=Vector2(game.canvas)
	for px in [Vector2(0,0),Vector2(bounds_px.x,0),bounds_px,Vector2(0,bounds_px.y)]:
		var ray:=eye.project_ray_normal(px)
		var pos:=eye.global_position+ray*(eye.global_position.z/maxf(.012,-ray.z))
		visible.append(center+Vector2(pos.x,-pos.y)*pitch)
	var bounds:=PackedVector2Array([box.position,box.position+Vector2(box.size.x,0),box.end,box.position+Vector2(0,box.size.y)])
	for polygon in Geometry2D.intersect_polygons(visible,bounds):
		if polygon.size()<3 or Geometry2D.triangulate_polygon(polygon).is_empty():continue
		draw_colored_polygon(polygon,Color(JADE,.16*fade))
		polygon.append(polygon[0])
		draw_polyline(polygon,Color(JADE,.88*fade),1.55,true)
	for j in count:
		if game.table.gone[j]<=t:continue
		var pos:Vector3=game.table.location(j)
		var dot:=center+Vector2(pos.x,-pos.y)*pitch
		draw_circle(dot,3.52,Color(LITE if j%2 else Color("758189"),fade),true,-1.,true)
		if j%2==0:draw_circle(dot,2.88,Color(Color("010810"),fade),true,-1.,true)
	for j in range(count,mini(count+2,180)):
		if game.notes[j].time!=game.notes[count].time:break
		var pos:Vector3=game.table.location(j)
		var at:=center+Vector2(pos.x,-pos.y)*pitch
		arc(at,7.1+sin(12.*t)*1.6,Color(GOLD,fade),1.7)
		draw_circle(at,3.7,Color(side_color(j),fade),true,-1.,true)

# A pause in the orchestration and the score display, just before the wedge.
func stillness(t:float):
	var amt:=smoothstep(57.93,58.28,t)
	var fade:=amt*(1.-smoothstep(59.72,60.,t))
	for j in 2:
		draw_rect(Rect2(-game.margin,(900.-47.*amt)*j,1600.+2*game.margin,47.*amt),Color(BLACK,amt))
	var x:float=158.-game.margin*.5-65.*(1.-amt)
	glow(Vector2(x,414),301.,Color(BLACK,.86*amt),.86)
	label("흑  77",x,322,34,SERIF,Color(GOLD,fade),-1)
	label("숨",x,515,185,BRUSH,Color(LITE,fade),-1)
	rule(Vector2(x-44,555),Vector2(x+44,555),Color(GOLD,.73*fade))
	if not game.recent.is_empty() and game.recent[-1].index==76:
		var grade:int=game.recent[-1].grade
		label(MARKS[grade],x,619,35,NUM,Color(GRADES[grade],fade),-1,.56)
	var right:float=1432.+game.margin*.5
	glow(Vector2(right,442.),261.,Color(BLACK,.84*amt))
	label("백",right,325,53,SERIF,Color(LITE,amt),-1)
	label("78",right,517,197,NUM,Color(GOLD,amt),-1,.35)
	rule(Vector2(right-87,558),Vector2(right+87,558),Color(GOLD,.84*amt),1.65)
	label("L11" if game.mobile else "L11   /   K",right,619,37,EN,Color(LITE,amt),-1)
	for j in 4:
		var k:=1.-smoothstep(58.+j*.5,58.5+j*.5,t)
		rhombus(Vector2(right-48.+j*32.,679.),5.+3.*k,Color(GOLD,(.24+.76*k)*amt),1.44)
