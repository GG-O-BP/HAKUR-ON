// SPDX-License-Identifier: MPL-2.0
// Angular distance fields, drawn between the world and the touch guides.
// The origin follows the live 3-D projection even on a rapidly banking shot.
shader_type canvas_item;
render_mode unshaded;
uniform float age;
uniform float kind;
uniform float theme;
uniform float variant;
uniform float power;
uniform float aspect;
uniform vec2 origin;
uniform vec3 tint : source_color;
const float T=6.2831853;
float hash(float n){return fract(sin(n*74.61+5.21)*13234.91);}
float noise(vec2 p){
 vec2 u=fract(p); u=u*u*(3.-u*2.);
 vec2 i=floor(p);
 float n=i.x+i.y*137.;
 return mix(mix(hash(n),hash(n+1.),u.x),mix(hash(n+137.),hash(n+138.),u.x),u.y);
}
float band(float x,float w){return 1.-smoothstep(w,w+.0022,abs(x));}
float fire(float x,float strength){return 1./(1.+strength*abs(x));}
vec2 spin(vec2 p,float a){return mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)))*p;}
float edge(float x){return abs(fract(x)-.5);}
float polygon(float a,float n){return cos((fract(a*n/T+.5)-.5)*T/n);}
void fragment(){
 vec2 v=(UV-origin)*vec2(aspect,1.);
 float r=max(.0001,length(v));
 float a=atan(v.y,v.x+.00001);
 float u=max(0.,age);
 float time=age;
 float swell=smoothstep(-1.24,-.04,age);
 float gate=smoothstep(0.,.04,age);
 float giant=step(1.5,kind);
 float duration=mix(.60,theme==4.?1.94:1.55,giant);
 float life=(1.-smoothstep(duration*.41,duration,u))*power;
 float start=1.-exp(-u*6.9);
 float zone=(.11+start*.60)*mix(.58,1.,giant);
 float d=r/zone;
 float hit=exp(-u*9.)*gate;
 float pre=(1.-gate)*swell*giant;
 vec3 hot=mix(tint,vec3(1.),.37);
 float seed=floor(a*74.)+variant;
 float jet=pow(hash(seed),4.);
 float ray=jet*(.5+.5*sin(r*23.-u*28.+seed));
 float beam=fire(v.y+.022*sin(v.x*5.+age),175.)*(1.-smoothstep(.1,1.,abs(v.x)));
 float shock=fire(r-.025-start*.68,175.);
 vec3 col=vec3(.0);
 float opacity=0.;
 if(pre>.001){
   float lens=pow(max(0.,1.-r*.98),3.);
   float sink=.08+(.83-swell*.74);
   float spokes=pow(abs(cos(a*17.+r*1.4-time)),15.);
   vec3 charge=tint*(spokes*.16+1.1*fire(r-sink,142.)+ray*.32+beam*.53+.12*lens);
   col=charge*pre;
   opacity=pre*(.28+.36*smoothstep(.05,.89,r));
 }
 if(age>=0.){
   vec3 light=vec3(0.);
   float solid=0.;
   if(theme==1.){
     // Stepped gold and ebony keys open into two opposed concert fans.
     float angle=a-u*.46+.51*exp(-u*4.)+variant;
     float s=angle*52./T;
     float key=hash(floor(s));
     float end=.87+.16*sin(floor(s)*1.58+u*6.)+.14*key;
     float shell=smoothstep(.20,.23,d)*(1.-smoothstep(end,end+.014,d));
     float aperture=smoothstep(.025,.35,abs(cos(angle*1.5)))*shell;
     float ivory=step(edge(s),.465);
     float ebony=1.-step(.28,edge(s+.5));
     float black=ebony*step(.5,mod(floor(s+.5),3.))*smoothstep(.51,.54,d);
     float brass=pow(.5+.5*cos(d*23.-u*5.),3.);
     light=mix(vec3(.065,.011,.005),mix(vec3(1.,.48,.055),vec3(1.,.99,.81),.26+brass*.64),ivory*(1.-black))*aperture;
     float track=band(d-.186,.003)+band(d-.205,.004)+band(d-end,.006)*shell;
     float flare=fire(d-.187,57.)+.65*fire(d-.95,64.);
     float ribbon=fire(abs(v.y+.082*sin(v.x*8.-u*6.)*abs(v.x))-.06*v.x,194.);
     light+=vec3(1.,.56,.108)*(track+flare*.78+1.4*ribbon);
     solid=aperture*.83;
   }
   if(theme==2.){
     // A five-sided accelerator. Rings approach the lens in depth order.
     float twist=a+time*1.5-.50*log(.06+r)+variant;
     float speed=3.*u+start*2.;
     float lane=floor(a*59.+variant);
     float depth=1.2/(.18+d)+speed;
     float streak=pow(1.-edge(depth*.85+hash(lane))*2.,4.);
     float speedlines=streak*pow(hash(lane),3.);
     vec3 purple=vec3(.65,.045,1.);
     float plasma=cos(twist*5.)*.5+.5;
     vec3 gas=mix(purple,vec3(.05,.96,1.),plasma);
     float clouds=noise(spin(v,twist*.24)*7.+u*3.);
     light=gas*(.41*clouds+speedlines*1.6)*smoothstep(.10,.73,d);
     for(int i=0;i<5;i++){
       float ix=float(i);
       float p=fract(ix*.2-u*.69);
       float h=d*polygon(a+variant+ix*.14+time*.74,5.)-.14/(p+.05);
       light+=mix(gas,vec3(1.),.42)*(1.-p)*(.76*band(h,.005)+fire(h,83.)*.87);
     }
     light+=vec3(.25,.9,1.)*beam*2.;
     solid=.56*smoothstep(.02,.5,d);
   }
   if(theme==3.){
     // Rose window: petals, brass lead, revolving escapement and glass.
     float phi=a+variant+(mod(variant,2.)<1.?-1.:1.)*(.65*u+.19*start);
     float n=12.;
     float petal=polygon(phi,n);
     float petals=abs(sin(phi*6.));
     float b=length(vec2(d-.51,d*petals*.57));
     float arc=b-.34;
     float inner=d-.39-.11*cos(phi*6.+u);
     float lace=min(min(abs(arc),abs(d*petal-.892)),min(abs(inner),abs(d-.968)));
     float edge1=abs(fract(phi*12./T+.5)-.5);
     float glass=smoothstep(.18,.25,d)*(1.-smoothstep(.89,.96,d));
     float tile=hash(floor(phi*12./T)+floor(8.*b));
     vec3 gem=mix(vec3(.34,.006,.10),vec3(.98,.26,.39),tile);
     gem=mix(gem,vec3(.145,.07,.48),step(0.,arc)*.83);
     gem+=vec3(.35,.22,.1)*noise(v*53.);
     float rim=fire(lace,96.)+band(lace,.003)*.62;
     float ticks=band(edge((a-u*.2)*60./T),.032)*band(d-1.048,.055);
     light=gem*glass+vec3(1.,.78,.42)*(ticks+rim+fire(edge1*d,122.)*glass*.63);
     light+=tint*fire(d-.65,7.)*.29;
     solid=.77*glass;
   }
   if(theme==4.){
     // Silver ink blooms through red silk. A single brush cut crosses the grid.
     vec2 w=spin(v,-.64-variant*.1);
     float stain=.62*noise(w*6.-time*.3)+.29*noise(w*25.)+.12*noise(w*112.);
     float brush=(w.y-.071*sin(5.*w.x+u*.7))*1.2;
     float slash=1.-smoothstep(.0,.022,abs(brush)-(.035+.144*stain)*max(.0,1.-abs(w.x)*.74));
     float ink=smoothstep(.27,.31,stain+.17*sin(a*6.+d*2.)-d*.257);
     float silk=1.-smoothstep(.74,1.4,d-stain*.45);
     vec3 paper=vec3(.992,.90,.72)*(.83+.17*stain);
     light=mix(paper,vec3(.022,.089,.12),ink)*silk;
     light=mix(light,vec3(.83,.064,.012)*(.67+.46*stain),slash);
     float cut=fire(brush,154.);
     float corona=fire(d-.45+.03*sin(a*19.),69.);
     light+=vec3(1.,.69,.27)*(cut+corona*.9+ray*.53);
     solid=max(silk*.79,slash*.89);
   }
   if(theme==5.){
     // Fault lines run along ridged angular noise, branching at five contacts.
     vec2 loc=v*(2.3+.4*cos(time*4.));
     float rock=noise(loc*3.+u)+.38*noise(loc*11.)+.13*noise(loc*29.);
     float ang=a*9./T+variant+.33*rock+.07*sin(d*16.+a*5.);
     float shards=edge(ang);
     float fault=shards*(.27+.72*r);
     float second=abs(fract(ang*1.62+.56*rock+d*.64)-.5)*(.18+.61*r);
     float vein=min(fault,second+.003);
     float wall=1.-smoothstep(.86,1.55,d-.39*rock);
     float split=fire(vein,79.)*wall;
     float flow=fire(d-.62+.27*rock,12.);
     float core=pow(max(0.,1.-d*1.86+rock*.34),3.);
     vec3 lava=vec3(1.,.137,.015)*split*2.7+vec3(1.,.76,.12)*pow(split,3.)*1.9;
     light=lava+vec3(1.,.28,.042)*(flow*rock+core*1.8+jet*.44)*wall;
     light+=vec3(.125,.056,.051)*rock*wall;
     solid=.74*wall*(1.-smoothstep(.68,1.26,d));
   }
   float radius=1.-smoothstep(.85,1.8,d);
   light+=hot*(shock*.91+1.34*hit+.66*ray*radius)*(.26+.48*giant);
   light+=hot*fire(r,27.)*start*1.36;
   float mask=giant==1.?1.:radius;
   // Open the centre behind the propagating wave. Let the actual stones reappear.
   float cleared=smoothstep(.115,theme==4.?.81:.63,u)*(1.-smoothstep(.16,.7,r));
   float fade=1.-smoothstep(.28,theme==4.?1.84:1.21,u);
   float alpha=gate*mask*life*(giant==1.?.90:.40)*(1.-.85*cleared)*(.36+.64*fade);
   light*=1.-.24*giant;
   if(theme==5.) light*=.90;
   if(theme==3.)light*=vec3(.84,.75,1.);
   float brightest=max(max(light.r,light.g),light.b);
   opacity+=max(solid,min(1.,brightest*1.38))*alpha;
   col+=light*alpha;
 }
 COLOR=vec4(clamp(col/max(.001,opacity),vec3(0.),vec3(1.)),clamp(opacity,0.,1.));
}
