"""Run with Python 3.11+ and the Luff-O project on PYTHONPATH."""
import json, re, pathlib
from luffo.language import Claim, parse, render, claim_to_dict
base = pathlib.Path(__file__).resolve().parent
source = (base.parent/'public/ctrllib/AssumeGuarantee.lean').read_text()
labels = {
    'hR':'R meets contract C on every admissible input.',
    'hS':'S meets contract D on every admissible input.',
    'eR':'R has an output for every input admitted by C.',
    'eS':'S has an output for every input admitted by D.'
}
scope = 'Any input x satisfying A_C(x) and ∀ y, G_C(x,y) → A_D(wire(y))'
rows = json.loads((base/'claims.json').read_text())
for row in rows:
    name = row['id']
    proof = source.split('theorem '+name+' ',1)[1].split('\n\n',1)[0]
    keys = re.findall(r'\((\w+) : (?:Satisfies|Enabled) ',proof.split(' := by')[0])
    if not keys or keys != row['requires']:
        raise ValueError(name+' premise mismatch')
    c = Claim(name,'guarantee','entails',scope,[],[labels[k] for k in keys],row['result'])
    controlled = render(c)
    if parse(controlled) != c:
        raise ValueError(name+' round trip failed')
    row.update(claim=claim_to_dict(c), controlled=controlled, lean='theorem '+name+' '+proof)
(base/'edition.json').write_text(json.dumps(rows,indent=2,ensure_ascii=False)+'\n')
