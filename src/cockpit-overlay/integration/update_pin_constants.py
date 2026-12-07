"""Update only fixed SHA256 strings in the owner's original two ARM programs.
Usage: python update_pin_constants.py ORIGINAL_MOD_DIR NEW_LAUNCHER OUTPUT_DIR
"""
from pathlib import Path
import hashlib,sys
base,script,out=map(Path,sys.argv[1:]);out.mkdir(parents=True,exist_ok=True)
h=lambda p:hashlib.sha256(p.read_bytes()).hexdigest().encode()
oldpin=h(base/'runtime/carplay_cluster.sh');newpin=h(script)
a=(base/'runtime/as41-check').read_bytes();assert a.count(oldpin)==1
b=a.replace(oldpin,newpin);(out/'as41-check').write_bytes(b)
a=(base/'as41-setup').read_bytes();oldcheck=h(base/'runtime/as41-check');newcheck=hashlib.sha256(b).hexdigest().encode()
assert a.count(oldpin)==1 and a.count(oldcheck)==1
(out/'as41-setup').write_bytes(a.replace(oldpin,newpin).replace(oldcheck,newcheck))
