const float W0 = 0.62, G = 0.40, HT = 1.75;
vec3 tone(float i) { float k = mod(i * 3.0, 5.0); return k < 0.5 ? vec3(1.0, 0.22, 0.42) : k < 1.5 ? vec3(0.10, 0.88, 0.95) : k < 2.5 ? vec3(1.0, 0.62, 0.16) : k < 3.5 ? vec3(0.35, 0.95, 0.55) : vec3(0.55, 0.62, 1.0); }
// made-up letters, one stroke pattern per cell
float glyph(vec2 q, float s) {
    float d = 9.0; for (int k = 0; k < 4; k++) { float h = hash(vec2(s, float(k))), g = hash(vec2(s + 9.0, float(k))); vec2 a = (vec2(floor(h * 3.0), floor(g * 4.0) - 0.5) - 1.0) * 0.27, b = h > 0.5 ? vec2(-a.x + 0.06, a.y) : vec2(a.x, a.y > 0.0 ? -0.30 : 0.32); d = min(d, seg(q, a, b)); }
    return smoothstep(0.075, 0.045, d);
}
float lit(float i) { float k = max(key(i), launch); return k * (0.90 + 0.10 * sin(time * 40.0 + i * 9.0) * step(0.93, noise(vec2(time * 2.0, i)))) * mix(1.0, 0.75 + 0.25 * sin(time * 16.0 + i), busy); }
vec3 street(vec2 P) {
    float ax = max(abs(P.x), 0.001), z = W0 / ax, h = P.y * z, sd = sign(P.x); vec3 c;
    vec3 fog = mix(vec3(0.15, 0.21, 0.40), vec3(0.24, 0.03, 0.05), fail); float all = min(count / 11.0, 1.0);
    if (h < -HT - 0.35 * hash(vec2(floor(z * 0.9), sd)) || z > 26.0) { float t = clamp(-P.y * 2.0, 0.0, 1.0); c = mix(fog * 1.55 + vec3(0.13, 0.05, 0.12) * all, vec3(0.035, 0.055, 0.145), t); }
    else {
        float b = floor(z * 0.9); c = mix(vec3(0.085, 0.100, 0.190), vec3(0.130, 0.105, 0.205), hash(vec2(b, sd)));
        vec2 g = vec2(z * 2.7, h * 4.6), gi = floor(g), gf = fract(g); float on = step(0.66, hash(gi + sd * 7.0)), wn = step(0.16, gf.x) * step(gf.x, 0.84) * step(0.22, gf.y) * step(gf.y, 0.80) * step(h, 0.02);
        c = mix(c, mix(vec3(0.035, 0.050, 0.10), mix(vec3(0.85, 0.60, 0.32), vec3(0.32, 0.55, 0.66), hash(gi + 2.0)) * 0.95 * (1.0 - fail), on), wn); c *= 1.0 - 0.6 * smoothstep(0.04, 0.0, abs(fract(z * 0.9) - 0.5) - 0.46);
        if (h > 0.05 && h < G) { float s = fract(z * 0.9); vec3 sh = mix(vec3(0.95, 0.72, 0.42), vec3(0.50, 0.80, 0.85), step(0.5, hash(vec2(b, sd + 4.0)))); c = mix(c, sh * (0.62 + 0.16 * sin(z * 24.0)) * (1.0 - 0.8 * fail), step(0.10, s) * step(s, 0.90) * step(0.09, h) * step(0.35, hash(vec2(b, sd + 1.0)))); }
        c = mix(c, fog, 1.0 - exp(-(z - 1.0) * 0.10)); }
    // overhead wires
    for (int k = 0; k < 3; k++) { float f = float(k); c = mix(c, vec3(0.012, 0.015, 0.035), cut(abs(P.y + 0.33 - 0.055 * f - (0.10 + 0.05 * f) * P.x * P.x - 0.03 * f * P.x) - 0.0008)); }
    for (int k = 10; k >= 0; k--) {                                         // a neon sign for every letter
        float i = float(k), zz = 1.12 + i * 0.36, s = mod(i, 2.0) < 0.5 ? -1.0 : 1.0; vec2 hs = vec2(0.105, 0.26 + 0.06 * hash(vec2(i, 2.0))), o = vec2(s * (W0 - 0.115), -0.33 - 0.32 * hash(vec2(i, 6.0)));
        vec2 q = P * zz - o; float on = lit(i); vec3 t = mix(tone(i), vec3(1.0, 0.07, 0.07), fail); on = max(on, fail * step(0.3, noise(vec2(time * 14.0, i)))); float d = box(q, hs) - 0.012;
        c += t * on * 0.34 * exp(-max(d, 0.0) * 7.5); if (d < 0.004) { vec3 f = mix(vec3(0.070, 0.078, 0.140), t * 0.17, on); float rim = smoothstep(0.012, 0.004, abs(d + 0.018)); float n = 3.0, cy = (q.y + hs.y) / (2.0 * hs.y) * n; float gl = glyph(vec2(q.x / 0.105 * 0.5, fract(cy) - 0.5) * 1.05, floor(cy) + i * 11.0);
            f = mix(f, mix(vec3(0.20, 0.215, 0.33), mix(t, vec3(1.0), 0.40) * 1.15, on), max(rim * 0.8, gl)); c = mix(c, f, cut(d / zz)); } }
    return c;
}
float rain(vec2 P, float s, float v) { vec2 q = vec2(P.x * s + P.y * s * (0.10 + 0.25 * (mouse.x - 0.5)), P.y * s * 0.085 - time * v); q.y += hash(vec2(floor(q.x), 1.0)) * 7.0; vec2 f = fract(q); return step(0.72, hash(floor(q))) * smoothstep(0.10, 0.0, abs(f.x - 0.5)) * smoothstep(0.0, 0.5, f.y) * smoothstep(1.0, 0.7, f.y); }
vec3 scene(vec2 uv) {
    vec2 P = (uv - 0.5) * vec2(aspect, 1.0) - vec2((mouse.x - 0.5) * -0.05, 0.03 + (mouse.y - 0.5) * -0.03); P *= 1.0 - 0.80 * launch * launch; float ax = abs(P.x), base = G * ax / W0; vec3 col;
    if (P.y < base) col = street(P);
    else { float z = G / P.y; vec2 w = vec2(P.x * z, z); float wet = smoothstep(0.30, 0.62, fbm(w * vec2(3.0, 1.6))); vec2 n = (vec2(noise(w * vec2(16.0, 5.0)), noise(w * vec2(12.0, 6.0) + 3.0)) - 0.5);
        vec2 dc = w * 5.0, di = floor(dc); float a = fract(time * 0.9 + hash(di)); float dr = length(fract(dc) - 0.5 - 0.25 * (hash(di + 3.0) - 0.5)); float ring = smoothstep(0.05, 0.0, abs(dr - a * 0.42)) * (1.0 - a);
        n += ring * 0.35 * wet; vec2 R = vec2(P.x + n.x * 0.028, 2.0 * base - P.y - abs(n.y) * 0.16); col = street(R) * mix(0.42, 0.88, wet) + vec3(0.010, 0.014, 0.030); col += vec3(0.4, 0.5, 0.6) * ring * 0.10 * wet; }
    // someone waiting under a clear umbrella, and a cat
    vec2 q = (P - vec2(0.0, 0.225)) / 0.27; float all = 0.65 + 0.35 * min(count / 11.0, 1.0); vec3 rim = mix(vec3(0.35, 0.75, 0.85), vec3(1.0, 0.1, 0.1), fail) * all;
    if (P.y > 0.225) { vec2 r = vec2(q.x + 0.06 * (noise(vec2(q.y * 14.0, time)) - 0.5), -q.y * 0.9); col = mix(col, vec3(0.02, 0.025, 0.05), 0.65 * cut(person(r) * 0.27) * smoothstep(0.75, 0.0, q.y)); }
    float d = person(q); col = mix(col, mix(vec3(0.030, 0.035, 0.070), rim, smoothstep(-0.028, 0.0, d) * 0.75), cut(d * 0.27));
    vec2 k = (q - vec2(0.33, 0.0)) / 0.24; float cd = cat(k); col = mix(col, mix(vec3(0.025, 0.03, 0.06), rim, smoothstep(-0.10, 0.0, cd) * 0.6), cut(cd * 0.065));
    vec2 u = q - vec2(0.05, -0.93); float dome = max(length(u * vec2(1.0, 1.25)) - 0.44, u.y + 0.035 * abs(sin(u.x * 14.0)) - 0.02); col = mix(col, col * 0.75 + rim * 0.22 + 0.03, cut(dome * 0.27)); col += rim * 0.9 * smoothstep(0.018, 0.0, abs(dome)); col += rim * 0.35 * cut(dome * 0.27) * smoothstep(0.012, 0.0, abs(abs(u.x) - 0.17 * sqrt(max(0.0, 1.0 - pow(u.y * 1.25 / 0.44, 2.0)))));
    col = mix(col, vec3(0.03), cut(seg(q, vec2(0.05, -0.94), vec2(0.05, -0.45)) * 0.27 - 0.0012) * 0.8);
    col += vec3(0.50, 0.62, 0.80) * (rain(P, 46.0, 2.1) * 0.20 + rain(P + 3.0, 26.0, 1.7) * 0.17) * (1.0 - launch);
    return mix(col, vec3(1.0, 0.94, 0.97), smoothstep(0.55, 1.0, launch));
}
