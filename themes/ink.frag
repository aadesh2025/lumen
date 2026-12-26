float bloom(vec4 p, vec2 P) {
    float a = time - p.z; if (p.w <= 0.0 || a < 0.0 || a > 7.0) return 0.0;
    vec2 v = P - (p.xy - 0.5) * vec2(aspect, 1.0);
    float n = fbm(v * 9.0 + p.z * 3.7) - 0.5, r = 0.115 * p.w * (1.0 - exp(-a * 1.7)) + 0.012 * a;
    float d = length(v) + n * 0.11 * min(1.0, a);
    float edge = smoothstep(r, r - 0.02 - 0.03 * a, d);
    return edge * (0.55 + 0.45 * smoothstep(r - 0.05, r, d)) * exp(-a * 0.75);
}
float ridge(vec2 P, float s, float base, float amp, float seed) {
    float n = noise(vec2(P.x * s + seed, seed)) * 0.62 + noise(vec2(P.x * s * 2.7 + seed, 3.0)) * 0.26 + noise(vec2(P.x * s * 7.0, seed)) * 0.12;
    return P.y - (base - amp * n);
}
vec3 scene(vec2 uv) {
    vec2 P = (uv - 0.5) * vec2(aspect, 1.0), M = (mouse - 0.5) * vec2(aspect, 1.0);
    float fibre = noise(P * vec2(240.0, 34.0)) * 0.5 + noise(P * vec2(26.0, 310.0) + 4.0) * 0.5;
    vec3 paper = vec3(0.945, 0.952, 0.945) - 0.035 * fibre - 0.03 * fbm(P * 2.2), inkc = vec3(0.075, 0.095, 0.150);
    float ink = 0.0;
    for (int k = 0; k < 4; k++) {                                           // mountains fading into mist
        float i = float(k); float d = ridge(P + vec2((mouse.x - 0.5) * 0.030 * (i + 1.0) + time * 0.0022 * i, 0.0), 1.5 + 0.5 * i, 0.31 + 0.075 * i, 0.27 - 0.03 * i, i * 13.0 + 2.0);
        float mist = exp(-max(d, 0.0) * (8.5 - i)) * (0.75 + 0.5 * fbm(P * vec2(5.0, 9.0) + i + time * 0.02));
        ink = mix(ink, (0.17 + 0.13 * i) * mist, smoothstep(-0.0015, 0.0045, d)); }
    vec2 w = P + 0.10 * (vec2(fbm(P * 3.0 + time * 0.09), fbm(P * 3.0 - time * 0.08 + 8.0)) - 0.5);   // wet cloud under the hand
    ink += 0.20 * exp(-pow(length(w - M) * 5.0, 2.0)) * (0.4 + fbm(w * 8.0 - time * 0.1));
    ink = max(ink, 0.80 * min(1.0, SUM8(bloom, P)));
    vec2 C = P - vec2(0.0, -0.08); float r = length(C), an = atan(C.x, C.y);          // the brush circle
    float u = (an + PI) / (2.0 * PI); u = fract(u + 0.04 + 0.03 * busy * sin(time * 5.0));
    float done = min(count / 11.0, 1.0) * 0.965; done = mix(done, 1.0, launch);
    float wid = 0.030 * (0.55 + 0.75 * sin(u * 2.6 + 0.35)) + 0.005 * (noise(vec2(u * 26.0, 1.0)) - 0.5);
    float R = 0.285 + 0.010 * sin(u * 6.28 + 1.0) - 0.016 * u, off = (r - R) / wid;
    float hair = noise(vec2(off * 9.0 + 20.0, u * 5.0)) * 0.7 + noise(vec2(off * 24.0, u * 11.0)) * 0.3;
    float stroke = smoothstep(1.0, 0.86, abs(off) + 0.10 * noise(vec2(u * 90.0, off * 2.0))) * smoothstep(done + 0.004, done - 0.014, u + 0.012 * noise(vec2(off * 7.0, 2.0)));
    stroke *= mix(1.0, smoothstep(0.22, 0.58, hair), smoothstep(0.25, 1.0, u));
    ink = max(ink, stroke * 0.95 * step(0.001, count + launch));
    ink = max(ink, 0.035 * wake * smoothstep(1.0, 0.6, abs(off)));
    float spill = smoothstep(0.62, 0.70, fbm(P * 2.6 + 4.0) + 0.62 * fail + 0.20 * length(P) - 0.30) * smoothstep(0.0, 0.25, fail);
    ink = max(ink, spill * 0.92);
    vec3 col = mix(paper, inkc, clamp(ink, 0.0, 1.0));
    vec2 S = P - vec2(0.36 * aspect, -0.30);                                 // red sun
    float sun = smoothstep(0.004, -0.004, length(S) - 0.055 + 0.006 * (fbm(P * 24.0) - 0.5));
    col = mix(col, vec3(0.83, 0.16, 0.11) * (0.94 + 0.1 * fibre), sun * (1.0 - spill));
    float open = launch * launch * 1.5, big = smoothstep(0.006, -0.006, r - open + 0.05 * (fbm(P * 6.0) - 0.5) * launch);
    col = mix(col, vec3(0.83, 0.16, 0.11) * (0.95 + 0.08 * fibre), big * step(0.02, launch));
    return mix(col, col * vec3(1.0, 0.72, 0.68), fail * 0.35);
}
