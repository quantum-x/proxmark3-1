#!/usr/bin/env bash
set -euo pipefail
mkdir -p .validation/evidence
exec > >(tee .validation/evidence/validation.log) 2>&1
git rev-parse HEAD
gcc --version | head -n 1
clang --version | head -n 1
cmake --version | head -n 1

expected=3s100evq100
if [ "$VARIANT" = baseline ]; then
  # Restore exactly the original build definitions; leave source and tests identical.
  git checkout 04bcc4e745b7cfd842eae4ee2269514a131c6a85 -- client/Makefile client/CMakeLists.txt client/experimental_lib/CMakeLists.txt
  expected=2s30vq100
fi

gcc -Wall -Werror -Iinclude .validation/capabilities.c -o .validation/capabilities
.validation/capabilities > .validation/evidence/capabilities.bin
python3 -c 'from pathlib import Path; assert Path(".validation/evidence/capabilities.bin").read_bytes().hex() == "0d00000000409c000082ff3f000002001000"'

if [[ "$VARIANT" = baseline || "$VARIANT" = make-* ]]; then
  compiler=()
  if [ "$VARIANT" = make-clang ]; then
    compiler=(CC=clang CXX=clang++ LD=clang++)
  fi
  make -j"$(nproc)" client PLATFORM=PM3ICOPYX SKIPQT=1 SKIPPYTHON=1 SKIPBT=1 SKIPGD=1 "${compiler[@]}" 2>&1 | tee .validation/evidence/build.log
  binary="$PWD/client/proxmark3"
else
  source=client
  if [ "$VARIANT" = library-gcc ]; then source=client/experimental_lib; fi
  cmake -S "$source" -B .validation/build -DPLATFORM=PM3ICOPYX -DSKIPQT=1 -DSKIPPYTHON=1 -DSKIPBT=1 -DSKIPGD=1 -DCMAKE_EXPORT_COMPILE_COMMANDS=ON
  if [ "$VARIANT" = library-gcc ]; then
    # Both targets generate version_pm3.c; avoid their existing parallel race.
    cmake --build .validation/build --target pm3rrg_rdv4 -j"$(nproc)" 2>&1 | tee .validation/evidence/build.log
    cmake --build .validation/build --target pm3rrg_rdv4_static -j"$(nproc)" 2>&1 | tee -a .validation/evidence/build.log
  else
    cmake --build .validation/build -j"$(nproc)" 2>&1 | tee .validation/evidence/build.log
  fi
  python3 .validation/check_defines.py .validation/build/compile_commands.json PM3ICOPYX
  binary="$PWD/.validation/build/proxmark3"
  if [ "$VARIANT" = library-gcc ]; then
    test -s .validation/build/libpm3rrg_rdv4_static.a
    test -s .validation/build/libpm3rrg_rdv4.so
    gcc -Wall -Werror .validation/library_client.c -Iclient/include -Iclient/src -Iinclude -L.validation/build -Wl,-rpath,"$PWD/.validation/build" -lpm3rrg_rdv4 -o .validation/build/library-client
    binary="$PWD/.validation/build/library-client"
  fi
  for platform in PM3RDV4 PM5; do
    cmake -S "$source" -B ".validation/control-$platform" -DPLATFORM="$platform" -DSKIPQT=1 -DSKIPPYTHON=1 -DSKIPBT=1 -DSKIPGD=1 -DCMAKE_EXPORT_COMPILE_COMMANDS=ON
    python3 .validation/check_defines.py ".validation/control-$platform/compile_commands.json" "$platform"
  done
fi

if grep -Ei '(^|[[:space:]])warning:' .validation/evidence/build.log; then
  echo 'Unexpected compiler warning'
  exit 1
fi
python3 .validation/pm3_client_smoke.py --binary "$binary" --output .validation/evidence/protocol --expected-part "$expected"

if [[ "$VARIANT" != baseline && "$VARIANT" != library-gcc ]]; then
  if [ "$VARIANT" = cmake-gcc ]; then
    for resource in cmdscripts luascripts pyscripts lualibs; do
      ln -s "$PWD/client/$resource" ".validation/build/$resource"
    done
  fi
  SKIPUV=1 make client/check CHECKARGS="--clientbin $binary" 2>&1 | tee .validation/evidence/offline-tests.log
fi
