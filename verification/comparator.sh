#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
for program in bwrap lake lean python3; do
  command -v "$program" >/dev/null || { printf '%s is required\n' "$program" >&2; exit 1; }
done
prefix=$(lean --print-prefix)
for kernel in nanoda_bin con-ron; do
  test -x "$prefix/bin/$kernel" || { printf 'Toolchain does not bundle %s\n' "$kernel" >&2; exit 1; }
done
config=$(mktemp)
trap 'rm -f "$config"' EXIT
python3 - "$config" "$prefix" <<'PY'
import json
from pathlib import Path
import sys
config = json.loads(Path('comparator.json').read_text(encoding='utf-8'))
if 'external_kernels' in config or 'enable_nanoda' in config:
    raise SystemExit('Keep kernel registration out of the submission config')
config['external_kernels'] = {
    'nanoda': [f'{sys.argv[2]}/bin/nanoda_bin'],
    'con-ron': [f'{sys.argv[2]}/bin/con-ron'],
}
Path(sys.argv[1]).write_text(json.dumps(config), encoding='utf-8')
PY
lake comparator --config "$config"
