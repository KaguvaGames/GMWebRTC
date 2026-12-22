"""Writes the demo's .yy files and GMWebRTC.yyp by hand (never gm-cli resourcetool): python tools/gen_demo_yy.py"""
import os, sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
G = os.path.join(ROOT, 'source', 'GMWebRTC_gml')
sys.path.insert(0, os.path.join(ROOT, 'tools'))
from demo_templates import *

# event file -> (number, type)
EV = {"Create_0": (0, 0), "Step_0": (0, 3), "Draw_0": (0, 8), "Draw_64": (64, 8), "Draw_75": (75, 8), "CleanUp_0": (0, 12),
      "Other_62": (62, 7)}
d = os.path.join(G, 'objects', 'obj_wr_app')
write(os.path.join(d, 'obj_wr_app.yy'), object_yy('obj_wr_app', [EV[f[:-4]] for f in sorted(os.listdir(d)) if f.endswith('.gml')], None))
SCRIPTS = ["scr_wr_demo", "scr_wr_pages", "scr_wr_signal", "scr_wr_tests"]
for s in SCRIPTS:
    write(os.path.join(G, 'scripts', s, s + '.yy'), script_yy(s))
# the extension's own scripts sit in its folder
for s in ["GMWebRTC_API", "GMWebRTC_Tools"]:
    write(os.path.join(G, 'scripts', s, s + '.yy'), script_yy(s).replace('"name":"Scripts","path":"folders/Demo/Scripts.yy"', '"name":"GMWebRTC","path":"folders/GMWebRTC.yy"'))
write(os.path.join(G, 'rooms', 'rm_wr_demo', 'rm_wr_demo.yy'), room_yy('rm_wr_demo', ['obj_wr_app']))

res = [("ExtensionCore", "extensions/ExtensionCore/ExtensionCore.yy"), ("GMWebRTC", "extensions/GMWebRTC/GMWebRTC.yy")]
res += [(s, f"scripts/{s}/{s}.yy") for s in ["ExtensionCore_api", "ExtensionCore_exports", "GMWebRTC_API", "GMWebRTC_Tools"] + SCRIPTS]
res += [("obj_wr_app", "objects/obj_wr_app/obj_wr_app.yy"), ("rm_wr_demo", "rooms/rm_wr_demo/rm_wr_demo.yy")]
res += [("fnt_wr", "fonts/fnt_wr/fnt_wr.yy")]
write(os.path.join(G, 'GMWebRTC.yyp'), project_yy('GMWebRTC', res, ['rm_wr_demo']))
print('ok', len(res), 'resources')
