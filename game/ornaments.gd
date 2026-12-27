# SPDX-License-Identifier: MPL-2.0
extends "res://game/bursts.gd"
const Signs=preload("res://art/talisman.png")
const Spline=preload("res://game/routes.gd")
const TITLES=["화음","사출","태엽","백학","파쇄"]
const ACCENTS=[Color("ffb132"),Color("42eeff"),Color("ff5475"),Color("fff0bb"),Color("ff612d")]

func path_ink(i:int,t:float,p:Vector2,c:Color,alpha:float,advance:float,active:bool,scale_factor:float)->Vector2:
	var track:PackedVector2Array=game.table.route(i)
	var heroic:bool=i==game.hero
	var line_color:Color=ACCENTS[game.number-1] if heroic else c
	var width:=clampf(22.*scale_factor,17.,35.)
	draw_polyline(track,Color(BLACK,alpha*.94),width+6.,true)
	draw_polyline(track,Color(line_color,alpha),width,true)
	draw_polyline(track,Color(BLACK,alpha*.91),width-6.,true)
	var head:=Spline.sample(track,advance)
	if advance>.002:
		var played:=track.slice(0,floori(advance*32)+1)
		played.append(head)
		draw_polyline(played,Color(line_color,alpha*.65),width-3.,true)
		draw_polyline(played,Color(LITE,alpha),5.,true)
	for j in range(1,9):
		var f:=j*.1+fposmod(t*.51,.1)
		var q:=Spline.sample(track,f)
		var dir:=q.direction_to(Spline.sample(track,f+.024))
		if j%3==0 or heroic:
			for a in [-1.,1.]:rule(q-dir*6.+dir.orthogonal()*a*5.,q,Color(LITE,alpha),2.6)
		else:draw_circle(q,2.,Color(LITE,alpha))
	if heroic:
		for j in 16:
			var q:=track[j*2]
			var normal:=q.direction_to(track[j*2+1]).orthogonal()
			var high:=j/16.<=advance
			rule(q+normal*20.,q+normal*(33. if j%3==0 else 27.),Color(GOLD,alpha*(1. if high else .73)),3.)
			if high:glow(q,22.,Color(GOLD,alpha*.49))
	var radius:=clampf(22.*scale_factor,18.,33.)
	draw_circle(p,radius+4.,Color(BLACK,alpha),true,-1.,true)
	arc(p,radius,Color(line_color,alpha),3.)
	star(p,radius*.83,Color(LITE,alpha),PI*.25)
	if active:arc(p,radius+7.,Color(GOLD,alpha),2.6,t*2.,4.3)
	return head

func crest(pos:Vector2,size:float,index:int,alpha:float):
	var cell:=Vector2(index%3,floori(index/3.))*512.
	var region:=Rect2(cell+Vector2(1,-18 if index>=3 else 0),Vector2(510,493))
	draw_texture_rect_region(Signs,Rect2(pos-Vector2.ONE*size*.5,Vector2.ONE*size),region,Color(Color.WHITE,alpha))

func jewel(i:int,t:float,p:Vector2,c:Color,alpha:float,u:float,progress:float,active:bool):
	var n=game.notes[i]
	var special:bool=i==game.hero
	var color:Color=ACCENTS[game.number-1]
	var r:=53. if special else 36.
	if not active:r*=.74
	var armed:bool=game.kernel.status(i)>0
	var charge:float=progress if armed else 0.
	var beat:=clampf(1.-u,0.,1.)
	var emerge:=1.-smoothstep(.55,1.,beat)
	var ring:=r+10.+beat*(114. if special else 59.)
	if special:
		r*=1.+.23*charge+.18*emerge
		if n.kind=="slide":r*=1.-.48*smoothstep(.0,.14,charge)
		if n.kind=="flick":r*=.78
		ring=maxf(r+9.,ring)
	var rim:=Color(color,alpha)
	glow(p,r*2.12,Color(BLACK,.89*alpha))
	glow(p,r*1.94,Color(color,(.32+.24*charge)*alpha))
	if active:
		var teeth:int=[16,5,12,8,10][game.number-1] if special else 8
		var phase:=t*.8 if not game.reduced else .0
		if game.number in [3,4]:phase*=-1.
		for j in teeth:
			var a:=phase+TAU*j/teeth
			var dir:=Vector2.from_angle(a)
			var side:=dir.orthogonal()
			var at:=p+dir*ring
			var length:=7.+12.*emerge+7.*charge
			if special:
				var a1:=at+dir*length
				var a2:=at+side*6.
				var a3:=at-side*6.
				draw_colored_polygon(PackedVector2Array([a1,a2,a3]),Color(color,alpha*.83))
				rule(a1,at,Color(LITE,alpha),2.)
				if j%2==0:star(a1+dir*7.,(5.+3.*charge)*emerge,Color(LITE,alpha),a)
			else:rhombus(at,4.,Color(LITE,alpha))
			arc(p,ring,Color(BLACK,alpha),6.,a+.04,TAU/teeth-.08)
			arc(p,ring,rim,2.3,a+.04,TAU/teeth-.08)
	draw_circle(p,r+4.,Color(BLACK,alpha),true,-1.,true)
	arc(p,r+2.,Color(c,alpha),4.)
	crest(p,2.04*r,game.number-1,alpha)
	if n.kind=="hold":
		arc(p,r+12.,Color(BLACK,alpha),12.)
		arc(p,r+12.,Color(GOLD,alpha),8.,-PI*.5,progress*TAU)
		for s in [-1.,1.]:rhombus(p+Vector2(s*(r+12.),0),8.,Color(LITE,alpha),1.5)
	if not active:return
	if n.kind=="slide" and progress>.08:return
	var title:String=ACTIONS[n.kind]
	if special:title=TITLES[game.number-1]+"  ·  "+title
	var dy:=1. if p.y<185. else -1.
	if n.kind=="slide" and game.table.point(i).y<p.y-30. and p.y<635.:dy=1.
	var anchor:=p+Vector2(0,(r+43.)*dy)
	var half:=103. if special else (51. if n.kind=="slide" else 38.)
	var box:=Rect2(anchor-Vector2(half,18.),Vector2(2.*half,36.))
	draw_rect(box,Color(BLACK,.96*alpha))
	draw_rect(box,Color(color,.78*alpha),false,1.6)
	label(title,anchor.x,anchor.y+8.,22,KR,Color(LITE,alpha),-1)
