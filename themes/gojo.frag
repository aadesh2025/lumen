vec3 orb(vec2 q, float R, vec3 c, float dir) {
    float r = length(q) / R; vec2 s = rot(dir * (time * 1.7 + 2.2 * log(r + 0.08))) * q / R; float n = fbm(s * 2.6 + 4.0), arm = smoothstep(0.52, 0.80, noise(s * 1.9 + 9.0));
    vec3 o = c * (1.25 * exp(-r * 1.25) * (0.45 + n) + 0.60 * arm * exp(-r * 0.85) + 0.05 / (0.12 + r * r)); return mix(o, mix(c * 1.25 + 0.18, vec3(1.0), smoothstep(0.80, 0.25, r + (n - 0.5) * 0.5)), smoothstep(1.0, 0.86, r + (n - 0.5) * 0.30));
}
vec3 scene(vec2 uv) {
    vec2 P = (uv - 0.5) * vec2(aspect, 1.0) - vec2(0.24, -0.03), M = (mouse - 0.5) * 0.05; float all = min(count / 11.0, 1.0), in1 = smoothstep(0.0, 0.30, launch), blast = smoothstep(0.30, 1.0, launch);
    P += in1 * (1.0 - blast) * 0.006 * vec2(sin(time * 80.0), cos(time * 91.0));
    float sep = mix(0.40, 0.135, all) * (1.0 - in1) + 0.16 * fail, spin = time * 0.35 + 6.0 * in1 * in1 + 0.7 * sin(time * 9.0) * busy * 0.12; vec2 ax = vec2(cos(spin * 0.35), 0.32 * sin(spin * 0.35) + 0.0); ax = vec2(1.0, 0.20 * sin(time * 0.5)); ax = rot(in1 * in1 * 9.0) * ax;
    vec2 up = vec2(0.0, -0.085); vec2 B = -ax * sep + M + up, R = ax * sep - M + up; vec2 qb = P - B, qr = P - R;
    vec2 L = P + qb * -0.020 / (dot(qb, qb) + 0.03) + qr * 0.016 / (dot(qr, qr) + 0.03);          // space bends: blue pulls, red pushes
    float r = length(L), a = atan(L.y, L.x); vec3 col = vec3(0.006, 0.010, 0.030);
    col += night(L, 0.20) + night(L * 2.1 + 3.0, 0.24) * 0.6; float neb = fbm(rot(0.35 * log(r + 0.1) + time * 0.02) * L * 2.6 + 3.0); col += mix(vec3(0.03, 0.10, 0.32), vec3(0.20, 0.07, 0.34), noise(L * 1.4 + 5.0)) * smoothstep(0.35, 0.9, neb) * 1.1;
    float ring = abs(length(L * vec2(1.0, 1.0)) - 0.46 - 0.008 * sin(time)); col += vec3(0.55, 0.75, 1.0) * (0.0016 / (ring + 0.002) * 0.45 + exp(-ring * 15.0) * 0.12) * (0.55 + 0.45 * noise(vec2(cos(a), sin(a)) * 3.0 + time * 0.3));
    float ray = noise(vec2(cos(a), sin(a)) * 24.0) * noise(vec2(cos(a), sin(a)) * 61.0 + 4.0); col += vec3(0.6, 0.75, 1.0) * smoothstep(0.38, 0.8, ray) * smoothstep(0.44, 0.9, r) * (0.25 + 0.55 * all);
    vec3 cb = mix(vec3(0.10, 0.42, 1.0), vec3(0.35, 0.05, 0.10), fail), cr = mix(vec3(1.0, 0.10, 0.09), vec3(0.7, 0.0, 0.0), fail); float s = 0.060 + 0.065 * all, pu = smoothstep(0.05, 0.30, launch);
    if (pu < 1.0) { col += orb(qb, s, cb, 1.0) * (1.0 - pu); col += orb(qr, s, cr, -1.0) * (1.0 - pu); vec2 d = R - B; for (int k = 0; k < 2; k++) { float bz = bolt(P - B, normalize(d), float(k) * 4.0, length(d), 0.10); col += mix(vec3(0.75, 0.45, 1.0), vec3(1.0, 0.2, 0.2), fail) * (exp(-bz * 260.0) + 0.25 * exp(-bz * 45.0)) * smoothstep(0.35, 0.9, all) * (1.0 - fail); } }
    if (launch > 0.0) col = mix(col, orb(P - up, 0.13 + 0.05 * in1 + 1.7 * blast * blast, vec3(0.62, 0.16, 1.0), 1.0) * 1.15, pu);
    vec2 g = (P - vec2(0.0, 0.76)) / 0.66; float d = guy(g, 1.0); vec3 hair = mix(vec3(0.78, 0.86, 1.0), vec3(1.0, 0.6, 0.6), fail); vec3 body = vec3(0.012, 0.014, 0.035) + mix(cb, cr, step(0.0, g.x)) * smoothstep(-0.013, 0.0, d) * (0.45 + 0.65 * all);
    col = mix(col, g.y < -0.842 - 0.10 * abs(g.x) ? hair * (0.42 + 0.58 * smoothstep(0.25, 0.85, 0.55 * noise(vec2(atan(g.x, 0.80 + g.y * -1.0 - 0.80) * 0.0 + g.x * 75.0, g.y * 16.0 + abs(g.x) * 30.0)) + 0.30 + 0.35 * smoothstep(-0.06, 0.0, d))) : body, cut(d * 0.66) * (1.0 - blast));
    return mix(col, vec3(0.93, 0.82, 1.0), smoothstep(0.72, 1.0, launch));
}
