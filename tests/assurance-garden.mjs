import assert from 'node:assert/strict';
import loadMujoco from '@mujoco/mujoco';
import { dependencies, measure } from '../src/lib/loego.mjs';
import { gardenBeds, gardenProjection, affectedChecks, blankStates, invalidateStates, loegoStates } from '../src/lib/assurance-garden.mjs';
const pairs = rows => rows.flatMap(([a,bs])=>bs.map(b=>a+' → '+b)).sort();
const beds = gardenBeds(dependencies);
assert.deepEqual(pairs(beds.flatMap(b=>b.rows)),pairs(dependencies));
for(const b of beds){
  const primal=gardenProjection(b.rows,false), dual=gardenProjection(b.rows,true);
  assert.deepEqual(primal.incidences.map(x=>x.root+' → '+x.flower).sort(),dual.incidences.map(x=>x.flower+' → '+x.root).sort());
}
assert.deepEqual([...affectedChecks(dependencies,['Flowerpot presence'])].sort(),['Pot contacts','Model/geometry agreement','Pose accepted'].sort());
assert.deepEqual([...affectedChecks(dependencies,['Chosen branch'])].sort(),['Target match','Joint limits','Pot contacts','Model/geometry agreement','Pose accepted'].sort());
assert.equal(affectedChecks(dependencies,['Link lengths & target']).size,6);
assert.equal(affectedChecks(dependencies,['Unknown']).size,0);
// Adding a relation grows the garden without editing the renderer.
const extra=[...dependencies,['New input',['New check']]];
assert.ok(gardenBeds(extra)[0].rows.some(([key,checks])=>key==='New input' && checks.includes('New check')));
const mj=await loadMujoco();
for(const length of [0.3,0.05]) for(const branch of ['up','down']) for(const pot of [true,false]){
  const r=measure(mj,length,pot,branch), s=loegoStates(r);
  assert.deepEqual(Object.keys(s).sort(),Object.keys(blankStates(dependencies)).sort());
  assert.equal(s.Reachability,length===0.3?'pass':'fail');
  assert.equal(s['Target match'],length===0.3?'pass':'fail');
  assert.equal(s['Joint limits'],'pass');
  assert.equal(s['Pot contacts'],length===0.3&&pot&&branch==='down'?'fail':'pass');
  assert.equal(s['Model/geometry agreement'],'pass');
  assert.equal(s['Pose accepted'],length===0.3&&(!pot||branch==='up')?'pass':'fail');
  const changed=invalidateStates(dependencies,s,['Flowerpot presence']);
  assert.equal(changed['Pot contacts'],'pending');
  assert.equal(changed['Pose accepted'],'pending');
  assert.equal(changed['Model/geometry agreement'],'pending');
  assert.equal(changed.Reachability,s.Reachability);
  assert.equal(changed['Target match'],s['Target match']);
  assert.equal(changed['Joint limits'],s['Joint limits']);
}
console.log('PASS: all 8 MuJoCo combinations; every incidence represented, exact duals, new node expansion, dependency-local invalidation.');
