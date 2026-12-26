const float SEA = 0.23;
float roof(vec2 p, float w, float h) { float t = clamp(p.y / h, 0.0, 1.0), e = w * (0.26 + 0.74 * t * t) , lift = 0.045 * smoothstep(0.55, 1.0, abs(p.x) / w); return max(abs(p.x) - e, max(-p.y - lift * 0.2, p.y - h + lift)); }
vec4 shrine(vec2 p) {                                                       // colour, solid
    float d = roof(p - vec2(0.0, -0.36), 0.25, 0.120), f = 9.0; d = min(d, roof(p - vec2(0.0, -0.175), 0.36, 0.115)); d = min(d, box(p - vec2(0.0, -0.375), vec2(0.075, 0.018))); d = min(d, box(p - vec2(0.0, -0.215), vec2(0.150, 0.05))); d = min(d, box(p - vec2(0.0, 0.06), vec2(0.225, 0.135)));
    d = min(d, seg(vec2(abs(p.x), p.y), vec2(0.07, -0.39), vec2(0.135, -0.455)) - 0.010 * clamp((p.y + 0.47) / 0.06, 0.1, 1.0));
    float s = cut(d); vec3 c = mix(vec3(0.10, 0.030, 0.035), vec3(0.030, 0.010, 0.018), smoothstep(-0.4, 0.2, p.y)); c += vec3(0.42, 0.06, 0.04) * smoothstep(-0.010, 0.0, d); if (abs(fract(p.x * 42.0) - 0.5) < 0.16 && p.y < -0.06 && (p.y > -0.17 || p.y < -0.25)) c *= 1.7;
    vec2 m = p - vec2(0.0, 0.065); float mo = length(m * vec2(0.62, 1.0)) - 0.105; if (mo < 0.0 && p.y < 0.19) { float up = -0.036 - 0.010 * cos(m.x * 14.0) + 0.045 * abs(fract(m.x * 16.0) - 0.5), lo = 0.040 + 0.010 * cos(m.x * 14.0) - 0.050 * abs(fract(m.x * 16.0 + 0.5) - 0.5); float throat = exp(-dot(m, m) * 90.0); c = m.y > up && m.y < lo ? vec3(0.32, 0.015, 0.015) + vec3(1.0, 0.32, 0.08) * throat * (0.35 + 0.65 * min(count / 11.0, 1.0) + 0.3 * busy * sin(time * 12.0)) : vec3(0.78, 0.68, 0.55) * (0.55 + 0.45 * smoothstep(-0.10, 0.0, -abs(m.x))); if (mo > -0.010) c = vec3(0.25, 0.03, 0.04); }
    for (int k = 0; k < 2; k++) { float x = 0.185; vec2 q = vec2(abs(p.x) - x, p.y - 0.06); if (abs(q.x) < 0.013 && p.y > -0.075) c = vec3(0.16, 0.035, 0.035); }
    return vec4(c, s);
}
vec4 bones(vec2 P) {                                                        // heap of skulls
    vec4 o = vec4(0.0); for (int k = 0; k < 3; k++) { float f = float(k), s = 0.066 + 0.010 * f, x = P.x / s + f * 0.43, i = floor(x), h = hash(vec2(i, f)); float top = 0.150 + 0.036 * f + 0.05 * smoothstep(0.35, 0.85, abs(P.x)) * -1.0 + 0.012 * h; vec2 q = vec2(fract(x) - 0.5, (P.y - top) / s) ; if (h < 0.10) continue; q = rot((h - 0.5) * 0.9) * q;
        float d = min(length(q * vec2(1.0, 1.05)) - 0.46, box(q - vec2(0.0, 0.42), vec2(0.22, 0.20)) - 0.03); if (d < 0.0) { float sh = 0.30 + 0.55 * clamp(0.5 - q.y - 0.4 * q.x, 0.0, 1.0); vec3 c = vec3(0.72, 0.56, 0.47) * sh * (0.55 + 0.15 * f); vec2 e = vec2(abs(q.x) - 0.18, q.y - 0.08); c = mix(c, vec3(0.035, 0.008, 0.012), max(step(length(e * vec2(1.0, 0.9)), 0.125), step(abs(q.x) + abs(q.y - 0.26), 0.055))); if (q.y > 0.44) c *= 0.5 + 0.5 * step(0.25, fract(q.x * 9.0)); o = vec4(c, 1.0); } }
    return o;
}
vec3 world(vec2 P) {
    float h = P.y + 0.5; vec3 c = mix(vec3(0.055, 0.004, 0.014), vec3(0.42, 0.035, 0.035), smoothstep(0.0, 0.78, h)); vec2 S = P - vec2(0.24, -0.16) + (mouse - 0.5) * 0.02; float r = length(S); c += vec3(0.55, 0.05, 0.03) * exp(-max(r - 0.30, 0.0) * 6.0) * 0.7; c = mix(c, vec3(0.86, 0.13, 0.08) * (0.80 + 0.35 * fbm(S * 6.0)), cut(r - 0.30));
    float sm = fbm(vec2(P.x * 1.8 + time * 0.03, P.y * 5.0 - time * 0.02)); c = mix(c, vec3(0.10, 0.010, 0.020), smoothstep(0.45, 0.80, sm) * 0.75); vec2 T = P - vec2(0.24, 0.02) + (mouse - 0.5) * 0.035; vec4 s = shrine(T); c = mix(c, s.rgb, s.a); vec4 b = bones(P - vec2(0.24, 0.0) + (mouse - 0.5) * 0.05); return mix(c, b.rgb, b.a);
}
vec3 scene(vec2 uv) {
    vec2 P = (uv - 0.5) * vec2(aspect, 1.0); vec3 glow = vec3(0.0);
    for (int k = 0; k < 11; k++) {                                          // every letter is a cut through the whole picture
        float i = float(k), on = key(i); if (on <= 0.0) break; float an = (hash(vec2(i, 3.0)) - 0.5) * 2.5 + 0.4; vec2 n = vec2(-sin(an), cos(an)), c = vec2((hash(vec2(i, 5.0)) - 0.35) * 0.9, (hash(vec2(i, 7.0)) - 0.55) * 0.6); float d = dot(P - c, n), go = dot(P - c, vec2(n.y, -n.x)); float open = step(abs(go), on * 2.2);
        P += vec2(n.y, -n.x) * sign(d) * 0.0065 * on * open; float fresh = 1.0 - smoothstep(0.5, 1.0, on); glow += (mix(vec3(1.0, 0.16, 0.10), vec3(1.0), 0.35 + 0.65 * fresh) * smoothstep(0.0012 + 0.0025 * fresh, 0.0, abs(d)) * 0.85 + vec3(1.0, 0.10, 0.06) * exp(-abs(d) * 60.0) * (0.10 + 0.5 * fresh)) * open; }
    for (int k = 0; k < 2; k++) { vec4 p = k == 0 ? p0 : p1; }
    vec3 col; float dy = P.y - SEA; if (dy < 0.0) col = world(P);
    else { float z = 1.0 / (dy + 0.05); vec2 w = vec2(noise(vec2(P.x * z * 1.8, z * 2.4 + time * 0.5)), noise(vec2(P.x * z * 2.6, z * 4.0 - time * 0.4))) - 0.5; col = world(vec2(P.x + w.x * 0.05, SEA - dy * 1.2 + w.y * 0.04)) * vec3(0.72, 0.36, 0.36) + vec3(0.09, 0.0, 0.005); col += vec3(0.9, 0.25, 0.18) * smoothstep(0.80, 0.9, noise(vec2(P.x * z * 1.4, z * 6.0 + time * 0.4))) * 0.25; }
    col += glow; col = mix(col, vec3(dot(col, vec3(0.5, 0.3, 0.2))) * vec3(1.35, 0.05, 0.07) + vec3(0.12, 0.0, 0.0), fail * 0.8);
    if (launch > 0.0) { vec2 q = P - vec2(0.24, 0.08); float f = fire(q * 1.6), e = launch * 2.3 - length(q) * 1.05 + (f - 0.5) * 0.75; col = mix(col, flame(clamp(e * 0.75 + f * 0.35, 0.0, 1.0)), smoothstep(0.0, 0.22, e)); }
    return mix(col, vec3(1.0, 0.92, 0.72), smoothstep(0.75, 1.0, launch));
}
