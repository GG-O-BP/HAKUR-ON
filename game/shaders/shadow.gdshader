// SPDX-License-Identifier: MPL-2.0
shader_type spatial;
render_mode blend_mix,unshaded,cull_disabled,depth_draw_never,fog_disabled;
void fragment(){
 float r=distance(UV,vec2(.5))*2.;
 ALBEDO=vec3(.008,.004,.001);
 ALPHA=.7*(1.-smoothstep(.43,1.,r));
}
