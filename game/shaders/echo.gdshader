// SPDX-License-Identifier: MPL-2.0
shader_type canvas_item;
render_mode unshaded;
uniform float bass;
uniform float rush;
uniform float wash;
uniform float spin;
uniform vec2 center;
void fragment(){
 vec2 d=UV-center;
 vec4 src=texture(TEXTURE,UV);
 vec3 light=src.rgb;
 if(rush>.02){
   float intensity=.00055*rush;
   vec3 glow=vec3(0.);
   for(int i=1;i<=5;i++){
     float p=float(i);
     vec2 point=UV+(d*intensity*p*p);
     vec4 h=texture(TEXTURE,point);
     glow+=h.rgb*max(0.,dot(h.rgb,vec3(.35))-.22)*h.a;
   }
   light+=glow*rush*.19;
 }
 if(wash>.0){
   float luminance=dot(light,vec3(.25,.60,.15));
   float k=clamp(luminance*.92+.19,0.,1.);
   light=mix(light,mix(vec3(.025,.046,.084),vec3(.96,.86,.61),k),wash);
 }
 light*=1.+.055*bass;
 float r=length(d*vec2(1.778,1.));
 light+=vec3(.86,.47,.11)*smoothstep(.025,0.,abs(r-spin))*.33*(1.-spin);
 COLOR=vec4(light,src.a);
}
