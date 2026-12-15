import assert from 'node:assert/strict';
import loadMujoco from '@mujoco/mujoco';
import { measure, dependencies, transpose } from '../src/lib/loego.mjs';
const mj = await loadMujoco();
for (const length of [0.3, 0.05]) for (const branch of ['up','down']) for (const pot of [true,false]) {
  const r = measure(mj, length, pot, branch);
  assert.equal(r.agrees, true);
  assert.equal(r.targetReached, length === 0.3);
  assert.equal(r.potContacts.length > 0, length === 0.3 && pot && branch === 'down');
  assert.equal(r.accepted, length === 0.3 && (!pot || branch === 'up'));
  assert.ok(Math.abs(r.points.elbow[0] - (length === 0.3 ? 0.32 : 0.4)) < 1e-6);
  console.log(length, branch, pot, r.points.tip, r.potContacts.length, r.accepted);
}
const pairs = rows => rows.flatMap(([a,bs]) => bs.map(b => a+' -> '+b)).sort();
assert.deepEqual(pairs(transpose(transpose(dependencies))), pairs(dependencies));
console.log('All eight MuJoCo configurations and incidence transpose passed.');
