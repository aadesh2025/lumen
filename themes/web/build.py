import json, pathlib
d = pathlib.Path(__file__).resolve().parent.parent
t = [x for x in json.loads((d / "themes.json").read_text()) if not x.get("fan")]  # fan art stays on this laptop
s = (d / "web/template.html").read_text()
js = lambda x: json.dumps(x, ensure_ascii=False).replace("</", "<\\/")
s = s.replace("/*THEMES*/", js(t)).replace("/*COMMON*/", js((d / "common.glsl").read_text())).replace("/*FRAG*/", js({x["id"]: (d / (x["id"] + ".frag")).read_text() for x in t}))
(d / "web/index.html").write_text(s)
