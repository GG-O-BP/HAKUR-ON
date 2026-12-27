# SPDX-License-Identifier: MPL-2.0
extends Node2D
const KR=preload("res://assets/fonts/IBMPlexSansKR-Medium.ttf")
const SERIF=preload("res://assets/fonts/NanumMyeongjo-ExtraBold.ttf")
const BRUSH=preload("res://assets/fonts/NanumBrushScript-Regular.ttf")
const NUM=preload("res://assets/fonts/BarlowCondensed-BoldItalic.ttf")
const EN=preload("res://assets/fonts/BarlowCondensed-SemiBold.ttf")
const HEAVY=preload("res://assets/fonts/BlackHanSans-Regular.ttf")
const GOLD=Color("ffd994")
const LITE=Color("fff6dc")
const RED=Color("ff5932")
const JADE=Color("6dffd9")
const BLACK=Color("07161b")
const PALE=Color("c1d6cf")
const MARKS=["PERFECT","GREAT","GOOD","MISS"]
const GRADES=[GOLD,JADE,LITE,RED]
const CENTER=Vector2(800,450)
const ALIGN=HORIZONTAL_ALIGNMENT_LEFT
const ACTIONS={"tap":"탭","slide":"슬라이드","chord":"동시","hold":"홀드"}
var game
var buttons:={}
var logo_font:Font
var disc:GradientTexture2D
var streak:GradientTexture2D

func _ready():
	logo_font=FontVariation.new()
	logo_font.base_font=NUM
	logo_font.spacing_glyph=1
	disc=soft_texture(GradientTexture2D.FILL_RADIAL)
	streak=soft_texture(GradientTexture2D.FILL_LINEAR)

func soft_texture(kind)->GradientTexture2D:
	var tex:=GradientTexture2D.new()
	tex.width=192
	tex.height=192 if kind==GradientTexture2D.FILL_RADIAL else 4
	var ramp:=Gradient.new()
	ramp.set_offsets(PackedFloat32Array([0.,.24,.54,1.]))
	ramp.set_colors(PackedColorArray([Color.WHITE,Color(1,1,1,.67),Color(1,1,1,.23),Color(1,1,1,0)]))
	tex.gradient=ramp
	tex.fill=kind
	tex.fill_from=Vector2(.5,.5) if kind==GradientTexture2D.FILL_RADIAL else Vector2(0,.5)
	tex.fill_to=Vector2(1,.5)
	return tex

func glow(p:Vector2,r:float,col:Color,stretch:float=1.):
	var size:=Vector2(r*stretch,r)
	draw_texture_rect(disc,Rect2(p-size,2*size),false,col)

func label(text:String,x:float,y:float,size:int,font:Font=KR,col:Color=LITE,align:int=0,shade:float=.0):
	var p:=Vector2(x,y)
	if align!=0:
		p.x-=font.get_string_size(text,ALIGN,-1,size).x*(1. if align>0 else .5)
	p=p.round()
	if shade>0:
		draw_string_outline(font,p+Vector2(0,2),text,ALIGN,-1,size,4,Color(BLACK,shade*col.a))
	draw_string(font,p,text,ALIGN,-1,size,col)

func rule(a:Vector2,b:Vector2,col:Color,width:float=1.):
	draw_line(a,b,col,width,true)

func rhombus(p:Vector2,r:float,c:Color,ratio:float=1.):
	if r<.4 or not Rect2(-r-game.margin,-r*ratio,1600.+game.margin*2.+r*2.,900.+2.*r*ratio).has_point(p):return
	draw_colored_polygon(PackedVector2Array([p+Vector2(-r,0),p-Vector2(0,r*ratio),p+Vector2(r,0),p+Vector2(0,r*ratio)]),c)

func arc(p:Vector2,r:float,col:Color,w:float=1.,start:float=0.,extent:float=TAU):
	if r>.1 and extent>.001:
		draw_arc(p,r,start,start+extent,clampi(roundi(r*extent*.58),10,128),col,w,true)

