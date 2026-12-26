// ---- helpers for the space* and bright* scenes
float st(float a, float b) { return smoothstep(a, b, launch); }
float thump() { float k = 0.0; for (int i = 0; i < 8; i++) { vec4 p = i == 0 ? p0 : i == 1 ? p1 : i == 2 ? p2 : i == 3 ? p3 : i == 4 ? p4 : i == 5 ? p5 : i == 6 ? p6 : p7; float a = time - p.z; if (p.w > 0.0 && a > 0.0 && a < 2.0) k += p.w * smoothstep(0.0, 0.07, a) * exp(-a * 3.0); } return min(k, 1.2); }
float n3(vec3 p) { vec3 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); vec2 a = i.xy + i.z * vec2(37.0, 17.0), b = a + vec2(37.0, 17.0); vec2 e = vec2(1.0, 0.0);
    return mix(mix(mix(hash(a), hash(a + e.xy), f.x), mix(hash(a + e.yx), hash(a + e.xx), f.x), f.y), mix(mix(hash(b), hash(b + e.xy), f.x), mix(hash(b + e.yx), hash(b + e.xx), f.x), f.y), f.z); }
float f3(vec3 p) { return n3(p) * 0.52 + n3(p * 2.03 + 3.1) * 0.27 + n3(p * 4.1 + 7.7) * 0.14 + n3(p * 8.3 + 1.3) * 0.07; }
vec3 stars(vec2 p, float dens) { vec3 o = vec3(0.0); for (int k = 0; k < 3; k++) { float s = 26.0 + 34.0 * float(k); vec2 q = p * s + float(k) * 7.3, g = floor(q); float h = hash(g); if (h > dens) continue; float b = hash(g + 9.0); vec2 d = fract(q) - 0.5 - 0.3 * vec2(sin(b * 40.0), cos(b * 57.0)); float l = length(d) * 60.0 / s * 26.0; o += mix(vec3(1.0, 0.80, 0.62), vec3(0.68, 0.82, 1.0), hash(g + 4.0)) * b * b * 1.5 * exp(-l * l * 0.055); } return o; }
vec3 tone(vec3 c) { return clamp((c * (2.51 * c + 0.03)) / (c * (2.43 * c + 0.59) + 0.14), 0.0, 1.0); }
float grain(vec2 uv) { return (hash(uv * 613.0 + fract(time * 7.0)) - 0.5) * 0.022; }
