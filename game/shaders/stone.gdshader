// SPDX-License-Identifier: MPL-2.0
shader_type spatial;
render_mode unshaded, fog_disabled;
uniform bool white;
uniform float flatness=0.;
uniform vec3 reflection : source_color;
uniform float beat=0.;
uniform float height;
uniform float boom;
uniform float air;
uniform float special;
uniform vec2 mark;
varying vec2 station;
varying vec3 local;
void vertex(){local=VERTEX;station=MODEL_MATRIX[3].xy;}
void fragment(){
 vec3 n=normalize(NORMAL);
 vec3 l=normalize(vec3(-.41,.67,.68));
 float diff=clamp(dot(l,n),0.,1.);
 float rim=pow(1.-max(0.,n.z),1.55);
 vec3 c=mix(vec3(.011,.019,.027),vec3(.123,.148,.163),diff*diff);
 float spec=pow(max(0.,dot(n,normalize(l+vec3(0,0,1)))),21.);
 float glint=smoothstep(.90,.98,dot(n,normalize(vec3(-.25,.46,.85))));
 float stripe=sin(local.y*210.+sin(local.x*7.)*2.);
 if(white){
   c=mix(vec3(.44,.395,.32),vec3(.977,.945,.865),pow(diff,.81));
   c+=stripe*.016+spec*.082+reflection*rim*.19;
   c=mix(c,vec3(1.,.964,.853),flatness*.74);
   c*=1.-.39*smoothstep(.43,.90,rim);
 }else{
   c+=reflection*(.09+beat*.12)*rim+spec*.088+glint*.092;
   c=mix(c,vec3(.028,.049,.058),flatness*.67);
   c+=vec3(.31,.33,.32)*smoothstep(.6,1.,rim);
 }
 // The changing horizon is reflected in the lacquer as the camera banks.
 float approach=1.-smoothstep(.3,.95,height/boom);
 vec3 w=normalize((INV_VIEW_MATRIX*vec4(n,0.)).xyz);
 float sky=smoothstep(-.02,.48,w.z);
 float streak=pow(max(0.,1.-abs(w.z-.70)*6.),2.)*smoothstep(.12,.81,w.y+.38);
 float hot=pow(max(0.,dot(n,normalize(vec3(.16,.64,.76)))),38.);
 c*=mix(vec3(.36,.44,.52),vec3(1.),.19+.81*sky);
 c+=vec3(.94,.76,.49)*(streak*.185+hot*.36)*(.38+approach*.62);
 c+=reflection*.36*rim;
 float fog=air*smoothstep(boom*.98,boom+9.,-VERTEX.z);
 c=mix(c,reflection*.48+vec3(.054,.065,.09),fog*.86);
 float diffZ=abs((-VERTEX.z)/boom-1.);
 c*=1.-special*.63*smoothstep(.4,3.5,distance(station,mark));
 c*=1.-.24*air*smoothstep(.23,.74,diffZ);
 ALBEDO=c;
}
