#!/bin/sh
# Build k3663-rgi.jar: upstream java/src (edzenis bfea868) + Activator patch + our K3663 BAPBridge.
# Compiled against YOUR unit's lsd.jxe turned into a jar (also used as bootclasspath, so only
# the unit's own J9 Foundation classes are allowed).
# usage: sh build.sh <upstream checkout> <lsd-compile.jar> <JDK 8 home>
set -eu
UP=$(cd "$1" && pwd); CP=$(cd "$(dirname "$2")" && pwd)/$(basename "$2"); J=$(cd "$3" && pwd)/bin
H=$(cd "$(dirname "$0")" && pwd); cd "$H"; rm -rf out; mkdir -p out/cls
cp -R "$UP/java/src" out/src
(cd out && mkdir -p java && mv src java/src && patch -s -p1 < ../../patches/java-k3663-activator.patch && patch -s -p1 < ../../patches/java-k3663-routeguidance.patch)
rm out/java/src/routeguidance/K2161GatedCombiService.java out/java/src/routeguidance/K2161RouteGuidanceOwnership.java
cp BAPBridge.java TestTable.java out/java/src/routeguidance/
"$J/javac" -nowarn -source 1.4 -target 1.4 -encoding UTF-8 -bootclasspath "$CP" -cp "$CP" \
  -sourcepath out/java/src -d out/cls $(find out/java/src -name '*.java')
"$J/jar" cf out/k3663-rgi.jar -C out/cls .
echo "classes: $(find out/cls -name '*.class' | wc -l)"; shasum -a 256 out/k3663-rgi.jar
