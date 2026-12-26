// ---- anime face, drawn in layers. Units: eyes at y=0, chin at 0.42, top of the head near -0.55
float PX = 0.002, OPEN = 1.0, ANGER = 0.0, SMILE = 0.0, SMIRK = 0.0, MOUTH = 0.0, GLOW = 0.0, FANG = 0.0; vec2 GZ = vec2(0.0), TURN = vec2(0.0);
vec3 LINE = vec3(0.045, 0.025, 0.055), IRIS, SKIN, SHADE, LASH, HL, HM, HD, RIML, RIMR;
float fc(float d) { return smoothstep(PX, -PX, d); }
void ink(inout vec3 c, float d, vec3 col, float w) { c = mix(c, LINE, fc(d - w)); c = mix(c, col, fc(d)); }
float lock(vec2 p, vec2 a, vec2 b, float w, float bend) { vec2 d = b - a; float L = length(d); vec2 u = d / L, q = p - a; float al = dot(q, u), t = clamp(al / L, 0.0, 1.0); return max(abs(dot(q, vec2(-u.y, u.x)) - bend * 4.0 * t * (1.0 - t)) - w * (1.0 - pow(t, 1.7)), max(-al - w * 0.5, al - L)); }
float faceW(float y) { float j = clamp((y - 0.17) / 0.25, 0.0, 1.0); return 0.292 - 0.040 * smoothstep(-0.04, 0.20, y) - 0.195 * pow(j, 1.55); }
float faceD(vec2 p) { return max((abs(p.x) - faceW(p.y)) * 0.85, max(p.y - 0.425 + 2.2 * p.x * p.x, -p.y - 0.40)); }
vec3 rimmed(vec3 c, float d, float x, float w) { return c + (x < 0.0 ? RIML : RIMR) * smoothstep(-w, 0.0, d) * smoothstep(0.02, 0.16, abs(x)); }
vec3 hairc(vec2 p) { float a = atan(p.x, -(p.y + 0.06)), r = length(p - vec2(0.0, -0.10)); float s = noise(vec2(a * 11.0, r * 3.0)) * 0.6 + noise(vec2(a * 31.0, r * 5.0)) * 0.4; float ring = exp(-pow((r - 0.27 - 0.03 * s) * 17.0, 2.0)); vec3 c = mix(HD, HM, smoothstep(0.30, 0.44, s + 0.25 * r)); return mix(c, HL, smoothstep(0.50, 0.62, s * 0.75 + 0.42 * ring)); }
void eye(inout vec3 c, vec2 f, float s) {
    vec2 e = vec2(f.x * s - 0.132, f.y - 0.012); e.y += 0.13 * e.x; float u = e.x / 0.090, k = max(0.0, 1.0 - u * u), op = clamp(OPEN, 0.0, 1.25);
    float cy = 0.016 * (1.0 - min(op, 1.0)) * k, up = cy - 0.054 * op * pow(k, 0.72) + ANGER * 0.030 * op * smoothstep(0.5, -1.0, u), lo = max(cy + 0.026 * sqrt(max(op, 0.0)) * k, up);
    if (abs(u) < 1.0 && e.y > up && e.y < lo) {
        vec3 w = mix(vec3(0.95, 0.96, 1.0), SHADE * 0.85 + 0.08, smoothstep(up + 0.022, up + 0.010, e.y)); vec2 i = e - vec2(GZ.x * s, GZ.y - 0.008) * vec2(0.030, 0.016) - vec2(-0.004, -0.007); float r = length(i * vec2(1.08, 0.94)), a = atan(i.y, i.x);
        vec3 ir = mix(IRIS * 0.28, IRIS, smoothstep(-0.026, 0.028, i.y)); ir = mix(ir, mix(IRIS, vec3(1.0), 0.55), smoothstep(0.55, 0.85, noise(vec2(a * 5.0, 2.0))) * smoothstep(0.012, 0.030, r) * 0.7); ir = mix(ir, IRIS * 0.16, smoothstep(0.035, 0.040, r)); ir = mix(ir, mix(vec3(0.02, 0.01, 0.03), IRIS * 0.35, GLOW * 0.35), fc(r - 0.0150)); ir += GLOW * IRIS * 0.45;
        w = mix(w, ir, fc(r - 0.0425)); w = mix(w, vec3(1.0), fc(length(i - vec2(-0.014 * s, -0.016)) - 0.0085)); w = mix(w, vec3(1.0), 0.8 * fc(length(i - vec2(0.013 * s, 0.017)) - 0.0042)); c = w; }
    float th = 0.0055 + 0.0085 * smoothstep(-1.0, 0.7, u); float wing = max(abs(e.y - up + 0.004 - 0.030 * max(u - 1.0, 0.0)) - th * smoothstep(1.30, 0.75, abs(u)), abs(u) - 1.26); c = mix(c, LASH, fc(wing)); c = mix(c, LASH, 0.75 * fc(max(abs(e.y - lo) - 0.0022, max(abs(u) - 0.92, -u - 0.25)))); c = mix(c, SHADE * 0.55, 0.75 * fc(max(abs(e.y - up + 0.026 + 0.004 * u) - 0.0016, abs(u - 0.05) - 0.72)));
    c += IRIS * GLOW * 0.42 * exp(-length(e * vec2(0.8, 1.3)) * 17.0) * min(op, 1.0);
    vec2 b = vec2(f.x * s, f.y + 0.012 * op); c = mix(c, LASH * 0.9 + HD * 0.12, fc(lock(b, vec2(0.040, -0.078 + 0.036 * ANGER), vec2(0.236, -0.112 - 0.006 * ANGER), 0.0155, 0.012)));
}
void mouth(inout vec3 c, vec2 f) {
    vec2 m = f - vec2(0.0, 0.262); float hw = 0.070 + 0.052 * SMILE + 0.012 * MOUTH, u = m.x / hw, k = max(0.0, 1.0 - u * u), top = -SMILE * 0.046 * u * u - SMIRK * 0.026 * u + 0.010 * SMILE, O = MOUTH * 0.118 * pow(k, 0.55); float y = m.y - top;
    if (abs(u) < 1.0 && y > 0.0 && y < O) { vec3 w = mix(vec3(0.30, 0.02, 0.05), vec3(0.11, 0.005, 0.03), smoothstep(0.0, 0.08, y)); w = mix(w, vec3(0.80, 0.27, 0.32), fc(length((vec2(m.x, y) - vec2(0.0, O + 0.012)) * vec2(0.62, 1.0)) - 0.034) * step(0.045, O)); float tooth = 0.021 + FANG * 0.017 * smoothstep(0.013, 0.0, abs(abs(m.x) - 0.052)); w = mix(w, vec3(0.97, 0.95, 0.93) - 0.10 * smoothstep(0.010, 0.0, y), fc(y - min(tooth, O))); w = mix(w, vec3(0.90, 0.87, 0.86), fc(O - y - 0.013) * step(0.050, MOUTH * 0.118) * step(0.5, FANG)); if (y < tooth || (FANG > 0.5 && O - y < 0.013)) w = mix(w, vec3(0.55, 0.42, 0.45), smoothstep(0.0013, 0.0003, abs(fract(m.x * 46.0) - 0.5) / 46.0) * 0.55); c = w; }
    float lw = 0.0036 * smoothstep(1.06, 0.6, abs(u)) + 0.0008; if (abs(u) < 1.06) { c = mix(c, LINE, fc(abs(y) - lw)); if (O > 0.004) c = mix(c, LINE, fc(abs(y - O) - lw * 0.8)); } float dim = length((vec2(abs(m.x), m.y) - vec2(hw * 1.07, -SMILE * 0.048)) * vec2(1.0, 0.55)) - 0.0058; c = mix(c, SHADE * 0.6, fc(dim) * SMILE * step(m.x * SMIRK, 0.02));
    c = mix(c, SHADE * 0.75, 0.8 * fc(max(abs(m.y - O - 0.036) - 0.0020, abs(m.x) - 0.024)));
}
void skin(inout vec3 c, vec2 p) {
    float d = faceD(p); for (int k = 0; k < 2; k++) { float s = k == 0 ? -1.0 : 1.0; vec2 q = vec2(p.x * s - 0.292, p.y - 0.040); float e = length(rot(0.18) * q * vec2(1.0, 0.60)) - 0.043; vec3 ec = mix(SKIN, SHADE, 0.55); ec = mix(ec, SHADE * 0.62, fc(length((q - vec2(0.006, 0.0)) * vec2(1.0, 0.52)) - 0.022)); ink(c, e, rimmed(ec, e, p.x, 0.02), 0.0045); }
    vec2 f = p - TURN * vec2(0.034, 0.020); vec3 b = SKIN; float sh = p.x + 0.045 * sin(p.y * 9.0 + 0.8) - 0.150 - 0.10 * smoothstep(0.12, 0.40, p.y) * -1.0; b = mix(b, SHADE, smoothstep(-0.004, 0.004, sh)); b = mix(b, SHADE, smoothstep(-0.150, -0.162, p.y + 0.03 * sin(p.x * 34.0))); b = mix(b, SKIN * vec3(1.02, 0.80, 0.78), 0.30 * smoothstep(0.075, 0.0, length((vec2(abs(f.x), f.y) - vec2(0.175, 0.125)) * vec2(0.8, 1.5))));
    ink(c, d, rimmed(b, d, p.x, 0.040), 0.0055);
    if (d < 0.0) { c = mix(c, SHADE, fc(max(max(f.y - 0.150, 0.075 - f.y), max(f.x - 0.004 - 0.30 * (f.y - 0.075), -f.x + 0.002)))); c = mix(c, SHADE * 0.45, fc(seg(f, vec2(-0.012, 0.153), vec2(0.010, 0.156)) - 0.0024)); eye(c, f, -1.0); eye(c, f, 1.0); mouth(c, f); }
}
// spiky hair behind and on top. R = size, wide = how far round the head
float mane(vec2 p, float R, float wide, float w, float seed) { float d = length((p - vec2(0.0, -0.165)) * vec2(1.0, 0.92)) - 0.315; for (int k = 0; k < 13; k++) { float i = float(k), h = hash(vec2(i, seed)), a = (-1.0 + i / 6.0) * wide + 0.10 * (h - 0.5); vec2 u = vec2(sin(a), -cos(a)); float sw = 0.010 * sin(time * 1.9 + i * 1.3); d = min(d, lock(p, vec2(0.0, -0.165) + u * 0.20, vec2(sw, -0.165) + u * (R + 0.085 * h), w, 0.030 * (h - 0.5) + 0.022 * sign(a))); } return d; }
float body(vec2 p) { return max(abs(p.x) - mix(0.15, 0.80, pow(clamp((p.y - 0.50) / 0.34, 0.0, 1.0), 0.62)), 0.50 - p.y); }
void neck(inout vec3 c, vec2 p) { float d = max(abs(p.x) - 0.118 - 0.10 * smoothstep(0.48, 0.66, p.y), abs(p.y - 0.46) - 0.24); vec3 b = mix(SKIN, SHADE, smoothstep(0.530, 0.520, p.y - 0.9 * abs(p.x) * abs(p.x) + 0.10 * p.x)); ink(c, d, rimmed(b, d, p.x, 0.03), 0.005); }
// open hand, fingers up; palm centre at 0,0
void palm(inout vec3 c, vec2 q, float curl) {
    for (int k = 0; k < 4; k++) { float i = float(k) - 1.5; vec2 a = vec2(i * 0.036, -0.045), b = vec2(i * 0.056, -0.112 + 0.010 * i * i), e = vec2(i * 0.064 * (1.0 - 0.4 * curl), mix(-0.186, -0.140, curl) + 0.013 * i * i); float d = min(seg(q, a, b), seg(q, b, e)) - 0.0172; ink(c, d, mix(SKIN, SHADE, smoothstep(0.002, 0.008, q.x - mix(a.x, e.x, clamp((-q.y - 0.045) / 0.14, 0.0, 1.0)))), 0.0045); c = mix(c, SHADE * 0.7, 0.6 * fc(max(abs(q.y - b.y) - 0.0015, d + 0.004))); }
    float t = min(seg(q, vec2(-0.050, 0.020), vec2(-0.098, -0.030)), seg(q, vec2(-0.098, -0.030), vec2(-0.112, -0.088))) - 0.0185; ink(c, t, SKIN, 0.0045); float d = box(q - vec2(0.0, 0.006), vec2(0.046, 0.050)) - 0.024; ink(c, d, mix(SKIN, SHADE, smoothstep(0.018, 0.026, q.x + 0.3 * q.y)), 0.0045); c = mix(c, SKIN, fc(max(abs(q.x) - 0.062, abs(q.y + 0.055) - 0.016)) * step(-0.062, q.y)); c = mix(c, SHADE * 0.75, 0.7 * fc(seg(q, vec2(-0.030, -0.030), vec2(0.045, -0.020)) - 0.0015)); c = mix(c, SHADE * 0.75, 0.7 * fc(seg(q, vec2(-0.022, -0.012), vec2(-0.010, 0.048)) - 0.0015));
}
void fist(inout vec3 c, vec2 q) {
    float pal = box(q - vec2(0.0, 0.02), vec2(0.138, 0.080)) - 0.030; ink(c, pal, SHADE * 0.8, 0.006); for (int k = 0; k < 4; k++) { float i = float(k); vec2 e = vec2(-0.117 + 0.078 * i, -0.028 - 0.014 * sin((i + 0.6) * 1.05)); float f = box(q - e, vec2(0.0165, 0.052)) - 0.021; vec2 n = (q - e) / vec2(0.038, 0.073); vec3 t = cel(SHADE * 0.62, mix(SHADE, SKIN, 0.4), SKIN, 0.62 - 0.40 * n.x - 0.42 * n.y); t = mix(t, t * 0.55, smoothstep(0.004, 0.0, abs(q.y - e.y - 0.010 - 0.006 * n.x * n.x)) * 0.8); ink(c, f, t, 0.005); }
    float th = seg(q, vec2(-0.150, 0.055), vec2(0.045, 0.074)) - 0.0275; ink(c, th, cel(SHADE * 0.62, mix(SHADE, SKIN, 0.4), SKIN, 0.62 - (q.y - 0.064) * 15.0 - q.x), 0.005); c = mix(c, vec3(1.0, 0.88, 0.82), 0.75 * fc(box(q - vec2(0.040, 0.066), vec2(0.014, 0.008)) - 0.005));
}
// comic speed lines rushing out of a point
float rush(vec2 P, float inner) { float r = length(P), a = atan(P.y, P.x); vec2 U = vec2(cos(a), sin(a)); float f = floor(time * 14.0), s = noise(U * 23.0 + f * 3.1) * 0.55 + noise(U * 57.0 + f * 7.7) * 0.45; return smoothstep(0.60, 0.74, s) * smoothstep(inner, inner + 0.40, r); }
float thump() { float k = 0.0; for (int i = 0; i < 8; i++) { vec4 p = i == 0 ? p0 : i == 1 ? p1 : i == 2 ? p2 : i == 3 ? p3 : i == 4 ? p4 : i == 5 ? p5 : i == 6 ? p6 : p7; float a = time - p.z; if (p.w > 0.0 && a > 0.0 && a < 1.0) k += p.w * exp(-a * 8.0); } return min(k, 1.4); }
float blink() { float t = fract(time * 0.23); return 1.0 - smoothstep(0.030, 0.012, abs(t - 0.5)); }
float stage(float a, float b) { return smoothstep(a, b, launch); }
