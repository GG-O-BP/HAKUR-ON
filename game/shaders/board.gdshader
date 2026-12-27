// SPDX-License-Identifier: MPL-2.0
shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
uniform vec3 pigment : source_color = vec3(.035,.18,.18);
uniform vec3 inlay : source_color = vec3(.82,.78,.54);
uniform vec3 shine : source_color = vec3(.30,.70,.55);
uniform float song;
uniform float paper;
uniform float veil;
uniform float pulse;
uniform float rift;
uniform float focus;
uniform vec2 impact;
uniform float age;
uniform vec2 wedge;
uniform float flare;
uniform float air;
uniform float boom;
uniform vec2 next_point;
uniform float beacon;
uniform vec3 target_light;
uniform float pressure;
uniform float speed;
float grain(vec2 p){
 vec3 p3=fract(vec3(p.xyx)*vec3(.1031,.11369,.13787));
 p3+=dot(p3,p3.yzx+19.19);
 return fract((p3.x+p3.y)*p3.z);
}
float line(float d,float r,float w){
 return 1.-smoothstep(r-w,r+w,abs(d));
}
float shape(vec2 p){
 return max(abs(p.x),abs(p.y));
}
void fragment(){
 vec2 p=(UV-.5)*19.84;
 float w=clamp(fwidth(p.x)+fwidth(p.y),.035,.22)*.46;
 float edge=shape(p);
 vec2 a=abs(p);
 float noise=grain(UV*1248.);
 float d=distance(p,impact);
 float ring=exp(-3.2*age)*line(d-age*15.,.09,.09);
 float flow=sin(p.x*5.+.7*sin(p.y*.7)+.4*cos(p.x*9.+p.y*.6));
 float fibers=sin(p.x*91.+flow*3.+sin(p.y*2.+p.x*7.)*1.2);
 float shimmer=smoothstep(-.78,1.,cos(p.x*.32+p.y*.35+song*.6));
 vec3 bg=pigment*(.93+.032*flow+.018*fibers+.105*(noise-.5)+.12*shimmer);
 vec3 gold=vec3(.84,.61,.30)*(1.+.16*cos(p.x+p.y+song)+noise*.1);
 float radius=length(p);
 float pattern=length(vec2(mod(p.x+1.5*floor(p.y/1.5),3.)-1.5,mod(p.y,1.5)));
 float wave=line(fract(pattern*3.)-.5,.038,.044);
 bg=mix(bg,shine,.036*wave*smoothstep(5.,10.,edge));
 bg+=shine*(.032+.05*pulse)*max(0.,1.-radius*.074);
 bg*=1.-.26*smoothstep(8.,9.65,edge);
 bg+=shine*.16*exp(-1.5*d)*exp(-3.*age);
 // shear a strip between two diagonals in the 79th move's aftershock
 float fault=p.x+p.y*.58+.10*sin(p.y*7.);
 vec2 s=p;
 s.x+=sign(fault)*rift*(.27+.08*sin(p.y*18.));
 vec2 dist=abs(s-round(s));
 float grid=line(min(dist.x,dist.y),.0135,w*.67)*(1.-smoothstep(9.,9.+w,edge));
 float boundary=line(edge-9.,.024,w);
 float stars=line(length(mod(p+vec2(3.),vec2(6.))-3.),.102,w)*(1.-step(9.04,edge));
 float glint=pow(max(0.,cos(s.y*.46+s.x*.28+song*1.8)),18.);
 vec3 ink=mix(inlay,shine,.3*glint);
 float speckle=grain(floor(UV*1200.));
 float fibers2=.03*flow+.013*fibers+.057*(speckle-.5);
 vec3 birch=vec3(.76,.61,.41)*(1.+fibers2+.06*shimmer);
 float cloud=sin(p.x*.38+song*.33)+cos(p.y*.85+flow*.1);
 birch-=vec3(.045,.031,.023)*abs(cloud);
 float smoke=1.-smoothstep(.55,1.5,abs(cloud));
 birch+=vec3(.082,.096,.096)*smoke;
 bg=mix(bg,birch,paper);
 ink=mix(ink,vec3(.064,.066,.045),paper);
 bg=mix(bg,ink,max(max(grid*(.57+paper*.29),stars),boundary*.77));
 float sheet=abs(p.x-1.2*p.y-45.*(fract(song*.5)-.5));
 bg+=vec3(.95,.68,.22)*veil*grid*exp(-sheet*.81);
 bg+=shine*ring*.54;
 bg+=vec3(1.,.73,.32)*rift*line(fault,.03,w)*.95;
 bg+=shine*grid*pulse*.15;
 bg+=vec3(1.,.84,.49)*flare*exp(-.8*distance(p,wedge));
 float outer=step(9.54,edge);
 vec3 trim=mix(vec3(.022,.054,.057),gold,.09*flow+.15);
 bg=mix(bg,trim,outer);
 float fillet=max(max(line(edge-9.46,.012,w),line(edge-9.59,.027,w)),line(edge-9.85,.044,w));
 vec2 corn=abs(a-vec2(9.58));
 float knot=line(corn.x+corn.y-.20,.024,w);
 float fine=max(knot,line(corn.x+corn.y-.11,.015,w));
 float bead=line(mod(a.x+a.y+.04,.19)-.095,.023,w)*line(edge-9.73,.02,w);
 bg=mix(bg,gold,max(max(fillet,fine),bead*.5));
 bg=mix(bg,bg*.36,focus*smoothstep(.8,6.,distance(p,wedge)));
 // Illuminate the next intersection on the wood itself, under the input glyph.
 float proximity=length(p-next_point);
 float halo=line(proximity-.72-.055*sin(song*12.),.021,w);
 float sun=exp(-.73*proximity);
 bg*=1.-.48*pressure*smoothstep(1.75,6.1,proximity);
 bg+=beacon*target_light*(sun*.34+halo*.7+grid*sun*.29);
 float fog=air*smoothstep(boom*.94,boom+8.,-VERTEX.z);
 float horizon=line(-VERTEX.z-boom-3.4,.6,1.5);
 vec3 sky=shine*.44+vec3(.054,.075,.11);
 bg=mix(bg,sky,fog*.89);
 bg+=air*vec3(.94,.73,.36)*horizon*.066;
 // Stagger gold reflections across the grid, in the moving plane.
 float stripe=abs(fract((p.x+.27*p.y)*.15-song*.73)-.5);
 bg+=air*speed*grid*ink*exp(-stripe*43.)*.76;
 ALBEDO=bg;
}
