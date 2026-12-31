shader_type spatial;
uniform vec4 asphalt : source_color=vec4(.055,.065,.075,1);
uniform vec4 lane : source_color=vec4(.85,.78,.55,1);
uniform float wetness : hint_range(0,1)=.18;
varying vec3 wp;
float hash21(vec2 p){p=fract(p*vec2(123.34,456.21));p+=dot(p,p+45.32);return fract(p.x*p.y);}
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1)).xyz;}
void fragment(){
 vec2 uv=wp.xz*.22; float grain=hash21(floor(uv*80.0))*.12;
 float wear=hash21(floor(uv*3.0)); float mark=1.0-smoothstep(.035,.047,abs(fract(wp.x*.08)-.5));
 float dash=step(.42,fract(wp.z*.12)); float puddle=smoothstep(.76,.96,hash21(floor(uv*4.0)))*wetness;
 ALBEDO=mix(asphalt.rgb*(.78+grain+wear*.12),lane.rgb,mark*dash*.72);
 ROUGHNESS=mix(.88,.16,puddle); METALLIC=puddle*.18;
}
