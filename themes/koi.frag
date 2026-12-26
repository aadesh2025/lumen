vec2 wave(vec4 p, vec2 P) {
    float a = time - p.z; if (p.w <= 0.0 || a < 0.0 || a > 3.0) return vec2(0.0);
    vec2 v = P - (p.xy - 0.5) * vec2(aspect, 1.0); float d = length(v), f = a * 0.42;
    return p.w * v / (d + 0.02) * sin((d - f) * 70.0) * exp(-pow((d - f) * 14.0, 2.0)) * exp(-a * 1.3);
}
vec2 path(float i, float t) {
    float s = 0.16 + 0.03 * i; vec2 M = (mouse - 0.5) * vec2(aspect, 1.0);
    vec2 roam = vec2(sin(t * s + i * 2.1) * 0.74, cos(t * s * 1.37 + i * 1.3) * 0.40);
    vec2 near = M + 0.17 * vec2(cos(t * (0.55 + 0.05 * i) + i * 1.26), sin(t * (0.55 + 0.05 * i) + i * 1.26));
    vec2 c = mix(roam, near, 0.62);
    return c + normalize(c + 0.01) * fail * 1.3;
}
// returns coverage; tint out
float fish(float i, vec2 P, out vec3 tint) {
    vec2 c = path(i, time), dir = normalize(c - path(i, time - 0.08) + 1e-5);
    vec2 q = P - c; tint = vec3(1.0);
    float L = 0.105 + 0.018 * sin(i * 4.0);
    if (dot(q, q) > L * L * 3.4) return 0.0;
    q = vec2(dot(q, dir), dot(q, vec2(-dir.y, dir.x))) / L;
    q.y += sin(q.x * 3.4 + time * 5.5 + i) * 0.11 * smoothstep(0.7, -1.2, q.x);
    float w = 0.24 * sqrt(max(0.0, 1.0 - pow((q.x - 0.12) / 0.90, 2.0))) * smoothstep(-1.0, 0.4, q.x + 0.25);
    float body = smoothstep(0.02, -0.02, abs(q.y) - w - 0.025 * step(-0.72, q.x));
    if (q.x > 1.0 || q.x < -0.82) body = 0.0;
    float t = -q.x - 0.68;
    float tail = smoothstep(0.03, -0.02, abs(q.y) - t * 0.62) * step(0.0, t) * smoothstep(0.62, 0.5, t + 0.35 * (0.3 - abs(q.y)));
    vec2 f = vec2(q.x - 0.34, abs(q.y) - 0.20); f = rot(-0.9) * f;
    float fin = smoothstep(0.02, -0.02, length(f * vec2(0.9, 2.4)) - 0.21);
    vec3 orange = mod(i, 3.0) < 0.5 ? vec3(0.93, 0.29, 0.10) : mod(i, 3.0) < 1.5 ? vec3(0.96, 0.52, 0.08) : vec3(0.88, 0.17, 0.12);
    float spot = smoothstep(0.47, 0.55, noise(q * vec2(2.3, 2.8) + i * 9.1));
    tint = mix(vec3(0.99, 0.97, 0.93), orange, spot) * (1.0 - 0.32 * smoothstep(0.3, 1.0, abs(q.y) / (w + 0.02)));
    tint = mix(tint, vec3(0.05), smoothstep(0.045, 0.02, length(vec2(q.x - 0.78, abs(q.y) - 0.10))));
    if (body < 0.5) tint = mix(vec3(1.0, 0.95, 0.9), orange, 0.35);
    return max(body, max(tail, fin) * 0.72);
}
float caustic(vec2 p) {
    float a = noise(p * 5.0 + vec2(time * 0.25, -time * 0.18)), b = noise(p * 5.0 * rot(1.1) - vec2(time * 0.2, time * 0.22) + 9.0);
    return pow(1.0 - abs(a - b), 9.0);
}
vec3 scene(vec2 uv) {
    vec2 P = (uv - 0.5) * vec2(aspect, 1.0); vec2 W = SUM8(wave, P);
    vec2 D = P + W * 0.018 + (vec2(noise(P * 4.0 + time * 0.3), noise(P * 4.0 - time * 0.27 + 5.0)) - 0.5) * 0.012;
    float deep = fbm(D * 1.7 + 3.0);
    vec3 col = mix(vec3(0.72, 0.90, 0.80), vec3(0.36, 0.69, 0.63), smoothstep(0.25, 0.8, deep + 0.28 * length(P)));
    vec2 g = D * 13.0, gi = floor(g); float md = 9.0, id = 0.0;              // pebbles on the bottom
    for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) {
        vec2 o = vec2(x, y); float h = hash(gi + o); vec2 r = o + 0.5 + 0.38 * vec2(sin(h * 40.0), cos(h * 70.0)) - fract(g);
        float d = dot(r, r); if (d < md) { md = d; id = h; } }
    col *= 0.93 + 0.12 * id * smoothstep(0.5, 0.05, md);
    col += vec3(0.95, 1.0, 0.85) * caustic(D) * 0.20;
    vec3 t; float dark = 0.0;
    for (int i = 0; i < 5; i++) dark = max(dark, fish(float(i), D + vec2(-0.018, -0.030), t));
    col *= 1.0 - 0.30 * dark;
    for (int i = 0; i < 5; i++) { float m = fish(float(i), D, t); col = mix(col, t * (0.93 + 0.12 * caustic(D)), m); }
    col = mix(col, vec3(0.84, 0.96, 0.90), 0.62 * wake * (1.0 - launch) * exp(-pow(length((P - vec2(0.0, 0.045)) * vec2(1.0, 2.1)) * 4.2, 4.0)));   // calm patch behind the words
    for (int k = 0; k < 12; k++) {                                          // a lotus for every letter
        float i = float(k), s = pop(key(i)); if (s <= 0.0) continue;
        float a = i / 12.0 * 2.0 * PI - PI / 2.0; vec2 q = P + W * 0.01 - vec2(0.0, 0.045) - 0.305 * vec2(cos(a) * 1.2, sin(a));
        q = rot(i * 1.7 + 0.05 * sin(time * 0.7 + i)) * q / (s * (1.0 + 0.25 * launch));
        if (length(q) > 0.13) continue; float r = length(q), b = atan(q.y, q.x);
        float pad = smoothstep(0.004, -0.004, r - 0.082) * smoothstep(0.10, 0.16, abs(b));
        col *= 1.0 - 0.25 * smoothstep(0.02, -0.02, length(q + vec2(-0.008, -0.012)) - 0.08);
        col = mix(col, mix(vec3(0.16, 0.47, 0.30), vec3(0.32, 0.63, 0.36), r / 0.08 + 0.15 * sin(b * 14.0)), pad);
        for (int l = 0; l < 3; l++) {
            float f = float(l), R = 0.062 - 0.016 * f, pe = R * (0.60 + 0.40 * pow(abs(cos(b * 4.0 + f * 0.6)), 0.7));
            vec3 pc = mix(vec3(1.0, 0.97, 0.96), vec3(0.95, 0.47, 0.60), smoothstep(R * 0.35, R, r));
            col = mix(col, pc * (0.90 + 0.05 * f), smoothstep(0.003, -0.003, r - pe)); }
        col = mix(col, vec3(1.0, 0.80, 0.22), smoothstep(0.003, -0.003, r - 0.012));
    }
    col += (W.x * 0.5 - W.y) * 0.16;
    col = mix(col, col * vec3(1.12, 0.45, 0.40), fail * 0.75);
    return mix(col, vec3(0.97, 1.0, 0.97), smoothstep(0.0, 1.0, launch * 1.7 - length(P) * 0.55) * step(0.001, launch));
}
