float kick(vec4 p, vec2 q) { float a = time - p.z; return p.w <= 0.0 || a < 0.0 || a > 2.0 ? 0.0 : p.w * exp(-a * 2.2); }
vec3 heat(float t) {                                                        // ember red -> gold -> white -> ice blue
    vec3 c = mix(vec3(0.75, 0.10, 0.03), vec3(1.0, 0.46, 0.14), smoothstep(0.0, 0.35, t));
    c = mix(c, vec3(1.0, 0.90, 0.74), smoothstep(0.3, 0.65, t)); return mix(c, vec3(0.62, 0.82, 1.0), smoothstep(0.65, 1.1, t));
}
vec3 starf(vec3 d) {
    vec2 s = vec2(atan(d.z, d.x) * 2.6, d.y * 3.2); vec3 c = vec3(0.0);
    for (int k = 0; k < 2; k++) { vec2 g = s * (13.0 + 17.0 * float(k)), i = floor(g); float h = hash(i + float(k) * 9.0);
        c += step(0.80, h) * smoothstep(0.13, 0.0, length(fract(g) - 0.5 - 0.3 * vec2(sin(h * 90.0), cos(h * 50.0)))) * mix(vec3(1.0, 0.8, 0.65), vec3(0.7, 0.85, 1.0), hash(i + 2.0)) * (h - 0.76) * 4.5; }
    float n = fbm(s * 0.9 + 3.0); return c + vec3(0.06, 0.035, 0.07) * n * n * 1.6 + vec3(0.01, 0.03, 0.05) * fbm(s * 1.7);
}
vec3 scene(vec2 uv) {
    vec2 P = (uv - 0.5) * vec2(aspect, 1.0); P.y += 0.03; float boost = min(SUM8(kick, P), 2.0);
    P += fail * 0.012 * vec2(sin(time * 71.0), cos(time * 83.0));
    P = rot(0.22 + (mouse.x - 0.5) * 0.25) * P;
    float tilt = 0.17 + (mouse.y - 0.5) * 0.50, dist = mix(13.5 - 1.8 * wake, 1.2, pow(launch, 1.6)), swing = time * 0.02 + (mouse.x - 0.5) * 0.7;
    vec3 ro = dist * vec3(sin(swing) * cos(tilt), sin(tilt), cos(swing) * cos(tilt));
    vec3 f = -normalize(ro), r = normalize(cross(f, vec3(0, 1, 0))), u = cross(r, f);
    vec3 rd = normalize(f * 1.25 + r * P.x - u * P.y), pos = ro, v = rd, col = vec3(0.0);
    float temp = min(count / 11.0, 1.0), h2 = dot(cross(pos, v), cross(pos, v)), clear = 1.0; bool gone = false;
    float near = max(0.0, dist - 9.0); pos += v * near;
    for (int i = 0; i < 72; i++) {
        float r2 = dot(pos, pos), rr = sqrt(r2);
        if (rr < 1.0) { gone = true; break; } if (rr > 24.0 && dot(pos, v) > 0.0) break;
        float dt = clamp(rr * 0.13, 0.05, 0.9); vec3 old = pos;
        v += -1.5 * h2 * pos / (r2 * r2 * rr) * dt; pos += v * dt;
        if (old.y * pos.y < 0.0) {                                          // crossing the disc
            vec3 c = mix(old, pos, old.y / (old.y - pos.y)); float R = length(c.xz);
            if (R > 2.3 && R < 8.2) {
                float a = atan(c.z, c.x), sp = a + time * 2.6 / pow(R, 1.5) * 2.4; vec2 q = vec2(cos(sp), sin(sp));
                float n = fbm(q * R * 0.75 + R * 1.3) * 0.65 + noise(vec2(R * 7.5, 1.0) + q * 0.8) * 0.55;
                float in1 = smoothstep(2.3, 2.75, R) * smoothstep(8.2, 4.0, R), dens = in1 * smoothstep(0.22, 0.95, n + 0.25);
                float dop = 1.0 + 0.75 * dot(normalize(vec3(-c.z, 0.0, c.x)), -v / length(v)) * -1.0;
                float t = temp * 0.95 + 0.38 * smoothstep(5.5, 2.4, R) - 0.12 + 0.22 * boost;
                float spots = 0.0; for (int k = 0; k < 11; k++) { float kk = key(float(k)); if (kk <= 0.0) break;   // one hot star per letter
                    float RR = mix(8.5, 2.9 + 0.40 * float(k), kk), an = float(k) * 2.4 - time * 5.5 / pow(RR, 1.5) * (1.0 + busy * 0.0);
                    vec2 dd = c.xz - RR * vec2(cos(an), sin(an)); spots += kk * exp(-dot(dd, dd) * 7.0); }
                vec3 e = heat(t) * dens * dop * dop * (0.55 + 0.65 * temp + boost * 0.9 + 0.5 * busy * (0.5 + 0.5 * sin(time * 9.0))) * (3.4 / R);
                e += heat(t + 0.35) * spots * 2.6;
                e = mix(e, vec3(0.9, 0.05, 0.02) * dens * 0.8, fail * 0.9);
                col += clear * e; clear *= 1.0 - 0.72 * dens; } }
    }
    if (!gone) col += clear * starf(normalize(v));
    col = col / (1.0 + col * 0.42);
    return pow(max(col, 0.0), vec3(0.88)) * (1.0 - smoothstep(0.75, 1.0, launch));
}
