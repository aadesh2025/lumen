const float SEA = 0.19;
vec3 heaven(vec2 P) {
    vec2 m = mouse - 0.5; float h = (P.y + 0.5) / 0.7;
    vec3 c = mix(vec3(0.012, 0.030, 0.085), vec3(0.07, 0.17, 0.31), smoothstep(0.0, 0.75, h)); c = mix(c, vec3(0.42, 0.36, 0.50), smoothstep(0.68, 1.02, h) * 0.75);
    c += night(P + m * 0.01, 0.14) * smoothstep(0.75, 0.2, h);
    vec2 q = P - vec2(0.0, -0.13) + m * 0.02; float r = length(q);
    vec3 moon = mix(vec3(1.0, 0.95, 0.84), vec3(0.86, 0.80, 0.76), smoothstep(0.42, 0.62, fbm(q * 7.0 + 4.0)));
    moon = mix(moon, vec3(0.86, 0.12, 0.10) * (0.7 + 0.5 * moon.g), fail); vec3 halo = mix(vec3(0.55, 0.66, 0.85), vec3(0.8, 0.1, 0.1), fail);
    c += halo * (0.32 * exp(-max(r - 0.26, 0.0) * 8.0)); c = mix(c, moon, cut(r - 0.262));
    vec2 a = clouds(P + vec2(time * 0.004, 0.0) + m * 0.035, 0.22, 0.34, 0.15, 2.0, normalize(-q + vec2(0.0, -0.05)));
    c = mix(c, mix(cel(vec3(0.06, 0.12, 0.25), vec3(0.17, 0.26, 0.44), vec3(0.72, 0.74, 0.86), a.y), vec3(0.30, 0.05, 0.10), fail * 0.7), a.x * 0.96);
    vec2 b = clouds(P + vec2(time * 0.008 + 3.0, 0.0) + m * 0.06, 0.25, 0.20, 0.12, 7.0, normalize(-q));
    return mix(c, mix(cel(vec3(0.03, 0.07, 0.16), vec3(0.09, 0.16, 0.30), vec3(0.42, 0.48, 0.66), b.y), vec3(0.16, 0.02, 0.06), fail * 0.7), b.x);
}
float gate(vec2 p) {
    float d = max(abs(abs(p.x) - 0.205 - 0.03 * p.y) - 0.0165, abs(p.y - 0.03) - 0.235);
    d = min(d, box(p - vec2(0.0, -0.095), vec2(0.262, 0.0115))); d = min(d, box(p - vec2(0.0, -0.135), vec2(0.016, 0.030)));
    float y = p.y + 0.195 + 0.32 * p.x * p.x; return min(d, max(abs(y) - 0.024 - 0.02 * abs(p.x), abs(p.x) - 0.335 + 0.5 * y));
}
vec3 wood(vec2 p) {
    float y = p.y + 0.195 + 0.32 * p.x * p.x; vec3 c = mix(vec3(0.46, 0.085, 0.085), vec3(0.20, 0.035, 0.065), smoothstep(-0.2, 0.27, p.y));
    if (abs(p.x) < 0.34 && y < 0.0 && y > -0.04) c = vec3(0.055, 0.05, 0.085);
    float in1 = abs(abs(p.x) - 0.205 - 0.03 * p.y); if (p.y > -0.08) c *= abs(p.x) < 0.205 + 0.03 * p.y ? 1.45 : 0.75;
    return p.y > 0.215 ? vec3(0.045, 0.045, 0.075) : c;
}
vec4 lamp(float i) { float d = pow(i / 10.0, 0.62), s = mod(i, 2.0) < 0.5 ? -1.0 : 1.0; return vec4(s * mix(0.50, 0.115, d), mix(0.415, 0.225, d) + 0.004 * sin(time + i * 2.0), mix(0.040, 0.0085, d), 0.0); }
vec3 scene(vec2 uv) {
    vec2 P = (uv - 0.5) * vec2(aspect, 1.0) - vec2(0.10, 0.0), c0 = vec2(0.0, 0.03); P = c0 + (P - c0) * (1.0 - 0.88 * launch * launch * (3.0 - 2.0 * launch));
    vec3 col; vec2 W = vec2(0.0); float dy = P.y - SEA;
    if (dy < 0.0) col = heaven(P);
    else {
        float z = 1.0 / (dy + 0.035); vec2 w = vec2(P.x * z, z);
        W = (vec2(noise(w * vec2(2.2, 3.0) + time * 0.5), noise(w * vec2(3.0, 5.0) - time * 0.6)) - 0.5) * vec2(0.05, 0.05) * smoothstep(0.0, 0.10, dy);
        for (int k = 0; k < 4; k++) { vec4 p = k == 0 ? p0 : k == 1 ? p1 : k == 2 ? p2 : p3; float a = time - p.z; if (p.w > 0.0 && a > 0.0 && a < 3.0) { vec2 v = (P - vec2(0.0, 0.27)) * vec2(1.0, 3.4); float r = length(v) - a * 0.42; W += p.w * 0.022 * sin(r * 60.0) * exp(-r * r * 140.0) * exp(-a); } }
        col = heaven(vec2(P.x + W.x, max(SEA - dy * 1.35 + W.y * 0.7, -0.5))) * vec3(0.55, 0.62, 0.74);
        col = mix(col, vec3(0.012, 0.035, 0.085), smoothstep(0.05, 0.34, dy) * 0.62);
        col += vec3(0.55, 0.62, 0.75) * smoothstep(0.80, 0.86, noise(w * vec2(1.6, 7.0) + time * vec2(0.3, 0.5))) * exp(-P.x * P.x * 14.0) * 0.55 * (1.0 - fail);
        vec2 rp = vec2(P.x + W.x * 0.9, 0.53 - P.y + W.y); if (P.y > 0.262) col = mix(col, vec3(0.045, 0.022, 0.05), cut(gate(rp)) * 0.85);
    }
    col = mix(col, wood(P), cut(gate(P)));
    float rope = P.y + 0.062 - 0.10 * (P.x * P.x) / 0.04 * 0.25 - 0.0; if (abs(P.x) < 0.19) { col = mix(col, vec3(0.83, 0.74, 0.55), cut(abs(rope) - 0.0065));   // straw rope and paper streamers
        for (int k = -1; k <= 1; k++) { vec2 q = P - vec2(float(k) * 0.095, -0.036 + (k == 0 ? -0.018 : 0.0)); q.x += 0.006 * sin(time * 1.4 + q.y * 30.0 + float(k)); q.x -= 0.008 * (step(0.5, fract(q.y * 26.0)) - 0.5); col = mix(col, vec3(0.93), cut(box(q, vec2(0.0085, 0.028)))); } }
    for (int k = 10; k >= 0; k--) {                                         // a floating lantern for every letter
        float i = float(k), on = max(key(i), launch) * (1.0 - fail) * (0.92 + 0.08 * sin(time * 7.0 + i * 3.0) * busy); vec4 l = lamp(i); vec2 q = (P - l.xy) / l.z;
        float gl = exp(-dot(q, q) * 0.16); col += vec3(1.0, 0.45, 0.14) * gl * 0.55 * on;
        if (q.y > 1.0) { vec2 r = vec2(q.x + W.x / l.z * 1.3, q.y - 1.0); col += vec3(1.0, 0.50, 0.17) * on * 0.62 * smoothstep(1.0, 0.5, abs(r.x)) * exp(-r.y * 0.50) * (0.7 + 0.3 * sin(r.y * 9.0 - time * 3.0)); }
        float b = box(q - vec2(0.0, 0.0), vec2(0.66 + 0.10 * q.y * -1.0, 0.92)); if (b < 0.02) {
            vec3 paper = mix(vec3(0.085, 0.085, 0.14), mix(vec3(1.0, 0.86, 0.52), vec3(1.0, 0.48, 0.15), smoothstep(0.0, 1.0, length(q - vec2(0.0, 0.2)))) * 1.15, on);
            float fr = step(0.80, abs(q.y)) + step(abs(abs(q.x) - 0.66 + 0.1 * q.y), 0.075); col = mix(col, mix(paper, vec3(0.13, 0.045, 0.045), min(fr, 1.0)), cut(b * l.z)); } }
    for (int k = 0; k < 12; k++) { float i = float(k), a = time * (0.12 + 0.03 * hash(vec2(i, 1.0))) + i * 9.0; vec2 f = vec2(sin(a * 1.3 + i) * 0.75, 0.16 + 0.22 * sin(a * 1.9 + i * 2.0)); f += ((mouse - 0.5) * vec2(aspect, 1.0) - f) * 0.30;
        float d = length(P - f); col += vec3(0.85, 1.0, 0.55) * (exp(-d * d * 90000.0) + 0.16 * exp(-d * 70.0)) * (0.5 + 0.5 * sin(a * 11.0)) * (1.0 - fail); }
    return mix(col, vec3(1.0, 0.90, 0.70), smoothstep(0.55, 1.0, launch));
}
