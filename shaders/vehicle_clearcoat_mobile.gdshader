shader_type spatial;
uniform vec4 paint_color : source_color=vec4(.65,.025,.04,1);
uniform float metallic=.86;
uniform float dirt : hint_range(0,1)=0.0;
uniform float damage : hint_range(0,1)=0.0;
varying vec3 wp;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1)).xyz; VERTEX+=NORMAL*sin(VERTEX.x*42.0+VERTEX.z*17.0)*damage*.008;}
void fragment(){
 float flake=step(.91,fract(sin(dot(floor(wp*180.0),vec3(12.9898,78.233,37.719)))*43758.5453));
 vec3 paint=mix(paint_color.rgb+flake*.12,vec3(.16,.13,.1),dirt*.58);
 ALBEDO=mix(paint,vec3(.035,.038,.04),damage*.12);
 METALLIC=metallic*(1.0-dirt*.35); ROUGHNESS=mix(.22,.78,dirt);
 SPECULAR=.8; CLEARCOAT=.7; CLEARCOAT_GLOSS=.86;
}
