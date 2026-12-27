// SPDX-License-Identifier: MPL-2.0
shader_type spatial;
render_mode unshaded, fog_disabled;
uniform bool white;
uniform float flatness=0.;
uniform vec3 reflection : source_color;
uniform float beat=0.;
varying vec3 local;
void vertex(){local=VERTEX;}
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
   c=mix(vec3(.62,.57,.49),vec3(1.,.994,.918),pow(diff,.64));
   c+=stripe*.009+spec*.06+reflection*rim*.25;
   c=mix(c,vec3(1.,.964,.853),flatness*.74);
   c*=1.-.39*smoothstep(.43,.90,rim);
 }else{
   c+=reflection*(.09+beat*.12)*rim+spec*.088+glint*.092;
   c=mix(c,vec3(.028,.049,.058),flatness*.67);
   c+=vec3(.31,.33,.32)*smoothstep(.6,1.,rim);
 }
 ALBEDO=c;
}
