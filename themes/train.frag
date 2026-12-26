const float SEA = 0.17;
vec3 heaven(vec2 P, float mv) {
    vec2 m = mouse - 0.5; float h = (P.y + 0.5) / 0.67;
    vec3 c = mix(vec3(0.010, 0.035, 0.105), vec3(0.03, 0.155, 0.32), smoothstep(0.0, 0.7, h)); c = mix(c, vec3(0.20, 0.46, 0.58), smoothstep(0.62, 1.0, h));
    float mw = exp(-pow((P.x * 0.55 + P.y + 0.22) * 4.6, 2.0)); c += vec3(0.16, 0.24, 0.42) * mw * fbm(P * 5.0 + 2.0) * 0.9; c += night(P + m * 0.01, 0.13 + 0.16 * mw) * smoothstep(0.95, 0.5, h);
    vec2 q = P - vec2(0.50, -0.27) + m * 0.015; float r = length(q); c += vec3(0.5, 0.65, 0.8) * 0.28 * exp(-max(r - 0.07, 0.0) * 9.0); c = mix(c, vec3(1.0, 0.98, 0.90), cut(max(r - 0.072, 0.066 - length(q - vec2(-0.032, -0.012)))));
    vec2 L = normalize(vec2(0.55, -0.8));
    vec2 a = clouds(P + vec2(mv * 0.010 + 1.3, 0.0) + m * 0.03, 0.17, 0.50, 0.21, 4.0, L); c = mix(c, cel(vec3(0.055, 0.165, 0.32), vec3(0.13, 0.31, 0.49), vec3(0.62, 0.80, 0.88), a.y), a.x);
    vec2 b = clouds(P + vec2(mv * 0.024, 0.0) + m * 0.05, 0.19, 0.20, 0.12, 9.0, L); c = mix(c, cel(vec3(0.03, 0.11, 0.24), vec3(0.08, 0.22, 0.38), vec3(0.36, 0.60, 0.72), b.y), b.x);
    return mix(c, c * vec3(1.5, 0.42, 0.45), fail * 0.7);
}
// the train; a = how solid
vec4 train(vec2 p) {
    p.x -= 3.2 * launch * launch * launch - (1.0 - 0.75 * wake) * 0.0; p.y += 0.0011 * sin(time * 9.0 + floor(p.x / 0.46)); vec4 o = vec4(0.0);
    float body = box(p - vec2(0.0, 0.075), vec2(0.685, 0.054)) - 0.008; if (abs(p.x) > 0.72 || p.y < -0.02 || p.y > 0.18) return o;
    float car = p.x + 0.69, ci = floor(car / 0.46), cf = fract(car / 0.46) * 0.46;
    float a = cut(max(body, 0.0045 - min(cf, 0.46 - cf))); a = max(a, cut(box(p - vec2(0.0, 0.075), vec2(0.685, 0.02)))); vec3 c = mix(vec3(0.90, 0.86, 0.74), vec3(0.62, 0.20, 0.20), step(0.088, p.y)); c *= mix(0.30, 0.52, smoothstep(0.09, 0.01, p.y)); c = mix(c, vec3(0.08, 0.11, 0.18), step(p.y, 0.022));
    c = mix(c, vec3(0.42, 0.40, 0.36), step(abs(p.y - 0.090), 0.002));
    float wx = (cf - 0.025) / 0.41 * 4.0, wi = floor(wx); if (wi >= 0.0 && wi < 4.0) {
        float id = ci * 4.0 + wi, on = max(key(id), launch); vec2 q = vec2((fract(wx) - 0.5) * 0.1025, p.y - 0.056); float w = box(q, vec2(0.038, 0.0205)) - 0.003;
        vec3 g = mix(vec3(0.05, 0.10, 0.17), mix(vec3(1.0, 0.86, 0.55), vec3(1.0, 0.70, 0.34), (q.y + 0.02) * 24.0), on * (0.9 + 0.1 * sin(time * 12.0 + id) * busy)); g = mix(g, vec3(0.75, 0.05, 0.05), fail);
        float who = min(length(q - vec2(0.012 * sin(id * 5.0), 0.006)) - 0.0075, box(q - vec2(0.012 * sin(id * 5.0), 0.024), vec2(0.011, 0.010)) - 0.003); if (hash(vec2(id, 3.0)) > 0.35) g = mix(g, vec3(0.10, 0.07, 0.10), cut(who) * (0.35 + 0.65 * on));
        g = mix(g, vec3(0.12, 0.10, 0.12), step(abs(q.x), 0.0011)); c = mix(c, g, cut(w)); }
    float u = box(p - vec2(0.0, 0.142), vec2(0.66, 0.007)); vec2 wh = vec2(abs(mod(cf, 0.23) - 0.115) - 0.055, p.y - 0.150); u = min(u, length(wh) - 0.0125);
    o = vec4(c, a); return mix(o, vec4(0.025, 0.035, 0.065, 1.0), cut(u) * (1.0 - a));
}
vec3 scene(vec2 uv) {
    vec2 P = (uv - 0.5) * vec2(aspect, 1.0), m = mouse - 0.5; float mv = time * (1.0 - 0.0 * fail) + launch * launch * 26.0; const float RAIL = 0.225; vec2 T = P - vec2(0.05 + m.x * -0.05, RAIL - 0.160);
    vec3 col; vec2 W = vec2(0.0); float dy = P.y - SEA;
    if (dy < 0.0) col = heaven(P, mv);
    else { float z = 1.0 / (dy + 0.04); vec2 w = vec2(P.x * z + mv * 0.9, z); W = (vec2(noise(w * vec2(1.7, 3.6)), noise(w * vec2(2.6, 5.0) + time * 0.6)) - 0.5) * vec2(0.035, 0.035) * smoothstep(0.0, 0.08, dy);
        vec2 hand = P - (mouse - 0.5) * vec2(aspect, 1.0); float hr = length(hand * vec2(1.0, 2.6)); W += 0.007 * sin(hr * 80.0 - time * 7.0) * exp(-hr * 9.0);
        col = heaven(vec2(P.x + W.x, max(SEA - dy * 1.6 + W.y, -0.5)), mv) * vec3(0.66, 0.76, 0.86); col = mix(col, vec3(0.012, 0.06, 0.13), smoothstep(0.0, 0.33, dy) * 0.55);
        vec4 r = train(vec2(T.x + W.x * 1.2, 0.320 - T.y + W.y * 0.8)); if (T.y > 0.165) col = mix(col, r.rgb * 0.72, r.a * exp(-(T.y - 0.165) * 3.2)); }
    if (P.y > SEA) { col = mix(col, vec3(0.30, 0.42, 0.48), cut(abs(P.y - RAIL) - 0.0013) * 0.8); float sl = abs(fract(P.x * 17.0 + mv * 2.4) - 0.5); col = mix(col, vec3(0.05, 0.08, 0.12), cut(abs(P.y - RAIL - 0.0045) - 0.0028) * step(sl, 0.26)); }
    for (int k = 0; k < 2; k++) { float s = k == 0 ? 1.0 : 1.0; float px = fract((P.x + mv * 0.16 * s) / 0.85 + 0.2) * 0.85 - 0.42; if (k == 1) { float sag = 0.032 * (1.0 - 4.0 * pow(fract((P.x + mv * 0.16) / 0.85 + 0.2 + 0.5) - 0.5, 2.0) * 1.0); float y = -0.055 + sag; col = mix(col, vec3(0.02, 0.04, 0.08), max(cut(abs(P.y - y) - 0.0007), cut(abs(P.y - y - 0.020) - 0.0006))); }
        else { float d = box(vec2(px, P.y - 0.075), vec2(0.0042, 0.152)); d = min(d, box(vec2(px, P.y + 0.050), vec2(0.040, 0.0028))); d = min(d, box(vec2(px, P.y + 0.030), vec2(0.030, 0.0024))); col = mix(col, vec3(0.02, 0.04, 0.08), cut(d)); } }
    vec4 t = train(T); col = mix(col, t.rgb, t.a);
    float gl = 0.0; for (int k = 0; k < 12; k++) { float i = float(k); vec2 q = T - vec2(-0.69 + 0.076 + floor(i / 4.0) * 0.46 + mod(i, 4.0) * 0.1025 + 3.2 * launch * launch * launch, 0.056); gl += max(key(i), launch) * exp(-dot(q, q) * 260.0); }
    col += mix(vec3(1.0, 0.62, 0.28), vec3(1.0, 0.1, 0.1), fail) * gl * 0.24;
    vec2 b = T - vec2(0.70 + 3.2 * launch * launch * launch, 0.095); if (b.x > 0.0) col += vec3(1.0, 0.92, 0.70) * smoothstep(0.012 + b.x * 0.16, 0.0, abs(b.y)) * exp(-b.x * 3.2) * (0.35 + 0.25 * wake) * (1.0 - fail);
    float st = smoothstep(0.96, 1.0, noise(vec2(P.x * 1.2 + mv * 1.5, P.y * 150.0))); col += vec3(0.6, 0.85, 1.0) * st * smoothstep(0.15, 0.6, launch);
    return mix(col, vec3(0.86, 0.96, 1.0), smoothstep(0.62, 1.0, launch));
}