func star(p:Vector2,r:float,c:Color,turn:float=.0):
	if r<.65 or not Rect2(-r-game.margin,-r,1600.+game.margin*2.+r*2.,900.+2.*r).has_point(p):return
	var v:=PackedVector2Array()
	for j in 8:
		v.append(p+Vector2.from_angle(turn+j*PI*.25)*(r if j%2==0 else r*.19))
	# At the end of a flash the projected tips can be less than one pixel apart.
	if r<2. or Geometry2D.triangulate_polygon(v).is_empty():
		draw_circle(p,r*.67,c,true,-1.,true)
		return
	draw_colored_polygon(v,c)

func seal(p:Vector2,txt:String,s:float):
	var box:=Rect2(p,Vector2(s,s))
	draw_rect(box,Color("dc4023"))
	draw_rect(box.grow(-3.),Color(LITE,.77),false,1.15)
	label(txt,p.x+s/2.,p.y+s*.77,roundi(s*.66),BRUSH,LITE,-1)

func brand(x:float,y:float,s:float=1.):
	var p:=Vector2(x,y)
	for j in [-1.,1.]:
		rule(p+Vector2(-15.,j*7.)*s,p+Vector2(15.,j*7.)*s,Color(GOLD,.84),1.5*s)
		rule(p+Vector2(j*7.,-15.)*s,p+Vector2(j*7.,15.)*s,Color(GOLD,.84),1.5*s)
	draw_circle(p+Vector2(-7,7)*s,8.*s,RED,true,-1.,true)
	draw_circle(p+Vector2(7,-7)*s,8.*s,LITE,true,-1.,true)
	label("HAKUR:ON",x+28*s,y+12*s,roundi(35*s),logo_font,LITE,0,.22)

func brush(p:Vector2,width:float,height:float,c:Color,slant:float=-.03):
	var points:=PackedVector2Array()
	for i in 76:
		var u:=i/75.
		var n:=sin(27.75*i)*cos(8.06*i)
		points.append(p+Vector2(width*u,height*(slant*u-.50+.054*n+.04*sin(6*u))))
	for j in 76:
		var i:=75-j
		var u:=i/75.
		var n:=sin(37.1*i)*cos(4.7*i)
		points.append(p+Vector2(width*u,height*(slant*u+.45+.073*n-.06*sin(5*u))))
	draw_colored_polygon(points,c)
	for j in 31:
		var u:=sin(j*28.7)*.5
		var l:=width*(.07+.1*absf(sin(j*3.76)))
		var pt:=p+Vector2(width,height*(u+slant))
		rule(pt-Vector2(.05*width,0),pt+Vector2(l*(1.-absf(u)),height*.04*cos(j*1.7)),Color(c,c.a*.77),1.+absf(cos(j*.33))*3.)

func button(key:String,rect:Rect2,text:String,hint:String="",primary:bool=false,size:int=23):
	if game.mobile:hint=""
	buttons[key]=rect
	var selected:bool=rect.has_point(game.mouse)
	var color:=RED if primary else Color("0e2529eb")
	if selected:color=color.lightened(.14)
	draw_rect(rect,color)
	draw_rect(rect,Color(GOLD,.94 if selected else .52) if not primary else Color("ff9874"),false,1.)
	var center:=rect.get_center()
	if primary:
		rhombus(rect.position+Vector2(24,rect.size.y*.5),5.,LITE,1.3)
	if hint=="":
		label(text,center.x,center.y+size*.35,size,KR,LITE,-1)
	else:
		label(text,rect.position.x+(43 if primary else 23),center.y+size*.35,size,KR,LITE)
		label(hint,rect.end.x-20,center.y+7,20,EN,LITE if primary else GOLD,1)

