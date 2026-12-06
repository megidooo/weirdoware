shader_type canvas_item;

uniform float time_scale = 1.0;

vec3 h33(vec3 p){
	uvec3 q = floatBitsToUint(p)*123456789u+123456789u;
	q.x+=q.y*q.z;q.y+=q.x*q.z;q.z+=q.x*q.y;
	q^=q>>16u;
	q.x+=q.y*q.z;q.y+=q.x*q.z;q.z+=q.x*q.y;
	return vec3(q)/float(-1u);
}

mat2 rot(float a) {
	return mat2(vec2(cos(a), -sin(a)), vec2(sin(a), cos(a)));
}

float smin(float a, float b, float k) {
	return max(k, min(a, b)) - length(max(vec2(k) - vec2(a, b), 0.0));
}

vec3 dec(vec3 p) {
	float fr = 0.2;
	float amp = 2.0;
	return vec3(cos(p.z * fr) * amp, sin(p.z * fr) * amp, 0.0);
}

float map(vec3 p) {
	p -= dec(p);
	p.xy *= rot(p.z * 0.1);
	vec3 op = p;
	float fr = 2.0;
	float amp = 0.5;
	mat2 rota = rot(0.0);
	mat2 gold = rot(2.4);
	for (int i = 0; i < 5; i++) {
		p.xy += rota[0] * amp * cos(dot(p.xy, rota[1]) * fr + p.z * 2.0);
		rota *= gold;
		amp *= 0.4;
		fr *= 2.0;
	}

	float t = -length(op.xy) + 1.0 - 0.2 * cos(p.z);
	float k = 0.5;
	p.xy = mod(p.xy, k) - 0.5 * k;
	float v = length(p.xy) - 0.05;
	t = smin(t, v, 0.5);
	
	
	return abs(t) * 0.3 + 0.01;
}

vec3 getn(vec3 p) {
	vec2 e = vec2(0.01, 0.0);
	return normalize(vec3(
		map(p + e.xyy) - map(p - e.xyy),
		map(p + e.yxy) - map(p - e.yxy),
		map(p + e.yyx) - map(p - e.yyx)));
}

vec3 pal(float t) {
	return 0.5 + 0.5 * cos(vec3(t) + vec3(1.0, 3.0, 5.0));
}

void fragment() {
	float time = TIME * time_scale;
	vec2 resolution = 1.0 / SCREEN_PIXEL_SIZE;
	vec2 fragCoord = vec2(FRAGCOORD.x, resolution.y - FRAGCOORD.y);
	vec2 uv = (fragCoord - 0.5 * resolution) / min(resolution.x, resolution.y);
	uv *= 2.0;

	vec3 ro = vec3(0.0, 0.0, time * 0.5);
	vec3 tar = vec3(0.0, 0.0, ro.z + 1.0);
	ro += dec(ro);
	tar += dec(tar);

	vec3 fw = normalize(tar - ro);
	vec3 ri = normalize(cross(fw, vec3(0.0, 1.0, 0.0)));
	vec3 up = cross(fw, ri);

	vec3 rd = mat3(ri, up, fw) * normalize(vec3(uv, 1.0));

	float ad = 0.0;
	vec3 ac = vec3(0.0);
	for (int i = 0; i < 128; i++) {
		float d = map(ro);
		rd += cos(rd.yzx + time) * 0.1 * d;
		rd = normalize(rd);
		if (d < 0.01) {
			break;
		}
		ac += pal(float(i) * 0.2) / d;
		ad += d;
		ro += rd * d * 0.5;
	}

	vec3 col = tanh(ac * 0.0004);
	float lum = dot(col, vec3(0.2, 0.7, 0.07));
	col = mix(vec3(lum), col, 10.0);
	
	col = mix(col,vec3(1.),abs(cos(lum*10.+TIME)+0.2*(h33(col).x*2.-1.)));
	
	COLOR = vec4(col, 1.0);
}
