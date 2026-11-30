#!/usr/bin/env python3
"""Check real CMake compilation commands for iCopy-X flag isolation."""
import json
from pathlib import Path
import shlex
import sys

commands = json.loads(Path(sys.argv[1]).read_text())
rows = [row for row in commands if Path(row['file']).name == 'cmdhw.c']
assert rows, 'No cmdhw.c compilation command'
for row in rows:
    words = shlex.split(row['command'])
    for flag in ('-DICOPYX', '-DXC3'):
        assert (flag in words) == (sys.argv[2] == 'PM3ICOPYX'), row
print(f'{sys.argv[2]}: {len(rows)} cmdhw.c compilation commands have correct platform flags')