func menu():
	var w:float=game.wall
	brand(86,68,1.14)
	label("SEOUL    /    13 MAR 2016",1528,76,20,EN,GOLD,1,.65)
	label("D E E P M I N D    C H A L L E N G E    M A T C H",81,227,19,EN,GOLD,0,.3)
	rule(Vector2(83,246),Vector2(336,246),Color(GOLD,.64))
	rhombus(Vector2(343,246),4.,GOLD)
	label("제 4 국",360,251,18,SERIF,LITE)
	brush(Vector2(81,422),420,15,Color(RED,.77),-.34)
	label("신의 한 수",63,412,177,BRUSH,LITE,0,.25)
	seal(Vector2(553,290),"白",54)
	draw_circle(Vector2(97,488),13.,LITE,true,-1.,true)
	label("이세돌",126,499,34,SERIF)
	label("vs",259,496,27,NUM,GOLD)
	draw_circle(Vector2(326,488),13.,BLACK,true,-1.,true)
	arc(Vector2(326,488),13.,Color(GOLD,.8),1.5)
	label("알파고",353,499,34,SERIF)
	label("180 MOVES      /      120 BPM      /      02:08",83,560,24,EN,PALE)
	button("play",Rect2(82,627,263,74),"연주 시작","ENTER",true,25)
	button("listen",Rect2(359,627,230,74),"자동 연주","A",false,24)
	button("guide",Rect2(82,716,170,55),"조작법","H",false,20)
	button("practice",Rect2(263,716,174,55),"구간 연습","P",false,20)
	button("settings",Rect2(448,716,141,55),"설정","S",false,20)
	var best:int=game.scores[int(game.strict)]
	label("BEST   %07d    /    %s"%[best,"EXPERT" if game.strict else "NORMAL"],84,843,19,EN,Color(PALE,.91))
	var p:Vector2=game.table.point(77)
	glow(p,112,Color(GOLD,.48))
	arc(p,33+4*cos(w*2.),GOLD,2.)
	for i in 4:
		arc(p,43.,Color(LITE,.9),2.,w*.4+i*PI/2,.68)
	star(p+Vector2.from_angle(w*.4)*43,10,LITE)
	rule(p+Vector2(26,26),p+Vector2(65,163),GOLD,1.4)
	rule(p+Vector2(65,163),p+Vector2(184,163),GOLD,1.4)
	brush(p+Vector2(62,139),114,39,Color(BLACK,.94))
	label("78   /   L11",p.x+76,p.y+147,26,EN,GOLD)
	button("quit",Rect2(1444,814,96,46),"종료","",false,18)

func panel(title:String,eng:String):
	draw_rect(Rect2(-game.margin,0,1600+2*game.margin,900),Color(BLACK,.41))
	var r:=Rect2(331,99,938,700)
	draw_rect(r,Color("07191bf5"))
	draw_rect(r,Color(GOLD,.76),false,1.5)
	for x in [331,1269]:
		for y in [99,799]:
			rhombus(Vector2(x,y),5,GOLD)
	label(eng,401,174,20,EN,GOLD)
	label(title,395,255,78,BRUSH,LITE)
	rule(Vector2(400,279),Vector2(1199,279),Color(GOLD,.42))
	button("back",Rect2(1089,175,110,54),"닫기","",false,20)

func help():
	panel("조작법","HOW TO PLAY")
	var lines=[
		["탭","고리가 돌에 닿을 때 그 교차점을 터치합니다."],
		["동시","이어진 두 점을 두 손가락으로 동시에 누릅니다." if game.mobile else "두 점을 함께 누릅니다. 마우스는 우클릭한 채 한 점을 클릭합니다."],
		["홀드","고리가 닿을 때 누르고 금빛 테두리가 다 찰 때까지 유지합니다."],
		["슬라이드","화살표 꼬리에서 시작해 박자에 맞춰 끝의 돌까지 끕니다."]]
	for i in 4:
		var y:=342+i*70
		gesture_icon(i,Vector2(429,y-9))
		label(lines[i][0],483,y,23,SERIF,GOLD)
		label(lines[i][1],600,y,20,KR,LITE)
	rule(Vector2(400,600),Vector2(1199,600),Color(GOLD,.33))
	if game.mobile:
		label("주황 고리는 흑돌, 민트 고리는 백돌입니다. 두 점이 이어지면 두 손가락을 사용하세요.",400,648,21,KR,GOLD)
		button("play",Rect2(959,690,239,64),"연주 시작","",true,22)
		return
	label("키보드   흑 D  ·  백 K  ·  동시 D + K  ·  슬라이드는 해당 키를 누른 채 끝에서 SPACE",400,648,20,KR,PALE)
	label("일시정지  ESC       다시 시작  R       전체 화면  F11",400,729,19,KR,PALE)
	button("play",Rect2(959,690,239,64),"연주 시작","ENTER",true,22)

