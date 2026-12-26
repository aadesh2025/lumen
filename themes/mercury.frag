vec4 b[10]; int nb;
float kick(vec4 p, float x) { float a = time - p.z; return p.w <= 0.0 || a < 0.0 || a > 1.8 ? 0.0 : p.w * exp(-a * 3.0) * sin(a * 16.0); }
float map(vec3 p) {
    float d = 1e3; for (int i = 0; i < nb; i++) { float e = length(p - b[i].xyz) - b[i].w, h = clamp(0.5 + 0.5 * (e - d) / 0.42, 0.0, 1.0); d = mix(e, d, h) - 0.42 * h * (1.0 - h); }
    float t = time * 0.9; d += 0.030 * sin(p.x * 4.0 + t * 1.6) * sin(p.y * 4.4 - t * 1.3) * sin(p.z * 4.0 + t);
    if (fail > 0.01) d -= fail * 0.20 * pow(abs(sin(p.x * 9.0) * sin(p.y * 9.0 + 1.0) * sin(p.z * 9.0)), 0.8);
    return d;
}
vec3 ground(vec2 uv) {
    vec3 c = mix(vec3(1.0, 0.86, 0.28), vec3(0.985, 0.735, 0.10), smoothstep(0.0, 1.0, uv.y + 0.25 * (uv.x - 0.5)));
    return mix(c, mix(vec3(0.96, 0.27, 0.16), vec3(0.80, 0.12, 0.10), uv.y), fail);
}
vec3 room(vec3 d) {                                                         // the studio the chrome reflects
    vec3 g = ground(vec2(0.5, 0.5 - d.y * 0.5)); float up = d.y;
    vec3 c = mix(g * 0.30, g * 1.08, smoothstep(-0.55, 0.15, up)); c = mix(c, vec3(1.0, 0.99, 0.95), smoothstep(0.28, 0.42, up) * 0.93);
    c = mix(c, vec3(0.10, 0.09, 0.11), smoothstep(0.03, 0.0, abs(up - 0.20 - 0.10 * sin(d.x * 3.0)) - 0.085));
    c = mix(c, vec3(1.0), smoothstep(0.03, 0.0, abs(d.x - 0.55) - 0.10) * smoothstep(-0.7, 0.0, up));
    c = mix(c, vec3(0.09, 0.08, 0.10), smoothstep(0.04, 0.0, abs(d.x + 0.72) - 0.13));
    return mix(c, vec3(0.08, 0.07, 0.09), smoothstep(-0.55, -0.9, up));
}
vec3 scene(vec2 uv) {
    vec2 P = (uv - 0.5) * vec2(aspect, 1.0) - vec2(0.17, -0.02); float t = time, wob = SUM8(kick, 0.0);
    float full = min(count, 11.0) / 11.0, core = 0.70 + 0.22 * full + 0.07 * wob; core = mix(core, 5.2, pow(launch, 2.4));
    b[0] = vec4(0.05 * sin(t * 0.7), 0.05 * cos(t * 0.9), 0.0, core);
    vec2 m = ((mouse - 0.5) * vec2(aspect, 1.0) - vec2(0.17, -0.02)) * 3.55; m *= min(1.0, 1.75 / (length(m) + 1e-3)); b[1] = vec4(m.x, -m.y, 0.35, 0.25);
    nb = 2;
    for (int i = 0; i < 8; i++) { float k = max(key(float(i)), 0.0); if (k <= 0.0) break;       // a drop for every letter
        float a = float(i) * 2.399 + t * (0.55 + 0.06 * float(i)), R = mix(4.2, 1.05 + 0.24 * full + 0.10 * sin(t * 1.3 + float(i)), k * k * (3.0 - 2.0 * k));
        R *= 1.0 - 0.35 * busy * (0.5 + 0.5 * sin(t * 8.0)); float y = sin(float(i) * 1.9 + t * 0.4) * 0.8;
        b[nb] = vec4(R * cos(a), R * sin(a) * 0.80, y * 0.7, 0.19 + 0.05 * sin(float(i) * 3.0)); nb++; }
    vec3 bg = ground(uv);
    float sh = 0.0; for (int i = 0; i < nb; i++) { vec2 q = (P * 3.55 - vec2(b[i].x + 0.20, -b[i].y + 0.42)); sh = max(sh, smoothstep(b[i].w * 1.35, b[i].w * 0.55, length(q))); }
    bg *= 1.0 - 0.20 * sh * (1.0 - launch);
    vec3 ro = vec3(0.0, 0.0, 6.5), rd = normalize(vec3(P.x, -P.y, -1.83)); float s = 2.2, d = 1.0; bool hit = false;
    if (launch > 0.7) return mix(vec3(1.0, 0.99, 0.95), bg, 0.0);
    if (length(P) > 1.02) return bg;
    for (int i = 0; i < 38; i++) { d = map(ro + rd * s); if (d < 0.004) { hit = true; break; } s += d * 0.92; if (s > 9.0) break; }
    if (!hit) return bg;
    vec3 p = ro + rd * s; vec2 e = vec2(0.004, -0.004);
    vec3 n = normalize(e.xyy * map(p + e.xyy) + e.yyx * map(p + e.yyx) + e.yxy * map(p + e.yxy) + e.xxx * map(p + e.xxx));
    vec3 rf = reflect(rd, n); float fr = pow(1.0 - max(dot(n, -rd), 0.0), 4.0);
    vec3 col = room(rf) * 0.95 + pow(max(dot(rf, normalize(vec3(-0.5, 0.75, 0.6))), 0.0), 60.0) * 1.2;
    col = mix(col, bg, fr * 0.35);
    return mix(col, vec3(1.0, 0.99, 0.95), smoothstep(0.35, 0.7, launch));
}
