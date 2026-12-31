shader_type spatial;
uniform vec4 deep_color : source_color=vec4(.015,.16,.28,1);
uniform vec4 shallow_color : source_color=vec4(.04,.48,.56,1);
uniform float wave_height=.22;
uniform float wave_speed=1.2;
varying vec3 wp;
void vertex(){
 vec3 p=VERTEX; p.y+=sin((p.x+TIME*wave_speed)*.09)*wave_height;
 p.y+=cos((p.z*1.2-TIME*.8)*.09)*wave_height*.55;
 VERTEX=p; wp=(MODEL_MATRIX*vec4(p,1)).xyz;
}
void fragment(){
 float wave=sin(wp.x*.12+TIME)*cos(wp.z*.1-TIME*.7);
 float foam=smoothstep(.72,.95,wave);
 float fresnel=pow(1.0-max(dot(NORMAL,normalize(VIEW)),0.0),3.0);
 ALBEDO=mix(deep_color.rgb,shallow_color.rgb,clamp(.48+wave*.2,0.0,1.0));
 ALBEDO=mix(ALBEDO,vec3(.8,.92,.94),foam*.16);
 ROUGHNESS=.18; METALLIC=.22; SPECULAR=.8; EMISSION=shallow_color.rgb*fresnel*.08;
}
