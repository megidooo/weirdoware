shader_type canvas_item;

const int N = 10; // 2 x nombre de branches

// Taille du ColorRect en pixels (remplace iResolution)
uniform vec2 rect_size = vec2(1152.0, 648.0);
uniform float interval = 0.20;  // délai entre deux apparitions
uniform float lifetime = 0.40;  // durée de vie d'une étoile
uniform float s_min = 0.8;
uniform float s_max = 2.0;
uniform vec3 yellow : source_color = vec3(1.0, 0.984, 0.5);

mat2 rot(float a) {
	return mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a)));
}

float hash(float n) { return fract(sin(n * 127.1) * 43758.5453); }
vec2 hash2(float n) { return vec2(hash(n), hash(n + 17.0)); }

// distance signée à un polygone quelconque
float sdPoly(vec2 p, vec2 v[N]) {
	float d = dot(p - v[0], p - v[0]);
	float s = 1.0;
	int j = N - 1;
	for (int i = 0; i < N; i++) {
		vec2 e = v[j] - v[i];
		vec2 w = p - v[i];
		vec2 b = w - e * clamp(dot(w, e) / dot(e, e), 0.0, 1.0);
		d = min(d, dot(b, b));
		bvec3 c = bvec3(p.y >= v[i].y, p.y < v[j].y, e.x * w.y > e.y * w.x);
		if (all(c) || all(not(c))) s *= -1.0;
		j = i;
	}
	return s * sqrt(d);
}

float star(vec2 p, float R, float seed, float irr) {
	vec2 v[N];
	for (int i = 0; i < N; i++) {
		float k = float(i);
		float a = 6.2831853 * k / float(N) + 1.5708 + (hash(seed + k * 3.1) - 0.5) * irr * 0.8;
		float r;
		if (i % 2 == 0) {
			r = R * (1.0 - irr * hash(seed + k * 7.3) * 0.7);            // pointes
		} else {
			r = R * 0.45 * (1.0 + (hash(seed + k * 5.7) - 0.5) * irr);   // creux
		}
		v[i] = r * vec2(cos(a), sin(a));
	}
	return sdPoly(p, v);
}

float cutstar(vec2 p, float seed) {
	p = rot(hash(seed * 1.7) * 6.2831853) * p;
	return star(p, 0.35, seed, 0.50);
}

void fragment() {
	// UV va de 0 à 1 avec y vers le bas dans Godot : on recentre et on inverse y
	vec2 uv = (UV - 0.5) * rect_size / min(rect_size.x, rect_size.y);
	uv.y = -uv.y;

	float t = TIME / interval;
	float glow = 0.0;
	float d = 1e9;

	for (int k = 0; k < 6; k++) {
		float id = floor(t) - float(k);
		float age = (t - id) * interval;
		if (id < 0.0 || age > lifetime) continue;

		float life = age / lifetime; // 0 -> 1
		float grow = smoothstep(0.0, 0.15, life) * (1.0 - smoothstep(0.7, 1.0, life));
		if (grow <= 0.0) continue;

		float seed = id + 1.0;
		vec2 pos = (hash2(seed * 5.3) - 0.5) * 1.3;

		float base = mix(s_min, s_max, hash(seed * 9.1));
		float s = base / grow;
		vec2 q = uv - pos;
		float dd = cutstar(q * s, seed) / s;
		d = min(d, dd);
		glow += grow * exp(-max(dd, 0.0) * 12.0);
	}

	float m = step(0.0001, d);

	// Fond transparent : l'étoile est opaque, le halo donne une alpha progressive
	float alpha = clamp((1.0 - m) + glow * 0.8, 0.0, 1.0);

	COLOR = vec4(yellow, alpha);
}
