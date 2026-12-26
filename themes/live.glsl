// ---- effects drawn over a playing video (src). Used by every live*.frag
float st(float a, float b) { return smoothstep(a, b, launch); }
vec3 vid(vec2 u) { return texture(src, clamp((u - 0.5) * 0.965 + 0.5, 0.001, 0.999)).rgb; }
vec4 wave(int i) { return i == 0 ? p0 : i == 1 ? p1 : i == 2 ? p2 : i == 3 ? p3 : i == 4 ? p4 : i == 5 ? p5 : i == 6 ? p6 : p7; }
// glass pieces: x = distance to the nearest crack, yz = piece number
vec3 shard(vec2 p) {
    vec2 g = floor(p), f = fract(p), best = vec2(0.0), id = g; float m = 9.0, e = 9.0;
    for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) { vec2 o = vec2(float(x), float(y)), c = o + 0.15 + 0.7 * vec2(hash(g + o), hash(g + o + 17.0)) - f; float d = dot(c, c); if (d < m) { m = d; best = c; id = g + o; } }
    for (int y = -2; y <= 2; y++) for (int x = -2; x <= 2; x++) { vec2 o = vec2(float(x), float(y)), c = o + 0.15 + 0.7 * vec2(hash(g + o), hash(g + o + 17.0)) - f, d = c - best; if (dot(d, d) > 0.0001) e = min(e, dot(0.5 * (c + best), normalize(d))); }
    return vec3(e, id);
}
// F = where the power comes from, A and B = its colours, T = where the text sits, N = split direction (0,0 = break like glass)
vec3 live(vec2 uv, vec2 F, vec2 F2, vec3 A, vec3 B, vec2 T, vec2 N) {
    vec2 S = vec2(aspect, 1.0); float all = min(count / 11.0, 1.0), pull = st(0.0, 0.42), fire = st(0.44, 1.0), hit = 0.0; vec3 add = vec3(0.0); vec2 u = uv;
    for (int i = 0; i < 8; i++) { vec4 w = wave(i); float a = time - w.z; if (w.w <= 0.0 || a < 0.0 || a > 1.6) continue; hit += w.w * exp(-a * 7.0); vec2 q = (uv - w.xy) * S; float r = length(q), d = r - a * 0.95, k = w.w * exp(-a * 2.6); u -= q / max(r, 0.01) / S * 0.022 * k * exp(-d * d * 260.0); add += mix(A, B, hash(vec2(w.z, 1.0))) * k * 0.35 * exp(-d * d * 1500.0); }
    hit = min(hit, 1.3); u += (0.0035 * hit + 0.003 * busy + 0.006 * pull * (1.0 - fire)) * vec2(sin(time * 71.0), cos(time * 89.0));
    float z = 1.0 + 0.012 * sin(time * 0.45) + 0.022 * hit + 0.06 * all + 0.34 * pull * pull; u = (u - F) / z + F - (mouse - 0.5) * 0.012;
    float row = floor(uv.y * 34.0), g = hash(vec2(row, floor(time * 9.0))); u.x += fail * step(0.62, g) * (g - 0.81) * 0.30;
    // the picture comes apart
    float gap = 0.0, rimd = 9.0; vec2 q = (uv - F) * S;
    if (launch > 0.12) {
        if (dot(N, N) > 0.0) { float d = dot((uv - F) * S, N), open = 0.95 * fire * fire; u += N * sign(d) * open / S / z; rimd = abs(d) - open; gap = smoothstep(0.002, -0.002, rimd) * step(0.001, fire); u += vec2(N.y, -N.x) * sign(d) * 0.05 * fire / S; }
        else { float grow = 1.0 + 1.9 * fire * fire; vec3 c = shard(q / grow * 5.2 + 3.0); float h = hash(c.yz + 5.0), w = 0.008 + 0.42 * fire * fire * (0.4 + 0.9 * h), reach = step(length(q), 1.6 * st(0.12, 0.42)); rimd = (c.x - w) * 0.19 * grow; gap = smoothstep(0.004, -0.001, rimd) * reach; u = mix(u, (q / grow) / S / z + F + (vec2(h, hash(c.yz)) - 0.5) * 0.16 * fire, step(0.001, fire)); u += (vec2(h, hash(c.yz + 9.0)) - 0.5) * 0.012 * reach; rimd = mix(9.0, rimd, reach); }
    }
    vec2 ca = (uv - F) * (0.0015 + 0.010 * hit + 0.022 * fail + 0.012 * pull); vec3 col = vec3(vid(u + ca).r, vid(u).g, vid(u - ca).b);
    float hi = max(col.r, max(col.g, col.b)), sat = hi - min(col.r, min(col.g, col.b)); col += col * sat * (1.0 - 0.75 * smoothstep(0.6, 1.0, sat)) * (0.12 + 0.60 * all + 0.4 * hit + 0.4 * pull) * smoothstep(0.35, 0.8, hi);   // colours glow as you type
    float calm = 1.0 - 0.85 * fail, pw = (0.10 + 0.90 * all) * wake * calm * (1.0 - 0.9 * fire);
    // light and streaks around the source
    for (int k = 0; k < 2; k++) { vec2 c = k == 0 ? F : F2; vec3 C = k == 0 ? A : B; float r = length((uv - c) * S); add += C * pw * (0.30 * exp(-r * 7.0) + 0.55 * (0.5 + hit) * exp(-r * 22.0)); }
    float an = atan(q.y, q.x), r = length(q); vec2 U = vec2(cos(an), sin(an)); float f = floor(time * 12.0), ln = smoothstep(0.62, 0.78, noise(U * 21.0 + f * 3.1) * 0.55 + noise(U * 53.0 + f * 7.7) * 0.45); add += mix(A, B, 0.5 + 0.5 * U.x) * ln * smoothstep(0.30, 0.85, r) * (0.22 * hit + 0.45 * pull) * calm;
    // sparks drawn towards the source
    for (int k = 0; k < 3; k++) { float fk = float(k), n = 26.0 + 14.0 * fk, id = floor((an / 6.28318 + 0.5) * n), h = hash(vec2(id, fk + 3.0)), t = fract(h * 7.0 + time * (0.18 + 0.22 * h) * (1.0 + 1.5 * all)); float R = 1.1 * (1.0 - t) * (1.0 - t) + 0.03, a0 = ((id + 0.3 + 0.4 * h) / n - 0.5) * 6.28318; vec2 sp = R * vec2(cos(a0), sin(a0)); float d = length((q - sp) * vec2(1.0)); add += mix(A, B, step(0.5, h)) * pw * step(h, 0.25 + 0.75 * all) * 1.3 * exp(-d * 330.0) * smoothstep(0.0, 0.2, t); }
    // energy threads, one more for every second letter
    if (count > 0.5 && fire < 0.6) for (int k = 0; k < 6; k++) { float fk = float(k), on = clamp(count * 0.5 - fk, 0.0, 1.0); if (on <= 0.0) break; float a = fk * 2.399 + 0.5 + 0.25 * sin(time * 0.6 + fk), L = (0.30 + 0.30 * hash(vec2(fk, 2.0)) + 0.3 * pull) * on; float d = bolt(q, vec2(cos(a), sin(a)), fk * 5.0, L, 0.14); vec3 C = mod(fk, 2.0) < 0.5 ? A : B; add += calm * (1.0 - fire) * (0.35 + 0.8 * hit + 0.6 * pull) * (C * 0.45 * exp(-d * 60.0) + (C + 0.35) * exp(-d * 420.0)); }
    col += add;
    // light behind the cracks
    vec3 beam = mix(mix(A, B, smoothstep(-0.5, 0.5, q.x)), vec3(1.0), 0.75 * exp(-r * (2.6 - 1.6 * fire))) * (0.75 + 0.5 * noise(U * 9.0 + time)); col = mix(col, beam, gap); col += mix(A, B, 0.5) * exp(-max(rimd, 0.0) * 45.0) * 0.6 * step(rimd, 8.0);
    col = mix(col, vec3(dot(col, vec3(0.35, 0.5, 0.15))) * vec3(1.15, 0.22, 0.20), 0.72 * fail); col *= 1.0 - fail * 0.25 * step(0.5, fract(uv.y * 160.0));
    vec2 t = (uv - T) * vec2(1.0, 1.15); col *= 1.0 - 0.66 * exp(-dot(t, t) * 9.0) * (1.0 - st(0.0, 0.12)); col *= mix(0.80, 1.0, wake); col *= 1.0 - 0.35 * smoothstep(0.55, 1.1, length((uv - 0.5) * vec2(1.3, 1.1)));
    col = mix(col, mix(A, vec3(1.0), 0.7), 0.55 * st(0.40, 0.47) * (1.0 - st(0.47, 0.62))); return mix(col, vec3(0.0), st(0.84, 1.0));
}
