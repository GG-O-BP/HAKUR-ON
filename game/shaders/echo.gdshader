// SPDX-License-Identifier: MPL-2.0
shader_type canvas_item;
render_mode unshaded;
uniform float bass;
uniform float rush;
uniform float wash;
uniform float spin;
uniform vec2 center;
uniform vec2 velocity;
uniform float air;
uniform float speed;
uniform float focus;
uniform float cut;
uniform float roll;
uniform float print_ink;
uniform float storm;
uniform float cinders;
void fragment(){
 vec2 d=UV-center;
 vec4 src=texture(TEXTURE,UV);
 vec3 light=src.rgb;
 vec2 v=UV-.5;
 float rim=smoothstep(.19,.65,length(v*vec2(1.18,1.)));
 if(rim*speed>.008){
   // Streak only the outskirts. Do not displace the projected note.
   vec2 drift=(velocity*.36+vec2(-v.y,v.x)*roll*1.42+v*.91)*rim*speed*.032;
   vec3 streak=vec3(0.);
   for(int j=1;j<=5;j++){
     vec2 step_uv=drift*float(j)*.20;
     streak+=texture(TEXTURE,UV-step_uv).rgb;
   }
   light=mix(light,streak*.2,.84*rim*speed);
   light.r=mix(light.r,texture(TEXTURE,UV-drift*.44).r,rim*speed*.66);
   light.b=mix(light.b,texture(TEXTURE,UV+drift*.44).b,rim*speed*.62);
 }
 if(cut>.02){
   float slice=sin(floor(UV.y*73.)*412.67)*.044*cut;
   light.r=mix(light.r,texture(TEXTURE,UV+vec2(slice,0.)).r,.58*cut);
   light.b=mix(light.b,texture(TEXTURE,UV-vec2(slice,0.)).b,.53*cut);
 }
 light*=1.-rim*(.27*air+.42*focus);
 if(rush>.02){
   float intensity=.00055*rush;
   vec3 glow=vec3(0.);
   for(int i=1;i<=5;i++){
     float p=float(i);
     vec2 point=UV+(d*intensity*p*p);
     vec4 h=texture(TEXTURE,point);
     glow+=h.rgb*max(0.,dot(h.rgb,vec3(.35))-.22)*h.a;
   }
   light+=glow*rush*.115;
 }
 if(wash>.0){
   float luminance=dot(light,vec3(.25,.60,.15));
   float k=clamp(luminance*.92+.19,0.,1.);
   light=mix(light,mix(vec3(.025,.046,.084),vec3(.96,.86,.61),k),wash);
 }
 light*=1.+.055*bass;
 float r=length(d*vec2(1.778,1.));
 light+=vec3(.86,.47,.11)*smoothstep(.025,0.,abs(r-spin))*.33*(1.-spin);
 // Paper for the stretched call-and-response, then blue enamel for the double-time.
 if(print_ink>0.){
   float l=dot(light,vec3(.25,.61,.14));
   vec3 paper=mix(vec3(.04,.055,.062),vec3(.81,.69,.47),smoothstep(.06,.38,l));
   paper=mix(paper,vec3(.99,.978,.95),smoothstep(.46,.74,l));
   paper=mix(paper,vec3(.79,.12,.07),smoothstep(.08,.24,light.r-light.b));
   light=mix(light,paper,print_ink*.88);
 }
 if(storm>0.){
   float l=dot(light,vec3(.22,.65,.13));
   vec3 frost=mix(vec3(.024,.047,.13),vec3(.14,.88,1.),smoothstep(.055,.68,l));
   frost=mix(frost,vec3(.94,.94,1.),smoothstep(.6,.88,l));
   light=mix(light,frost,storm*.79);
 }
 if(cinders>0.){
   float l=dot(light,vec3(.22,.65,.13));
   light=mix(light,vec3(.10,.06,.04)*l+light*vec3(.41,.36,.34),cinders*.92);
 }
 COLOR=vec4(light,src.a);
}
