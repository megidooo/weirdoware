shader_type spatial;
render_mode cull_disabled,unshaded;
varying vec3 local_pos;

vec3 pal(float t) {
	return 0.5 + 0.5 * cos(vec3(t) + vec3(1.0, 3.0, 5.0));
}

void vertex() {
	local_pos = VERTEX;
	VERTEX+= NORMAL*(0.5+0.5*cos(VERTEX.y*100.+TIME))*0.01;
}

void fragment() {
vec3 col = pal(floor(500.*local_pos.z+TIME)*0.5);
//col = mix(col,vec3(1.),0.5+0.5*cos(local_pos.z*400.+TIME*2.5));
col = mix(vec3(0.),col,step(0.6,dot(NORMAL,VIEW)));

ALBEDO= col;
}

