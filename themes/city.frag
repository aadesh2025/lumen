float flash(vec4 p, vec2 uv) { float a = time - p.z; return p.w <= 0.0 || a < 0.0 || a > 1.5 ? 0.0 : p.w * exp(-a * 3.5) * exp(-pow((uv.x - p.x) * 7.0, 2.0)); }
vec3 skyc(vec2 uv, float dawn) {
    float h = 1.0 - uv.y / 0.80;
    vec3 c = mix(vec3(0.97, 0.56, 0.36), vec3(0.82, 0.33, 0.33), smoothstep(0.0, 0.25, h));
    c = mix(c, vec3(0.16, 0.27, 0.43), smoothstep(0.18, 0.62, h)); c = mix(c, vec3(0.05, 0.12, 0.23), smoothstep(0.55, 1.05, h));
    vec3 d = mix(vec3(1.0, 0.86, 0.60), vec3(0.45, 0.76, 0.93), smoothstep(0.0, 0.75, h));
    return mix(c, d, dawn);
}
// one row of buildings. lit: how many windows glow
void row(inout vec3 col, vec2 uv, float n, float lo, float hi, float seed, vec3 wall, float lit, float base, float dawn, float shift) {
    float x = uv.x * n + shift, i = floor(x), f = fract(x), h = hash(vec2(i, seed)), top = base - lo - (hi - lo) * h;
    float w = 0.5 - 0.06 * hash(vec2(i, seed + 4.0)); float inside = step(abs(f - 0.5), w);
    float step2 = step(abs(f - 0.5), w * 0.55); float up = top - 0.022 * step(0.45, hash(vec2(i, seed + 7.0))) * step2;
    up -= 0.05 * step(0.72, h) * step(abs(f - 0.5), 0.018 * n / 14.0);
    if (inside * step(up, uv.y) < 0.5) return;
    vec3 c = wall * (0.82 + 0.3 * h) * (f < 0.5 ? 1.0 : 0.86);
    if (uv.y > top + 0.012) {
        vec2 g = vec2((f - 0.5 + w) / (2.0 * w) * (4.0 + floor(3.0 * h)), (uv.y - top) * 52.0), gi = floor(g), gf = fract(g);
        float win = step(0.24, gf.x) * step(gf.x, 0.76) * step(0.28, gf.y) * step(gf.y, 0.78);
        float on = step(hash(gi + vec2(i * 7.0, seed)), lit * (0.85 + 0.15 * sin(time * 0.2 + i)));
        c = mix(c, mix(vec3(1.0, 0.80, 0.45), vec3(1.0, 0.93, 0.75), hash(gi + i)), win * on * (1.0 - 0.75 * dawn) * (1.0 - fail)); }
    col = mix(c, skyc(vec2(uv.x, 0.72), dawn), 0.0);
}
vec3 town(vec2 uv, float dawn) {
    vec2 m = mouse - 0.5; vec3 col = skyc(uv, dawn);
    vec2 sg = uv * vec2(aspect, 1.0) * 110.0; float st = step(0.975, hash(floor(sg))) * smoothstep(0.34, 0.12, length(fract(sg) - 0.5)) * smoothstep(0.42, 0.0, uv.y) * (1.0 - dawn);
    col += st * (0.4 + 0.4 * sin(time * 2.0 + uv.x * 90.0));
    vec2 S = (uv - vec2(0.68, mix(0.72, 0.36, dawn))) * vec2(aspect, 1.0);
    col = mix(col, mix(vec3(1.0, 0.76, 0.47), vec3(1.0, 0.98, 0.88), dawn), smoothstep(0.003, -0.003, length(S) - 0.12));
    float cl = smoothstep(0.52, 0.80, fbm(vec2(uv.x * 3.2 + time * 0.012, uv.y * 15.0))) * smoothstep(0.80, 0.35, uv.y) * smoothstep(0.08, 0.3, uv.y);
    col = mix(col, mix(vec3(0.95, 0.52, 0.42), vec3(1.0), dawn), cl * 0.42);
    for (int k = 0; k < 2; k++) {                                           // searchlights
        vec2 o = vec2(0.40 + 0.42 * float(k), 0.66), a = (mouse - o) * vec2(aspect, 1.0), b = (uv - o) * vec2(aspect, 1.0);
        a = normalize(a + vec2(0.0, -0.02)); if (a.y > -0.05) a = normalize(vec2(a.x, -0.05));
        float al = dot(b, a), pr = abs(dot(b, vec2(-a.y, a.x))); if (al > 0.0)
        col += vec3(1.0, 0.93, 0.78) * smoothstep(0.012 + al * 0.085, al * 0.03, pr) * exp(-al * 1.4) * 0.30 * (1.0 - dawn) * (1.0 - fail); }
    row(col, uv + vec2(m.x * 0.010, 0.0), 30.0, 0.10, 0.30, 1.0, mix(vec3(0.50, 0.30, 0.38), vec3(0.62, 0.76, 0.86), dawn), 0.10, 0.80, dawn, 0.3);
    row(col, uv + vec2(m.x * 0.022, 0.0), 21.0, 0.06, 0.27, 2.0, mix(vec3(0.24, 0.20, 0.32), vec3(0.45, 0.60, 0.72), dawn), 0.20, 0.80, dawn, 0.7);
    // front row: one building per letter, dark until typed
    vec2 q = uv + vec2(m.x * 0.040, 0.0); float x = q.x * 15.0, i = floor(x), slot = i - 2.0;
    float order = slot >= 0.0 && slot < 11.0 ? mod(slot * 4.0 + 5.0, 11.0) : 99.0;
    float k = max(key(order), order < 90.0 ? launch : 0.0);
    float chase = busy * smoothstep(1.5, 0.0, abs(mod(time * 14.0, 15.0) - i));
    row(col, q, 15.0, 0.05, 0.25, 3.0, mix(vec3(0.055, 0.085, 0.16) + vec3(0.05, 0.035, 0.02) * k, vec3(0.20, 0.36, 0.50), dawn), max(0.05 + 0.90 * k, chase), 0.80, dawn, 0.0);
    return col + vec3(1.0, 0.72, 0.42) * SUM8(flash, uv) * 0.30 * smoothstep(0.2, 0.75, uv.y);
}
vec3 scene(vec2 uv) {
    float dawn = smoothstep(0.05, 0.85, launch); vec3 col;
    if (uv.y < 0.80) col = town(uv, dawn);
    else {                                                                  // river
        float d = uv.y - 0.80; float wv = (noise(vec2(uv.x * 34.0, d * 190.0 / (1.0 + d * 9.0) - time * 1.3)) - 0.5) * (0.010 + d * 0.11);
        col = town(vec2(uv.x + wv, 0.80 - d * 1.75 - abs(wv) * 0.4), dawn) * mix(vec3(0.66, 0.70, 0.80), vec3(0.85, 0.95, 1.0), dawn);
        col = mix(col, vec3(0.04, 0.10, 0.17), 0.18 + d * 1.6 * (1.0 - dawn));
        col = mix(col, vec3(0.03, 0.06, 0.11), smoothstep(0.012, 0.008, d));
        for (int s = 0; s < 2; s++) { float dr = s == 0 ? 1.0 : -1.0, c = fract(uv.x * 7.0 * dr - time * 0.17 + float(s) * 0.4);   // traffic on the quay
            col += (s == 0 ? vec3(1.0, 0.25, 0.15) : vec3(1.0, 0.92, 0.7)) * smoothstep(0.05, 0.0, abs(c - 0.5)) * smoothstep(0.0022, 0.0, abs(d - 0.004 - 0.003 * float(s))) * (1.0 - dawn); } }
    col = mix(col, col * vec3(0.42, 0.10, 0.12) + vec3(0.05, 0.0, 0.0), fail * 0.88);
    return mix(col, vec3(1.0, 0.95, 0.82), smoothstep(0.6, 1.0, launch) * 0.8);
}
