#!/bin/bash
# Turns each theme's .frag into the compiled form the login page uses.
cd "$(dirname "$(readlink -f "$0")")" || exit 1; mkdir -p built; T=$(mktemp -d); r=0
QSB="${QSB:-$(command -v qsb || command -v qsb6 || echo /usr/lib/qt6/bin/qsb)}"
for f in *.frag; do n=${f%.frag}
{ cat <<'H'
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf { mat4 qt_Matrix; float qt_Opacity; float time; float aspect; float wake; float count; float busy; float fail; float launch; vec2 mouse;
    vec4 p0; vec4 p1; vec4 p2; vec4 p3; vec4 p4; vec4 p5; vec4 p6; vec4 p7; };
H
[[ "$n" == live* || "$n" == real* ]] && echo "layout(binding = 1) uniform sampler2D src;"
cat common.glsl; [[ "$n" == live* ]] && cat live.glsl; [[ "$n" == real* ]] && cat real.glsl; [[ "$n" == space* || "$n" == bright* ]] && cat world.glsl; [[ "$n" == blade* ]] && cat print.glsl; [[ "$n" == *fight ]] && cat face.glsl; cat "$f"; echo 'void main() { vec3 c = scene(qt_TexCoord0); c += (hash(qt_TexCoord0 * 917.0 + fract(time)) - 0.5) / 200.0; fragColor = vec4(c, 1.0) * qt_Opacity; }'; } > "$T/$n.frag"
"$QSB" --glsl "300 es,330" -O -o "built/$n.qsb" "$T/$n.frag" && echo "ok $n" || r=1
done
# Star Sword uses its own standalone shader (star.standalone).
# Copy to a .frag name so qsb records the correct Fragment stage.
cp "star.standalone" "$T/star.frag"
"$QSB" --glsl "300 es,330" -O -o "built/star.qsb" "$T/star.frag" || r=1
rm -r "$T"; exit $r