func gesture_icon(i:int,p:Vector2):
	var phase:=0.5 if game.reduced else fposmod(game.wall*.8,1.)
	var c:=JADE if i in [1,2] else RED
	rule(p-Vector2(37,0),p+Vector2(37,0),Color(PALE,.47))
	rule(p-Vector2(0,24),p+Vector2(0,24),Color(PALE,.47))
	if i==3:
		rule(p-Vector2(28,0),p+Vector2(28,0),GOLD,3.)
		for dy in [-8.,8.]:rule(p+Vector2(19,dy),p+Vector2(28,0),GOLD,3.)
		p.x+=-28.+56.*phase
	if i==1:
		draw_circle(p-Vector2(19,0),13.,BLACK,true,-1.,true)
		arc(p-Vector2(19,0),15.,RED,3.)
		p.x+=19
	draw_circle(p,13.,LITE if i in [1,2] else BLACK,true,-1.,true)
	arc(p,15.,c,3.)
	if i==0:arc(p,15.+12.*(1.-phase),c,2.)
	if i==2:arc(p,22.,GOLD,4.,-PI/2,phase*TAU)

func practice():
	panel("구간 연습","PRACTICE")
	for i in 9:
		var x:=402+int(i%3)*271
		var y:=316+floori(i/3.)*115
		button("act"+str(i),Rect2(x,y,252,95),"%02d    %s"%[i+1,game.NAMES[i]],clock(game.STARTS[i]),false,21)
	label("해당 국면의 기보부터 이어집니다. 연습 기록은 저장되지 않습니다.",401,723,21,KR,PALE)

func settings():
	panel("연주 설정","OPTIONS")
	for i in 4:
		var y:=339+i*94
		label(["음량","판정 보정","화면 움직임","판정 난이도"][i],402,y+4,26,SERIF,LITE)
		if i<2:
			button(["down","earlier"][i],Rect2(857,y-34,60,60),"−")
			button(["up","later"][i],Rect2(1136,y-34,60,60),"+")
			label(("%d%%"%game.volume) if i==0 else ("%+d ms"%game.offset),1026,y+7,31,EN,GOLD,-1)
		else:
			button(["motion","strict"][i-2],Rect2(857,y-34,339,60),("최소화" if game.reduced else "역동적") if i==2 else ("정밀   ±105 ms" if game.strict else "일반   ±160 ms"),"",false,22)
	label("보정값이 커지면 노트가 먼저 옵니다. 난이도와 보정은 새 연주부터 적용됩니다.",402,729,20,KR,PALE)

func pause():
	draw_rect(Rect2(-game.margin,0,1600+2*game.margin,900),Color(BLACK,.69))
	label("P A U S E",800,219,23,EN,GOLD,-1)
	label("일시정지",800,330,105,BRUSH,LITE,-1)
	for i in 4:
		button(["pause","retry","settings","home"][i],Rect2(614,387+84*i,372,65),["이어 하기","다시 시작","설정","첫 화면"][i],["ESC","R","",""][i],i==0)

func result():
	brand(85,74,1.)
	label("제 4 국     /     백 불계승",83,175,27,SERIF,GOLD)
	label("신의 한 수",67,286,120,BRUSH,LITE)
	var status:String="자동 연주" if game.auto else "구간 연습" if game.training>=0 else "정밀" if game.live_strict else "일반"
	if game.replay:status="터치 시연"
	label(status+"    ·    "+("풀 콤보" if game.stats[3]==0 else "연주 종료"),88,331,21,KR,PALE)
	label(game.rank_name(),76,501,174,NUM,GOLD)
	label("%07d"%game.score(),298,448,84,NUM,LITE)
	label("%.2f%%      /      MAX COMBO    %d"%[game.accuracy()*100,game.high],302,496,27,EN,GOLD)
	rule(Vector2(86,541),Vector2(633,541),Color(GOLD,.46))
	for i in 4:
		var x:=87+i*142
		label(MARKS[i],x,591,23,EN,GRADES[i])
		label(str(game.stats[i]),x,645,48,NUM,LITE)
	button("retry",Rect2(86,724,255,69),"다시 연주","R",true)
	button("home",Rect2(356,724,255,69),"첫 화면","ENTER")
	label("180수   ·   이세돌 9단 승",1513,81,22,SERIF,GOLD,1,.68)

func clock(t:float)->String:
	return "%02d:%02d"%[floori(t/60.),floori(fmod(t,60.))]
