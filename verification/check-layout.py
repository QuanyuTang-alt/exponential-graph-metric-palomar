"""Check the local submission layout without running Lean or fetching dependencies."""
import json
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
paths = [root / 'Challenge.lean', root / 'Solution.lean', root / 'ExponentialGraph.lean',
         *sorted((root / 'ExponentialGraph').glob('*.lean')), root / 'verification/Axioms.lean']
texts = {}
for path in paths:
    require(not path.is_symlink(), f'Symbolic link: {path.name}')
    data = path.read_bytes()
    text = data.decode('utf-8')
    require(text.splitlines()[0] == 'module', f'Missing module header: {path.name}')
    require(len(text.splitlines()) <= 10_000, f'Lean source too long: {path.name}')
    texts[path.name] = text
challenge = texts['Challenge.lean']
require(len(challenge.splitlines()) <= 1000 and len(challenge.encode()) <= 102400, 'Challenge too large')
require(all(m.startswith('Mathlib.') for m in re.findall(r'^public import (\S+)', challenge, re.M)),
        'Unexpected Challenge import')
require(re.findall(r'^[ \t]*sorry[ \t]*$', challenge, re.M) == ['  sorry'], 'Expected one Challenge hole')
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
