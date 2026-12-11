"""Check the local submission layout without running Lean or fetching dependencies."""
import json
import os
from pathlib import Path
import re

root = Path(__file__).resolve().parents[1]
target = 'ExponentialGraph.metric_simultaneous_approximation'

def require(condition, message):
    if not condition:
        raise SystemExit(message)

config = json.loads((root / 'comparator.json').read_text(encoding='utf-8'))
require(config == {
    'challenge_module': 'Challenge', 'solution_module': 'Solution',
    'theorem_names': [target], 'definition_names': [],
    'permitted_axioms': ['propext', 'Classical.choice', 'Quot.sound'],
}, 'Unexpected Comparator configuration')
paths = []
for directory, subdirs, files in os.walk(root):
    subdirs[:] = [name for name in subdirs if name not in {'.git', '.lake'}]
    paths.extend(Path(directory) / name for name in files if name.endswith('.lean'))
texts = {}
for path in sorted(paths):
    name = path.relative_to(root).as_posix()
    require(not path.is_symlink(), f'Symbolic link: {name}')
    text = path.read_text(encoding='utf-8')
    if path.name != 'lakefile.lean':
        require(text.splitlines()[:1] == ['module'], f'Missing module header: {name}')
    require(len(text.splitlines()) <= 10_000, f'Lean source too long: {name}')
    texts[name] = text
challenge = texts['Challenge.lean']
require(len(challenge.splitlines()) <= 1000 and (root / 'Challenge.lean').stat().st_size <= 102400,
        'Challenge too large')
imports = re.findall(r'^[ \t]*(?:(?:public|meta|all)[ \t]+)*import[ \t]+([^\n]+)', challenge, re.M)
require(all(m.startswith('Mathlib.') for line in imports for m in line.partition('--')[0].split()),
        'Unexpected Challenge import')
require(len(re.findall(r'^[ \t]*sorry[ \t]*$', challenge, re.M)) == 1, 'Expected one Challenge hole')
for name, text in texts.items():
    if name == 'Challenge.lean':
        continue
    code = re.sub(r'/-.*?-/', '', text, flags=re.S)
    code = re.sub(r'--[^\n]*', '', code)
    require(not re.search(r'\b(sorry|admit|native_decide)\b|^axiom\s|^.*import Challenge\b', code, re.M),
            f'Forbidden proof construct in {name}')
def statement(text):
    return text.split('theorem metric_simultaneous_approximation ', 1)[1].split(' := by', 1)[0]
require(statement(challenge) == statement(texts['Solution.lean']), 'Challenge/Solution statement text differs')
for name in ('lake-manifest.json', 'lean-toolchain', 'LICENSE', 'formalization.yaml', 'README.md'):
    require((root / name).is_file(), f'Missing {name}')
require(len(list(root.glob('lakefile.*'))) == 1, 'Expected exactly one Lake configuration')
print(f'Layout, proof sources and statement surface checked ({len(paths)} Lean files)')
