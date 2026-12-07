"""Portable component build: supply the owner's exact CN1006 compile API privately."""
from pathlib import Path
import argparse,subprocess,zipfile,hashlib
p=argparse.ArgumentParser()
p.add_argument('--lsd-jar',type=Path,required=True)
p.add_argument('--jdk',type=Path,required=True)
p.add_argument('--ecj',type=Path,required=True)
a=p.parse_args();root=Path(__file__).resolve().parent
assert hashlib.sha256(a.lsd_jar.read_bytes()).hexdigest()=='b5f8670cf70d7d2b0d2f3a5a69502349e30f4d8f6867fb4be9a7227a135fa55b','Use the exact CN1006 compile API'
out=root/'build/classes';out.mkdir(parents=True,exist_ok=True)
java=a.jdk/('bin/java.exe' if (a.jdk/'bin/java.exe').exists() else 'bin/java')
args=root/'build/java.args';args.write_text('\n'.join('"'+str(s).replace('\\','/')+'"' for s in sorted((root/'src/java').rglob('*.java'))),encoding='utf8')
subprocess.run([str(java),'-jar',str(a.ecj),'-source','1.3','-target','1.2','-encoding','UTF-8','-nowarn','-bootclasspath',str(a.lsd_jar),'-classpath',str(a.lsd_jar),'-d',str(out),'@'+str(args)],check=True)
jar=root/'build/C7PAOverlay.jar'
with zipfile.ZipFile(jar,'w',zipfile.ZIP_STORED) as z:
    def put(n,b):
        info=zipfile.ZipInfo(n,(2026,12,7,0,0,0));info.external_attr=0o100644<<16;z.writestr(info,b)
    for f in sorted(out.rglob('*.class')):
        assert int.from_bytes(f.read_bytes()[6:8],'big')==46
        put(f.relative_to(out).as_posix(),f.read_bytes())
    put('META-INF/NOTICE.txt',b'Based on Toprr VehLog (GPL-3.0), CN1006 adaptation V1.1 (0.2.0-test), native speed limit. Only CarViewOption and local.c7paoverlay classes. Private compile JAR and JXE excluded.\n')
    put('META-INF/GPL-3.0.txt',(root/'GPL-3.0.txt').read_bytes())
print(hashlib.sha256(jar.read_bytes()).hexdigest(),jar)
