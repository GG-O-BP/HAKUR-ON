// SPDX-License-Identifier: MPL-2.0
shader_type canvas_item;
render_mode unshaded;
uniform sampler2D other : source_color,filter_linear_mipmap;
uniform float crop_y = 1.;
uniform float crossfade;
uniform float song;
uniform float pulse;
uniform float rush;
uniform float flash;
uniform float serenity;
uniform float cover;
uniform float shift;
uniform float split;
uniform float eclipse;
uniform float ink;
uniform float bank;
uniform float air;
uniform vec2 parallax;
float rand(vec2 p){
 vec3 v=fract(vec3(p.xyx)*vec3(.1031,.11369,.13787));
 v+=dot(v,v.yzx+19.19);
 return fract((v.x+v.y)*v.z);
}
void fragment(){
 vec2 xy=UV-.5;
 float r=length(xy);
 vec2 uv=xy*(.937+sin(song*.31)*.013-rush*.056-pulse*.006)+vec2(.50+.019*sin(song*.32),.50+.012*cos(song*.44));
 uv.y=(uv.y-.5)*crop_y+.5;
 float cs=cos(bank),sn=sin(bank);
 uv=mat2(vec2(cs,sn*1.7778),vec2(-sn*.5625,cs))*(uv-.5)*(1.-air*.21-abs(sn)*1.22)+.5;
 uv+=parallax;
 float cut=sin(uv.y*48.+uv.x*4.)*.03+sin(uv.y*9.-uv.x*13.)*.092+sin(uv.y*156.+uv.x*20.)*.009;
 float front=1.-smoothstep(crossfade*1.62-.46,crossfade*1.62-.12,uv.x+cut);
 float s=split*.012*(.8+rand(vec2(0.,floor(uv.y*65.))));
 vec3 a=texture(TEXTURE,uv).rgb;
 vec3 b=texture(other,uv).rgb;
 vec3 c=mix(a,b,front);
 if(split>.01){
   c.r=mix(texture(TEXTURE,uv+vec2(s,0.)).r,texture(other,uv+vec2(s,0.)).r,front);
   c.b=mix(texture(TEXTURE,uv-vec2(s,0.)).b,texture(other,uv-vec2(s,0.)).b,front);
 }
 vec3 night=vec3(.011,.049,.061);
 float v=smoothstep(.24,.74,r);
 float grad=smoothstep(.18,.54,abs(xy.x));
 float shade=clamp(.1+.18*v+.08*grad+serenity*.31+eclipse*.55+ink*.32,0.,1.);
 shade+=.48*smoothstep(.72,1.,UV.y)+.52*smoothstep(.24,-.02,UV.y);
 shade+=cover*(1.-smoothstep(.08,.62,UV.x))*.68;
 shade+=.37*grad*(1.-cover)*(.6+.4*cos(xy.y*11.));
 vec3 luma=vec3(dot(c,vec3(.28,.55,.17)));
 c=mix(c,luma*vec3(.55,.80,.91),shift);
 c=mix(c,night,clamp(shade,0.,.94));
 c*=1.-ink*.56;
 vec3 mist=vec3(.97,.66,.39);
 c+=mist*air*(.16+.06*cos(song*2.))*exp(-pow((xy.y+.19+sn*xy.x)*6.,2.));
 c+=flash*vec3(.82,.64,.44)*(1.-v*.58);
 c+=vec3(1.,.78,.41)*max(0.,1.-abs(front-.5)*2.)*.22;
 c+=(rand(FRAGCOORD.xy)-.5)*.022;
 COLOR=vec4(c,1.);
}
