shader_type spatial;
uniform vec4 concrete : source_color=vec4(.19,.22,.25,1);
uniform vec4 window_light : source_color=vec4(.8,.62,.32,1);
uniform float night_factor : hint_range(0,1)=.65;
varying vec3 local;
void vertex(){local=VERTEX;}
void fragment(){
 vec2 g=UV*vec2(8.0,12.0); vec2 cell=fract(g);
 float frame=step(.16,cell.x)*step(.13,cell.y)*step(cell.x,.84)*step(cell.y,.88);
 float lit=frame*step(.5,fract(floor(UV.x*8.0)*.37+floor(UV.y*12.0)*.61));
 ALBEDO=mix(concrete.rgb,window_light.rgb*(.55+night_factor),frame);
 EMISSION=window_light.rgb*lit*night_factor*.55;
 ROUGHNESS=mix(.88,.24,frame);
}
