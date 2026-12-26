// Shared by every theme. Inputs (set by the login page and by the web test page):
// time, aspect, mouse (0..1), wake (0 idle..1 typing), count (letters typed, smoothed),
// busy, fail, launch (0..1), p0..p7 = waves (x, y, start time, strength)
#define SUM8(f, a) (f(p0, a) + f(p1, a) + f(p2, a) + f(p3, a) + f(p4, a) + f(p5, a) + f(p6, a) + f(p7, a))
const float PI = 3.14159265;
float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float noise(vec2 p) {
    vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
float fbm(vec2 p) { return noise(p) * 0.55 + noise(p * 2.1 + 7.3) * 0.3 + noise(p * 4.3 + 1.7) * 0.15; }
mat2 rot(float a) { float c = cos(a), s = sin(a); return mat2(c, -s, s, c); }
float key(float i) { return clamp(count - i, 0.0, 1.0); }
float pop(float k) { return k * (1.0 + 0.9 * (1.0 - k) * k * 2.0); }
// ---- helpers for the anime scenes
float seg(vec2 p, vec2 a, vec2 b) { vec2 q = p - a, d = b - a; return length(q - d * clamp(dot(q, d) / dot(d, d), 0.0, 1.0)); }
float box(vec2 p, vec2 b) { vec2 d = abs(p) - b; return length(max(d, 0.0)) + min(max(d.x, d.y), 0.0); }
float cut(float d) { return smoothstep(0.0012, -0.0012, d); }
// a wall of round clouds, shaded like a cel painting. x = how solid, y = light 0..1
vec2 clouds(vec2 p, float base, float amp, float s, float seed, vec2 light) {
    vec2 r = vec2(0.0, 0.28); if (p.y < base - amp - s * 1.15) return vec2(0.0); float wob = noise(p * 7.0 / s + seed) * 0.6 + noise(p * 15.0 / s) * 0.4 - 0.5, sink = clamp((p.y - base + amp * 0.55) / (amp + 0.05), 0.0, 1.0);
    for (int k = 4; k >= 0; k--) {                                          // front row first; stop at the first hit
        float f = float(k), sc = s * (1.0 - 0.15 * f), x = p.x / sc + f * 0.37 + seed, ci = floor(x);
        for (int o = -1; o <= 1; o++) {
            float i = ci + float(o), h = hash(vec2(i, seed + f)), big = noise(vec2(i * 0.31 + seed * 3.0, f * 0.6));
            vec2 c = vec2((i + 0.5 + (h - 0.5) * 0.5 - f * 0.37 - seed) * sc, base - amp * big * (1.0 - 0.21 * f)), q = p - c; float R = sc * (0.52 + 0.34 * h);
            float under = max(q.y, 0.0) / R; if (q.y > 0.0) q.y *= 0.30;
            float d = length(q) / R + wob * 0.20;
            if (d < 1.0) { vec2 n = q / R; float l = dot(n, light) * 0.46 + 0.56 + wob * 0.34 - 0.20 * under - 0.22 * sink; r = vec2(1.0, mix(r.y, l, smoothstep(1.0, 0.86, d))); }
        }
        if (r.x > 0.0) return r; }
    return vec2(0.0);
}
vec3 cel(vec3 dark, vec3 mid, vec3 lit, float l) { return mix(mix(dark, mid, smoothstep(0.36, 0.52, l)), lit, smoothstep(0.70, 0.86, l)); }
vec3 night(vec2 P, float dens) {
    vec2 g = P * 46.0, i = floor(g); float h = hash(i), s = step(1.0 - dens, h) * smoothstep(0.16, 0.02, length(fract(g) - 0.5 - 0.3 * vec2(sin(h * 77.0), cos(h * 91.0))));
    return mix(vec3(0.75, 0.88, 1.0), vec3(1.0, 0.86, 0.78), hash(i + 3.0)) * s * (0.55 + 0.45 * sin(time * (0.7 + 2.0 * hash(i + 5.0)) + h * 50.0));
}
// person seen from behind, 1 tall, feet at 0,0
float person(vec2 p) {
    float w = sin(time * 1.6 + p.y * 7.0) * 0.022, d = length(p - vec2(0.0, -0.885)) - 0.082;
    d = min(d, max(abs(p.x - w * smoothstep(-0.8, -0.5, p.y)) - (0.080 - 0.03 * smoothstep(-0.62, -0.50, p.y)), abs(p.y + 0.70) - 0.20));
    d = min(d, max(abs(p.x) - (0.072 + 0.16 * smoothstep(-0.74, -0.26, p.y)), abs(p.y + 0.53) - 0.225));
    return min(d, max(abs(abs(p.x) - 0.055) - 0.026, abs(p.y + 0.16) - 0.16));
}
float cat(vec2 p) {
    float d = length((p - vec2(0.0, -0.28)) * vec2(1.35, 1.0)) - 0.28; d = min(d, length(p - vec2(0.0, -0.66)) - 0.19);
    d = min(d, max(abs(abs(p.x) - 0.12) - 0.075 * (p.y + 0.99) / 0.22, abs(p.y + 0.86) - 0.13));
    return min(d, seg(p, vec2(0.18, -0.05), vec2(0.42 + 0.04 * sin(time * 2.0), -0.22)) - 0.045);
}
// young man seen from behind, hands in pockets, 1 tall, feet at 0,0. sp = how wild the hair is
float guy(vec2 p, float sp) {
    vec2 h = p - vec2(0.0, -0.905), q = vec2(abs(p.x), p.y); float a = atan(h.x, -h.y), d = length(h * vec2(1.0, 0.92)) - 0.070;
    float t = abs(fract(a * 2.35 + 0.5 + 0.25 * sin(a * 2.0)) * 2.0 - 1.0), t2 = abs(fract(a * 4.10 + 0.21) * 2.0 - 1.0); d = min(d, length(h - vec2(0.0, -0.008)) - 0.076 - sp * (0.010 + 0.034 * (1.0 - t) + 0.014 * (1.0 - t2)) * smoothstep(2.9, 1.2, abs(a)));
    d = min(d, box(p - vec2(0.0, -0.815), vec2(0.040, 0.035)) - 0.008);                                          // neck and collar
    float k = clamp((p.y + 0.79) / 0.40, 0.0, 1.0); d = min(d, max(q.x - mix(0.122, 0.102, smoothstep(0.0, 0.7, k)) - 0.016 * smoothstep(0.75, 1.0, k) + 0.075 * smoothstep(0.075, 0.0, p.y + 0.795), abs(p.y + 0.595) - 0.205));
    d = min(d, seg(q, vec2(0.108, -0.745), vec2(0.146, -0.575)) - 0.036); d = min(d, seg(q, vec2(0.146, -0.575), vec2(0.108, -0.445)) - 0.031);
    float l = clamp((p.y + 0.41) / 0.39, 0.0, 1.0); d = min(d, max(abs(q.x - mix(0.050, 0.066, l)) - mix(0.054, 0.040, l) - 0.008 * sin(l * 3.1), abs(p.y + 0.215) - 0.195)); return min(d, seg(q, vec2(0.062, -0.018), vec2(0.086, -0.014)) - 0.020);
}
float wolf(vec2 p) {
    float d = seg(p, vec2(-0.26, -0.13), vec2(0.0, -0.46)) - 0.160; d = min(d, seg(p, vec2(0.0, -0.44), vec2(0.09, -0.74)) - 0.130 - 0.014 * abs(sin(p.y * 38.0)));
    float k = clamp((p.x - 0.08) / 0.27, 0.0, 1.0); d = min(d, seg(p, vec2(0.09, -0.81), vec2(0.33, -0.74)) - mix(0.088, 0.032, k)); d = min(d, seg(p, vec2(0.05, -0.86), vec2(-0.01, -1.02)) - 0.032 * clamp((p.y + 1.05) / 0.12, 0.0, 1.0)); d = min(d, seg(p, vec2(0.12, -0.87), vec2(0.09, -1.02)) - 0.028 * clamp((p.y + 1.05) / 0.12, 0.0, 1.0));
    d = min(d, seg(p, vec2(0.07, -0.42), vec2(0.11, -0.03)) - 0.042); d = min(d, seg(p, vec2(-0.30, -0.06), vec2(-0.06, -0.035)) - 0.045); return min(d, seg(p, vec2(-0.36, -0.08), vec2(-0.66, -0.20 + 0.03 * sin(time * 1.5))) - 0.045);
}
float bolt(vec2 P, vec2 dir, float s, float len, float amp) {           // distance to a jagged line from the origin
    float l = dot(P, dir), f = floor(time * 11.0) * 3.7 + s; if (l < -0.02 || l > len) return 9.0;
    float z = 0.0, k = l * 9.0; z += (mix(hash(vec2(floor(k), f)), hash(vec2(floor(k) + 1.0, f)), fract(k)) - 0.5) * amp; k = l * 27.0; z += (mix(hash(vec2(floor(k), f + 5.0)), hash(vec2(floor(k) + 1.0, f + 5.0)), fract(k)) - 0.5) * amp * 0.42;
    return abs(dot(P, vec2(-dir.y, dir.x)) + z * smoothstep(0.0, 0.12, l));
}
float fire(vec2 p) { return fbm(vec2(p.x * 3.0, p.y * 1.7 + time * 1.5) + 0.7 * fbm(p * 4.0 + vec2(0.0, time * 1.1))); }
vec3 flame(float t) { return mix(mix(vec3(0.42, 0.03, 0.02), vec3(1.0, 0.33, 0.05), smoothstep(0.15, 0.5, t)), vec3(1.0, 0.92, 0.62), smoothstep(0.55, 0.95, t)); }
